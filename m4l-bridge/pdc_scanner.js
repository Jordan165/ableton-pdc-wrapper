/**
 * pdc_scanner.js
 *
 * Max for Live (js / v8 compatible ES5) LOM scanner and PDC latency calculator.
 * Placed inside PDC_Bridge.amxd on the Ableton Live Master track.
 *
 * Outlets:
 *   0 -> OSC message list: "/pdc" <Bridge_ID:int> <latency_ms:float>  -> [udpsend 127.0.0.1 47110]
 *   1 -> Status indicator: 1 = Active, 0 = Scanning
 *   2 -> Linked wrapper count message: "set" "<N> linked" (or integer N)
 *
 * Architecture:
 *   - Pure ES5 syntax for universal compatibility across Max 8 (Live 10/11/12) and Max 9 (Live 12.1+).
 *   - Bottom-up topological evaluation of Group tracks (including arbitrarily nested Groups).
 *   - Recursive RackDevice chain traversal matching Ableton's max-chain PDC rule.
 *   - Includes bypassed/disabled devices because Ableton keeps bypassed PDC active.
 *   - Accounts for earlier PDC_Wrapper instances on the same track via their forwarded latency_in_ms.
 *   - Reactive LiveAPI observers with debounced Tasks plus a 1Hz heartbeat & fallback poll.
 */

inlets = 1;
outlets = 3;
autowatch = 1;

var DEFAULT_POLL_INTERVAL_MS = 1000;
var STRUCTURE_DEBOUNCE_MS = 60;
var LATENCY_DEBOUNCE_MS = 25;

var isInitialized = false;
var isScanning = false;
var structuralObservers = [];
var latencyObservers = [];
var lastWrappers = [];
var structureTask = null;
var latencyTask = null;
var heartbeatTask = null;

// -----------------------------------------------------------------------------
// LiveAPI Safe Helpers
// -----------------------------------------------------------------------------

function unwrapScalar(val, fallback) {
    if (val === undefined || val === null) {
        return fallback;
    }
    if (Array.isArray(val)) {
        if (val.length === 0) {
            return fallback;
        }
        return val[0];
    }
    return val;
}

function getSafeString(api, prop, fallback) {
    try {
        var raw = api.get(prop);
        var val = unwrapScalar(raw, fallback);
        if (val === undefined || val === null) {
            return fallback;
        }
        return String(val);
    } catch (e) {
        return fallback;
    }
}

function getSafeNumber(api, prop, fallback) {
    try {
        var raw = api.get(prop);
        var val = unwrapScalar(raw, fallback);
        var num = Number(val);
        if (isNaN(num) || !isFinite(num)) {
            return fallback;
        }
        return num;
    } catch (e) {
        return fallback;
    }
}

function parseIdList(raw) {
    var ids = [];
    if (raw === undefined || raw === null) {
        return ids;
    }
    var tokens = Array.isArray(raw) ? raw : String(raw).split(/\s+/);
    for (var i = 0; i < tokens.length; i++) {
        if (tokens[i] === "id" && i + 1 < tokens.length) {
            var parsed = parseInt(tokens[i + 1], 10);
            if (!isNaN(parsed) && parsed > 0) {
                ids.push(parsed);
            }
            i++;
        }
    }
    return ids;
}

function parseSingleId(raw) {
    var list = parseIdList(raw);
    return list.length > 0 ? list[0] : 0;
}

function getChildIds(api, prop) {
    try {
        return parseIdList(api.get(prop));
    } catch (e) {
        return [];
    }
}

function makeApiById(objId) {
    var api = new LiveAPI(null, "id " + objId);
    if (!api || !api.id || parseInt(api.id, 10) === 0) {
        return null;
    }
    return api;
}

// -----------------------------------------------------------------------------
// Observer Lifecycle Management
// -----------------------------------------------------------------------------

function disposeObserverList(list) {
    for (var i = 0; i < list.length; i++) {
        try {
            list[i].property = "";
            list[i].id = 0;
        } catch (e) {
            // Ignore already-deleted Live objects
        }
    }
    list.length = 0;
}

function addObserver(list, targetPathOrId, propertyName, callbackFn) {
    try {
        var obs = new LiveAPI(callbackFn, targetPathOrId);
        if (obs && obs.id && parseInt(obs.id, 10) !== 0) {
            obs.property = propertyName;
            list.push(obs);
        }
    } catch (e) {
        // Object may not support this property (e.g. non-groupable return track)
    }
}

function onStructureChanged(args) {
    // LiveAPI fires an initial callback immediately on property assignment;
    // ignore callbacks fired while we are actively rebuilding observers.
    if (isScanning || !isInitialized) {
        return;
    }
    scheduleFullRescan();
}

function onLatencyOrIdChanged(args) {
    if (isScanning || !isInitialized) {
        return;
    }
    scheduleFastRecalc();
}

// -----------------------------------------------------------------------------
// PDC Wrapper Identification & Parameter Reading
// -----------------------------------------------------------------------------

function isNamePDCWrapper(name) {
    if (!name) {
        return false;
    }
    var lower = String(name).toLowerCase();
    return lower.indexOf("pdc_wrapper") !== -1 || lower.indexOf("pdc wrapper") !== -1;
}

/**
 * Inspects a device to determine if it is a PDC_Wrapper instance and extracts
 * its Bridge_ID parameter (integer 1..9999) and parameter LOM ID for observing.
 *
 * Matches by device name ("PDC_Wrapper") OR by presence of a "Bridge_ID" parameter
 * on PluginDevice instances (so renamed wrappers in Ableton still stay linked).
 */
function inspectWrapperDevice(deviceApi) {
    var devName = getSafeString(deviceApi, "name", "");
    var displayName = getSafeString(deviceApi, "class_display_name", "");
    var className = getSafeString(deviceApi, "class_name", "");

    var nameMatches = isNamePDCWrapper(devName) || isNamePDCWrapper(displayName);
    var maybePlugin = (className === "PluginDevice");

    if (!nameMatches && !maybePlugin) {
        return null;
    }

    var paramIds = getChildIds(deviceApi, "parameters");
    for (var i = 0; i < paramIds.length; i++) {
        var paramApi = makeApiById(paramIds[i]);
        if (!paramApi) {
            continue;
        }
        var paramName = getSafeString(paramApi, "name", "");
        if (paramName === "Bridge_ID" || paramName === "bridge_id") {
            var rawVal = getSafeNumber(paramApi, "value", 0);
            var bridgeId = Math.round(rawVal);
            if (bridgeId >= 1 && bridgeId <= 9999) {
                return {
                    bridgeId: bridgeId,
                    paramId: paramIds[i]
                };
            }
            return {
                bridgeId: 0,
                paramId: paramIds[i]
            };
        }
    }

    return null;
}

// -----------------------------------------------------------------------------
// Recursive Device Chain & Rack PDC Calculation
// -----------------------------------------------------------------------------

/**
 * Walks a sequential list of device IDs starting at incomingLatencyMs.
 * Returns the cumulative exit latency in ms after the final device.
 *
 * Rules matching Ableton Live's PDC engine:
 *   1. Bypassed/disabled devices (is_active == 0) STILL contribute latency_in_ms.
 *   2. RackDevices execute chains in parallel; exit latency is the maximum across
 *      all chains (plus any return_chains).
 *   3. PDC_Wrapper instances receive the cumulative latency BEFORE them, and then
 *      their own latency_in_ms (forwarded from their hosted plugin) is added for
 *      any downstream devices or chained PDC_Wrappers.
 */
function processDeviceList(deviceIds, incomingLatencyMs, wrappersOut, attachObserversFlag) {
    var cumulativeMs = incomingLatencyMs > 0 ? incomingLatencyMs : 0.0;

    for (var i = 0; i < deviceIds.length; i++) {
        var devId = deviceIds[i];
        var devApi = makeApiById(devId);
        if (!devApi) {
            continue;
        }

        if (attachObserversFlag) {
            addObserver(latencyObservers, "id " + devId, "latency_in_ms", onLatencyOrIdChanged);
        }

        // NOTE: Intentionally do NOT skip devices where is_active == 0,
        // because Ableton Live keeps bypassed plugins' PDC active.
        var devLatencyMs = Math.max(0.0, getSafeNumber(devApi, "latency_in_ms", 0.0));
        var canHaveChains = getSafeNumber(devApi, "can_have_chains", 0);

        if (canHaveChains === 1) {
            if (attachObserversFlag) {
                addObserver(structuralObservers, "id " + devId, "chains", onStructureChanged);
                addObserver(structuralObservers, "id " + devId, "return_chains", onStructureChanged);
            }

            var chainIds = getChildIds(devApi, "chains");
            var maxChainExitMs = cumulativeMs;

            for (var c = 0; c < chainIds.length; c++) {
                var chainId = chainIds[c];
                var chainApi = makeApiById(chainId);
                if (!chainApi) {
                    continue;
                }
                if (attachObserversFlag) {
                    addObserver(structuralObservers, "id " + chainId, "devices", onStructureChanged);
                }
                var chainDevices = getChildIds(chainApi, "devices");
                var chainExitMs = processDeviceList(
                    chainDevices,
                    cumulativeMs,
                    wrappersOut,
                    attachObserversFlag
                );
                if (chainExitMs > maxChainExitMs) {
                    maxChainExitMs = chainExitMs;
                }
            }

            // Drum Racks and Audio Effect Racks can also host return_chains
            var returnChainIds = getChildIds(devApi, "return_chains");
            var maxReturnExitMs = maxChainExitMs;
            for (var r = 0; r < returnChainIds.length; r++) {
                var rChainId = returnChainIds[r];
                var rChainApi = makeApiById(rChainId);
                if (!rChainApi) {
                    continue;
                }
                if (attachObserversFlag) {
                    addObserver(structuralObservers, "id " + rChainId, "devices", onStructureChanged);
                }
                var rChainDevices = getChildIds(rChainApi, "devices");
                var rChainExitMs = processDeviceList(
                    rChainDevices,
                    maxChainExitMs,
                    wrappersOut,
                    attachObserversFlag
                );
                if (rChainExitMs > maxReturnExitMs) {
                    maxReturnExitMs = rChainExitMs;
                }
            }

            // Use max of computed parallel chain exit and (incoming + rack reported latency)
            // so we match Ableton's max-chain PDC without double-counting.
            var rackReportedExitMs = cumulativeMs + devLatencyMs;
            cumulativeMs = Math.max(maxReturnExitMs, rackReportedExitMs);
        } else {
            var wrapperInfo = inspectWrapperDevice(devApi);
            if (wrapperInfo !== null) {
                if (attachObserversFlag && wrapperInfo.paramId > 0) {
                    addObserver(
                        latencyObservers,
                        "id " + wrapperInfo.paramId,
                        "value",
                        onLatencyOrIdChanged
                    );
                }
                if (wrapperInfo.bridgeId > 0) {
                    wrappersOut.push({
                        bridgeId: wrapperInfo.bridgeId,
                        latencyMs: cumulativeMs,
                        deviceId: devId
                    });
                }
            }

            // Add device latency (including PDC_Wrapper's forwarded hosted plugin latency)
            // so subsequent devices and chained PDC_Wrappers accumulate accurately.
            cumulativeMs += devLatencyMs;
        }
    }

    return cumulativeMs;
}

// -----------------------------------------------------------------------------
// Full Live Set Traversal (Tracks, Nested Group Tracks, Return Tracks, Master)
// -----------------------------------------------------------------------------

function readTrackSendLevels(trackApi) {
    var levels = [];
    try {
        var mixerId = parseSingleId(trackApi.get("mixer_device"));
        if (mixerId <= 0) {
            return levels;
        }
        var mixerApi = makeApiById(mixerId);
        if (!mixerApi) {
            return levels;
        }
        var sendIds = getChildIds(mixerApi, "sends");
        for (var i = 0; i < sendIds.length; i++) {
            var sendApi = makeApiById(sendIds[i]);
            if (sendApi) {
                levels.push(getSafeNumber(sendApi, "value", 0.0));
            } else {
                levels.push(0.0);
            }
        }
    } catch (e) {
        // Ignore if track has no sends
    }
    return levels;
}

function scanLiveSet(attachObserversFlag) {
    isScanning = true;
    emitStatus(0);

    var wrappersOut = [];

    try {
        if (attachObserversFlag) {
            disposeObserverList(structuralObservers);
            disposeObserverList(latencyObservers);
        }

        var songApi = new LiveAPI(null, "live_set");
        if (!songApi || !songApi.id || parseInt(songApi.id, 10) === 0) {
            isScanning = false;
            return;
        }

        if (attachObserversFlag) {
            addObserver(structuralObservers, "live_set", "tracks", onStructureChanged);
            addObserver(structuralObservers, "live_set", "return_tracks", onStructureChanged);
        }

        // 1. Gather all tracks and build parent -> children Group hierarchy
        var trackIds = getChildIds(songApi, "tracks");
        var trackMap = {};
        var childrenByGroupId = {};

        for (var i = 0; i < trackIds.length; i++) {
            var tId = trackIds[i];
            var tApi = makeApiById(tId);
            if (!tApi) {
                continue;
            }

            if (attachObserversFlag) {
                addObserver(structuralObservers, "id " + tId, "devices", onStructureChanged);
                addObserver(structuralObservers, "id " + tId, "group_track", onStructureChanged);
            }

            var groupId = parseSingleId(tApi.get("group_track"));
            trackMap[tId] = {
                id: tId,
                api: tApi,
                groupId: groupId,
                devices: getChildIds(tApi, "devices"),
                sends: readTrackSendLevels(tApi),
                evaluated: false,
                visiting: false,
                exitLatencyMs: 0.0
            };

            if (groupId > 0) {
                if (!childrenByGroupId[groupId]) {
                    childrenByGroupId[groupId] = [];
                }
                childrenByGroupId[groupId].push(tId);
            }
        }

        // 2. Bottom-up memoized evaluation of every track (children before Group track)
        function evaluateTrack(trackId) {
            var node = trackMap[trackId];
            if (!node) {
                return 0.0;
            }
            if (node.evaluated) {
                return node.exitLatencyMs;
            }
            if (node.visiting) {
                // Guard against transient cycles during Live edits
                return 0.0;
            }

            node.visiting = true;

            var incomingMs = 0.0;
            var children = childrenByGroupId[trackId];
            if (children && children.length > 0) {
                for (var c = 0; c < children.length; c++) {
                    var childExitMs = evaluateTrack(children[c]);
                    if (childExitMs > incomingMs) {
                        incomingMs = childExitMs;
                    }
                }
            }

            node.exitLatencyMs = processDeviceList(
                node.devices,
                incomingMs,
                wrappersOut,
                attachObserversFlag
            );
            node.visiting = false;
            node.evaluated = true;
            return node.exitLatencyMs;
        }

        var maxTopLevelTrackLatencyMs = 0.0;
        for (var t = 0; t < trackIds.length; t++) {
            var exitMs = evaluateTrack(trackIds[t]);
            var trackNode = trackMap[trackIds[t]];
            if (trackNode && trackNode.groupId === 0 && exitMs > maxTopLevelTrackLatencyMs) {
                maxTopLevelTrackLatencyMs = exitMs;
            }
        }

        // 3. Evaluate Return Tracks
        var returnTrackIds = getChildIds(songApi, "return_tracks");
        var maxReturnTrackLatencyMs = 0.0;

        for (var r = 0; r < returnTrackIds.length; r++) {
            var retId = returnTrackIds[r];
            var retApi = makeApiById(retId);
            if (!retApi) {
                continue;
            }

            if (attachObserversFlag) {
                addObserver(structuralObservers, "id " + retId, "devices", onStructureChanged);
            }

            // Incoming latency to Return Track r is the max exit latency of tracks sending to it
            var returnIncomingMs = 0.0;
            for (var s = 0; s < trackIds.length; s++) {
                var srcNode = trackMap[trackIds[s]];
                if (srcNode && srcNode.sends && r < srcNode.sends.length && srcNode.sends[r] > 0.0001) {
                    if (srcNode.exitLatencyMs > returnIncomingMs) {
                        returnIncomingMs = srcNode.exitLatencyMs;
                    }
                }
            }

            var retDevices = getChildIds(retApi, "devices");
            var retExitMs = processDeviceList(
                retDevices,
                returnIncomingMs,
                wrappersOut,
                attachObserversFlag
            );
            if (retExitMs > maxReturnTrackLatencyMs) {
                maxReturnTrackLatencyMs = retExitMs;
            }
        }

        // 4. Evaluate Master Track (in case a PDC_Wrapper is placed on Master)
        var masterId = parseSingleId(songApi.get("master_track"));
        if (masterId > 0) {
            var masterApi = makeApiById(masterId);
            if (masterApi) {
                if (attachObserversFlag) {
                    addObserver(structuralObservers, "id " + masterId, "devices", onStructureChanged);
                }
                var masterIncomingMs = Math.max(maxTopLevelTrackLatencyMs, maxReturnTrackLatencyMs);
                var masterDevices = getChildIds(masterApi, "devices");
                processDeviceList(
                    masterDevices,
                    masterIncomingMs,
                    wrappersOut,
                    attachObserversFlag
                );
            }
        }

        lastWrappers = wrappersOut;
        broadcastWrappers(lastWrappers);
        emitCount(lastWrappers.length);
        emitStatus(1);
    } catch (err) {
        post("PDC_Bridge scan error: " + err + "\n");
        emitStatus(0);
    } finally {
        isScanning = false;
    }
}

// -----------------------------------------------------------------------------
// OSC Broadcast & UI Outputs
// -----------------------------------------------------------------------------

function broadcastWrappers(wrappers) {
    for (var i = 0; i < wrappers.length; i++) {
        var entry = wrappers[i];
        // Round to 3 decimal places (microsecond precision) for clean OSC float payload
        var cleanMs = Math.round(entry.latencyMs * 1000.0) / 1000.0;
        outlet(0, "/pdc", entry.bridgeId, cleanMs);
    }
}

function emitStatus(activeFlag) {
    outlet(1, activeFlag ? 1 : 0);
}

function emitCount(count) {
    outlet(2, "set", count + (count === 1 ? " wrapper" : " wrappers"));
}

// -----------------------------------------------------------------------------
// Task Scheduling (Debounced Reactive Updates + 1Hz Heartbeat/Fallback Poll)
// -----------------------------------------------------------------------------

function runFullRescanTask() {
    scanLiveSet(true);
}

function runFastRecalcTask() {
    scanLiveSet(false);
}

function runHeartbeatPollTask() {
    if (!isInitialized || isScanning) {
        return;
    }
    // Lightweight 1Hz recalculation & heartbeat broadcast
    scanLiveSet(false);
}

function scheduleFullRescan() {
    if (!structureTask) {
        structureTask = new Task(runFullRescanTask, this);
    }
    structureTask.cancel();
    structureTask.schedule(STRUCTURE_DEBOUNCE_MS);
}

function scheduleFastRecalc() {
    if (!latencyTask) {
        latencyTask = new Task(runFastRecalcTask, this);
    }
    latencyTask.cancel();
    latencyTask.schedule(LATENCY_DEBOUNCE_MS);
}

function startHeartbeatPoller() {
    if (heartbeatTask) {
        heartbeatTask.cancel();
    }
    heartbeatTask = new Task(runHeartbeatPollTask, this);
    heartbeatTask.interval = DEFAULT_POLL_INTERVAL_MS;
    heartbeatTask.repeat(-1);
}

// -----------------------------------------------------------------------------
// Max Message Entrypoints
// -----------------------------------------------------------------------------

function init() {
    isInitialized = true;
    scanLiveSet(true);
    startHeartbeatPoller();
}

function bang() {
    rescan();
}

function rescan() {
    isInitialized = true;
    scanLiveSet(true);
    if (!heartbeatTask) {
        startHeartbeatPoller();
    }
}

function notifydeleted() {
    isInitialized = false;
    if (structureTask) {
        structureTask.cancel();
        structureTask = null;
    }
    if (latencyTask) {
        latencyTask.cancel();
        latencyTask = null;
    }
    if (heartbeatTask) {
        heartbeatTask.cancel();
        heartbeatTask = null;
    }
    disposeObserverList(structuralObservers);
    disposeObserverList(latencyObservers);
}

// Export hooks for automated Node.js unit tests (ignored by Max runtime)
if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        init: init,
        rescan: rescan,
        bang: bang,
        notifydeleted: notifydeleted,
        scanLiveSet: scanLiveSet,
        processDeviceList: processDeviceList,
        parseIdList: parseIdList,
        parseSingleId: parseSingleId,
        isNamePDCWrapper: isNamePDCWrapper,
        getLastWrappers: function () { return lastWrappers; }
    };
}
