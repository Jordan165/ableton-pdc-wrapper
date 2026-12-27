/**
 * src/pdc_scanner.js
 *
 * Self-contained Max for Live LOM PDC Latency Scanner + Shifted Transport Engine
 * for PDC_Wrapper.amxd (Ableton Live 12, Max 8/9 compatible ES5).
 *
 * Responsibilities:
 *   1. Locates `this_device` inside `live_set` (Tracks, nested Group Tracks,
 *      Audio Effect / Instrument / Drum Racks, Return Tracks, Master Track).
 *   2. Sums `latency_in_ms` of ALL devices preceding `this_device` in the signal flow,
 *      including bypassed/disabled devices (Ableton keeps bypassed PDC active),
 *      earlier PDC_Wrapper.amxd instances, parallel chains in parent RackDevices
 *      (max-chain PDC rule), and max child track latency when on a Group Track.
 *   3. Attaches reactive LiveAPI observers on `devices`, `chains`, `tracks`, and
 *      `latency_in_ms` with debounced Tasks + a lightweight 1Hz fallback poll.
 *   4. Synchronizes the local named `#0_pdc_transport` bound to `vst~` by subtracting
 *      `upstream_latency_ms` (converted to ticks at 480 ticks/quarter-note) from
 *      Ableton's global `plugsync~` timeline on start, loop, seek, tempo, or PDC change.
 *   5. Forwards hosted plugin latency (from `vst~` `get -10`) to `live.thisdevice`
 *      so downstream PDC_Wrapper instances account for it accurately.
 *
 * Outlets:
 *   0 -> Control messages for local [transport @name #0_pdc_transport] inlet 0
 *        (1/0 play state, "tempo <bpm>", "timesig <num> <den>")
 *   1 -> Shifted tick position (float) for local [transport] inlet 1 (480 ticks/beat)
 *   2 -> UI status message for PDC readout [live.comment]: "set ● PDC: -XX.X ms"
 *   3 -> Latency message for [live.thisdevice]: "latency <samples:int>"
 */

inlets = 1;
outlets = 4;
autowatch = 1;

var TICKS_PER_BEAT = 480.0;
var STRUCTURE_DEBOUNCE_MS = 80;
var LATENCY_DEBOUNCE_MS = 40;
var FALLBACK_POLL_MS = 5000;
var SEEK_JUMP_THRESHOLD_TICKS = 36.0;

var isInitialized = false;
var isScanning = false;
var thisDeviceId = 0;
var cachedFastTrackId = 0;

var upstreamLatencyMs = 0.0;
var reportedHostedLatencySamples = -1;

// Host transport state (from plugsync~ & live_set)
var hostPlaying = 0;
var hostBpm = 120.0;
var hostSigNum = 4;
var hostSigDen = 4;
var hostRawBeats = 0.0;
var lastSyncHostTicks = -1.0;
var lastSyncWallMs = 0;

var structuralObservers = [];
var latencyObservers = [];
var structureTask = null;
var latencyTask = null;
var pollTask = null;

// -----------------------------------------------------------------------------
// LiveAPI Safe Helpers
// -----------------------------------------------------------------------------

function unwrapScalar(val, fallback) {
    if (val === undefined || val === null) {
        return fallback;
    }
    if (Array.isArray(val)) {
        return val.length > 0 ? val[0] : fallback;
    }
    return val;
}

function getSafeNumber(api, prop, fallback) {
    try {
        var val = unwrapScalar(api.get(prop), fallback);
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
            var idNum = parseInt(tokens[i + 1], 10);
            if (!isNaN(idNum) && idNum > 0) {
                ids.push(idNum);
            }
            i++;
        }
    }
    return ids;
}

function parseSingleId(raw) {
    var ids = parseIdList(raw);
    return ids.length > 0 ? ids[0] : 0;
}

function getChildIds(api, prop) {
    try {
        return parseIdList(api.get(prop));
    } catch (e) {
        return [];
    }
}

function makeApiById(objId) {
    if (!objId || objId <= 0) {
        return null;
    }
    var api = new LiveAPI(null, "id " + objId);
    if (!api || !api.id || parseInt(api.id, 10) === 0) {
        return null;
    }
    return api;
}

function nowWallMs() {
    return (new Date()).getTime();
}

// -----------------------------------------------------------------------------
// Observer Lifecycle
// -----------------------------------------------------------------------------

function disposeObservers(list) {
    for (var i = 0; i < list.length; i++) {
        try {
            list[i].property = "";
            list[i].id = 0;
        } catch (e) {
            // Live object may already be deleted
        }
    }
    list.length = 0;
}

function attachObserver(list, pathOrId, propertyName, callbackFn) {
    try {
        var obs = new LiveAPI(callbackFn, pathOrId);
        if (obs && obs.id && parseInt(obs.id, 10) !== 0) {
            obs.property = propertyName;
            list.push(obs);
        }
    } catch (e) {
        // Property unsupported on this object type
    }
}

function onStructureChanged() {
    if (isScanning || !isInitialized) {
        return;
    }
    scheduleFullRescan();
}

function onLatencyChanged() {
    if (isScanning || !isInitialized) {
        return;
    }
    scheduleFastRecalc();
}

function onSongTransportMetaChanged() {
    if (!isInitialized) {
        return;
    }
    refreshSongMetaFromLiveSet();
}

// -----------------------------------------------------------------------------
// Recursive LOM PDC Calculation Starting From `this_device`
// -----------------------------------------------------------------------------

function readTrackSendLevels(trackApi) {
    var levels = [];
    try {
        var mixerId = parseSingleId(trackApi.get("mixer_device"));
        var mixerApi = makeApiById(mixerId);
        if (!mixerApi) {
            return levels;
        }
        var sendIds = getChildIds(mixerApi, "sends");
        for (var i = 0; i < sendIds.length; i++) {
            var sendApi = makeApiById(sendIds[i]);
            levels.push(sendApi ? getSafeNumber(sendApi, "value", 0.0) : 0.0);
        }
    } catch (e) {
        // Track has no mixer sends
    }
    return levels;
}

/**
 * Traverses a sequential device chain starting at `incomingMs`.
 * Captures `state.foundLatencyMs` when `devId === thisDeviceId`.
 * Always includes bypassed/disabled devices (is_active == 0) per Ableton PDC rules.
 */
function walkDeviceList(deviceIds, incomingMs, state, attachObs) {
    var cumulativeMs = incomingMs > 0 ? incomingMs : 0.0;

    for (var i = 0; i < deviceIds.length; i++) {
        var devId = deviceIds[i];
        var devApi = makeApiById(devId);
        if (!devApi) {
            continue;
        }

        if (devId === thisDeviceId) {
            state.found = true;
            state.foundLatencyMs = cumulativeMs;
        }

        if (attachObs) {
            attachObserver(latencyObservers, "id " + devId, "latency_in_ms", onLatencyChanged);
        }

        // Bypassed devices keep their PDC active in Ableton Live; never skip is_active == 0.
        var devLatencyMs = Math.max(0.0, getSafeNumber(devApi, "latency_in_ms", 0.0));
        var canHaveChains = getSafeNumber(devApi, "can_have_chains", 0);

        if (canHaveChains === 1) {
            if (attachObs) {
                attachObserver(structuralObservers, "id " + devId, "chains", onStructureChanged);
                attachObserver(structuralObservers, "id " + devId, "return_chains", onStructureChanged);
            }

            var chainIds = getChildIds(devApi, "chains");
            var maxChainExitMs = cumulativeMs;
            for (var c = 0; c < chainIds.length; c++) {
                var chainId = chainIds[c];
                var chainApi = makeApiById(chainId);
                if (!chainApi) {
                    continue;
                }
                if (attachObs) {
                    attachObserver(structuralObservers, "id " + chainId, "devices", onStructureChanged);
                }
                var chainDevices = getChildIds(chainApi, "devices");
                var chainExit = walkDeviceList(chainDevices, cumulativeMs, state, attachObs);
                if (chainExit > maxChainExitMs) {
                    maxChainExitMs = chainExit;
                }
            }

            var returnChainIds = getChildIds(devApi, "return_chains");
            var maxReturnExitMs = maxChainExitMs;
            for (var r = 0; r < returnChainIds.length; r++) {
                var rChainId = returnChainIds[r];
                var rChainApi = makeApiById(rChainId);
                if (!rChainApi) {
                    continue;
                }
                if (attachObs) {
                    attachObserver(structuralObservers, "id " + rChainId, "devices", onStructureChanged);
                }
                var rChainDevices = getChildIds(rChainApi, "devices");
                var rChainExit = walkDeviceList(rChainDevices, maxChainExitMs, state, attachObs);
                if (rChainExit > maxReturnExitMs) {
                    maxReturnExitMs = rChainExit;
                }
            }

            cumulativeMs = Math.max(maxReturnExitMs, cumulativeMs + devLatencyMs);
        } else {
            cumulativeMs += devLatencyMs;
        }
    }

    return cumulativeMs;
}

function scanUpstreamLatency(attachObs) {
    isScanning = true;
    var state = { found: false, foundLatencyMs: 0.0 };

    try {
        var selfApi = new LiveAPI(null, "this_device");
        if (!selfApi || !selfApi.id || parseInt(selfApi.id, 10) === 0) {
            isScanning = false;
            return;
        }
        thisDeviceId = parseInt(selfApi.id, 10);

        // Fast-path for latency-only updates & fallback polls on regular non-group tracks:
        // avoids traversing dozens of unrelated tracks on Max's main UI thread.
        if (!attachObs && cachedFastTrackId > 0) {
            var fastTrackApi = makeApiById(cachedFastTrackId);
            if (fastTrackApi) {
                walkDeviceList(getChildIds(fastTrackApi, "devices"), 0.0, state, false);
                if (state.found) {
                    var fastLatencyMs = Math.max(0.0, state.foundLatencyMs);
                    var fastChanged = Math.abs(fastLatencyMs - upstreamLatencyMs) > 0.001;
                    upstreamLatencyMs = fastLatencyMs;
                    if (fastChanged) {
                        emitPdcReadout(upstreamLatencyMs);
                        syncLocalTransport(true);
                    }
                    isScanning = false;
                    return;
                }
            }
            // Device moved tracks; fall through to full scan
            cachedFastTrackId = 0;
        }

        if (attachObs) {
            disposeObservers(structuralObservers);
            disposeObservers(latencyObservers);
            cachedFastTrackId = 0;
        }

        var songApi = new LiveAPI(null, "live_set");
        if (!songApi || !songApi.id || parseInt(songApi.id, 10) === 0) {
            isScanning = false;
            return;
        }

        if (attachObs) {
            attachObserver(structuralObservers, "live_set", "tracks", onStructureChanged);
            attachObserver(structuralObservers, "live_set", "return_tracks", onStructureChanged);
            attachObserver(latencyObservers, "live_set", "tempo", onSongTransportMetaChanged);
            attachObserver(latencyObservers, "live_set", "signature_numerator", onSongTransportMetaChanged);
            attachObserver(latencyObservers, "live_set", "signature_denominator", onSongTransportMetaChanged);
        }

        // 1. Build track graph and parent -> children Group hierarchy
        var trackIds = getChildIds(songApi, "tracks");
        var trackMap = {};
        var childrenByGroup = {};

        for (var i = 0; i < trackIds.length; i++) {
            var tId = trackIds[i];
            var tApi = makeApiById(tId);
            if (!tApi) {
                continue;
            }
            if (attachObs) {
                attachObserver(structuralObservers, "id " + tId, "devices", onStructureChanged);
                attachObserver(structuralObservers, "id " + tId, "group_track", onStructureChanged);
            }
            var groupId = parseSingleId(tApi.get("group_track"));
            trackMap[tId] = {
                id: tId,
                groupId: groupId,
                devices: getChildIds(tApi, "devices"),
                sends: readTrackSendLevels(tApi),
                evaluated: false,
                visiting: false,
                exitLatencyMs: 0.0
            };
            if (groupId > 0) {
                if (!childrenByGroup[groupId]) {
                    childrenByGroup[groupId] = [];
                }
                childrenByGroup[groupId].push(tId);
            }
        }

        // 2. Bottom-up memoized track evaluation (children before Group track)
        function evaluateTrack(trackId) {
            var node = trackMap[trackId];
            if (!node) {
                return 0.0;
            }
            if (node.evaluated) {
                return node.exitLatencyMs;
            }
            if (node.visiting) {
                return 0.0;
            }
            node.visiting = true;

            var incomingMs = 0.0;
            var children = childrenByGroup[trackId];
            var isGroup = !!(children && children.length > 0);
            if (isGroup) {
                for (var c = 0; c < children.length; c++) {
                    var childExit = evaluateTrack(children[c]);
                    if (childExit > incomingMs) {
                        incomingMs = childExit;
                    }
                }
            }

            var wasFoundBefore = state.found;
            node.exitLatencyMs = walkDeviceList(node.devices, incomingMs, state, attachObs);
            if (!wasFoundBefore && state.found && !isGroup) {
                // Safe to use single-track fast path for future polls & latency updates
                cachedFastTrackId = trackId;
            }
            node.visiting = false;
            node.evaluated = true;
            return node.exitLatencyMs;
        }

        var maxTopLevelExitMs = 0.0;
        for (var t = 0; t < trackIds.length; t++) {
            var exitMs = evaluateTrack(trackIds[t]);
            var tn = trackMap[trackIds[t]];
            if (tn && tn.groupId === 0 && exitMs > maxTopLevelExitMs) {
                maxTopLevelExitMs = exitMs;
            }
        }

        // 3. Evaluate Return Tracks
        var returnIds = getChildIds(songApi, "return_tracks");
        var maxReturnExitMs = 0.0;
        for (var r = 0; r < returnIds.length; r++) {
            var retId = returnIds[r];
            var retApi = makeApiById(retId);
            if (!retApi) {
                continue;
            }
            if (attachObs) {
                attachObserver(structuralObservers, "id " + retId, "devices", onStructureChanged);
            }
            var retIncomingMs = 0.0;
            for (var s = 0; s < trackIds.length; s++) {
                var src = trackMap[trackIds[s]];
                if (src && src.sends && r < src.sends.length && src.sends[r] > 0.0001) {
                    if (src.exitLatencyMs > retIncomingMs) {
                        retIncomingMs = src.exitLatencyMs;
                    }
                }
            }
            var retExit = walkDeviceList(getChildIds(retApi, "devices"), retIncomingMs, state, attachObs);
            if (retExit > maxReturnExitMs) {
                maxReturnExitMs = retExit;
            }
        }

        // 4. Evaluate Master Track
        var masterId = parseSingleId(songApi.get("master_track"));
        if (masterId > 0) {
            var masterApi = makeApiById(masterId);
            if (masterApi) {
                if (attachObs) {
                    attachObserver(structuralObservers, "id " + masterId, "devices", onStructureChanged);
                }
                var masterIn = Math.max(maxTopLevelExitMs, maxReturnExitMs);
                walkDeviceList(getChildIds(masterApi, "devices"), masterIn, state, attachObs);
            }
        }

        var newLatencyMs = state.found ? Math.max(0.0, state.foundLatencyMs) : 0.0;
        var changed = Math.abs(newLatencyMs - upstreamLatencyMs) > 0.001;
        upstreamLatencyMs = newLatencyMs;

        emitPdcReadout(upstreamLatencyMs);
        if (changed) {
            syncLocalTransport(true);
        }
    } catch (err) {
        post("PDC_Wrapper scanner error: " + err + "\n");
    } finally {
        isScanning = false;
    }
}

// -----------------------------------------------------------------------------
// Shifted Local Transport Engine (#0_pdc_transport)
// -----------------------------------------------------------------------------

function computeShiftedTicks(hostTicks, latencyMs, bpm) {
    if (!isFinite(hostTicks) || hostTicks < 0) {
        return 0.0;
    }
    var safeLatencyMs = (isFinite(latencyMs) && latencyMs > 0) ? latencyMs : 0.0;
    var safeBpm = (isFinite(bpm) && bpm > 0) ? bpm : 120.0;
    var latencyBeats = (safeLatencyMs / 1000.0) * (safeBpm / 60.0);
    var latencyTicks = latencyBeats * TICKS_PER_BEAT;
    return Math.max(0.0, hostTicks - latencyTicks);
}

function refreshSongMetaFromLiveSet() {
    try {
        var songApi = new LiveAPI(null, "live_set");
        if (!songApi || !songApi.id || parseInt(songApi.id, 10) === 0) {
            return;
        }
        var bpm = getSafeNumber(songApi, "tempo", hostBpm);
        var num = Math.round(getSafeNumber(songApi, "signature_numerator", hostSigNum));
        var den = Math.round(getSafeNumber(songApi, "signature_denominator", hostSigDen));

        var metaChanged = false;
        if (bpm > 1.0 && Math.abs(bpm - hostBpm) > 0.001) {
            hostBpm = bpm;
            metaChanged = true;
        }
        if (num > 0 && den > 0 && (num !== hostSigNum || den !== hostSigDen)) {
            hostSigNum = num;
            hostSigDen = den;
            metaChanged = true;
        }
        if (metaChanged) {
            outlet(0, "tempo", hostBpm);
            outlet(0, "timesig", hostSigNum, hostSigDen);
            syncLocalTransport(true);
        }
    } catch (e) {
        // Ignore if LiveAPI is temporarily unavailable
    }
}

function syncLocalTransport(forceSeek) {
    var hostTicks = Math.max(0.0, hostRawBeats * TICKS_PER_BEAT);
    var now = nowWallMs();

    var needsSeek = !!forceSeek;
    if (!needsSeek && hostPlaying === 1) {
        if (lastSyncHostTicks < 0) {
            needsSeek = true;
        } else {
            // Predict expected ticks elapsed since last sync to detect loops or timeline jumps
            var elapsedSec = Math.max(0.0, (now - lastSyncWallMs) / 1000.0);
            var expectedTicks = lastSyncHostTicks + elapsedSec * (hostBpm / 60.0) * TICKS_PER_BEAT;
            if (Math.abs(hostTicks - expectedTicks) > SEEK_JUMP_THRESHOLD_TICKS) {
                needsSeek = true;
            }
        }
    }

    if (needsSeek) {
        var shiftedTicks = computeShiftedTicks(hostTicks, upstreamLatencyMs, hostBpm);
        outlet(0, "tempo", hostBpm);
        outlet(0, "timesig", hostSigNum, hostSigDen);
        outlet(1, shiftedTicks);
        lastSyncHostTicks = hostTicks;
        lastSyncWallMs = now;
    }
}

function emitPdcReadout(latencyMs) {
    var formatted = (Math.round(latencyMs * 10.0) / 10.0).toFixed(1);
    outlet(2, "set", "\u25CF PDC: -" + formatted + " ms");
}

// -----------------------------------------------------------------------------
// Message Handlers (from plugsync~, vst~, and live.thisdevice)
// -----------------------------------------------------------------------------

function host_state(playing) {
    var nextPlaying = playing ? 1 : 0;
    var stateChanged = (nextPlaying !== hostPlaying);
    hostPlaying = nextPlaying;

    if (stateChanged) {
        if (hostPlaying === 1) {
            refreshSongMetaFromLiveSet();
            syncLocalTransport(true);
            outlet(0, 1);
        } else {
            outlet(0, 0);
            lastSyncHostTicks = -1.0;
        }
    }
}

function host_ticks(rawBeats) {
    var beats = Number(rawBeats);
    if (!isFinite(beats) || beats < 0) {
        return;
    }
    hostRawBeats = beats;
    if (hostPlaying === 1) {
        syncLocalTransport(false);
    }
}

function host_timesig(num, den) {
    var n = parseInt(num, 10);
    var d = parseInt(den, 10);
    if (n > 0 && d > 0 && (n !== hostSigNum || d !== hostSigDen)) {
        hostSigNum = n;
        hostSigDen = d;
        outlet(0, "timesig", hostSigNum, hostSigDen);
        if (hostPlaying === 1) {
            syncLocalTransport(true);
        }
    }
}

function host_bpm(bpmVal) {
    var bpm = Number(bpmVal);
    if (isFinite(bpm) && bpm > 1.0 && Math.abs(bpm - hostBpm) > 0.001) {
        hostBpm = bpm;
        outlet(0, "tempo", hostBpm);
        if (hostPlaying === 1) {
            syncLocalTransport(true);
        }
    }
}

/**
 * Receives `hosted_latency <samples>` routed from `vst~` `get -10` reply
 * and forwards it to `live.thisdevice` so Ableton Live registers our hosted plugin's PDC.
 */
function hosted_latency(samples) {
    var lat = Math.max(0, Math.round(Number(samples) || 0));
    if (lat !== reportedHostedLatencySamples) {
        reportedHostedLatencySamples = lat;
        outlet(3, "latency", lat);
    }
}

// -----------------------------------------------------------------------------
// Task Scheduling
// -----------------------------------------------------------------------------

function runFullRescanTask() {
    scanUpstreamLatency(true);
}

function runFastRecalcTask() {
    scanUpstreamLatency(false);
}

function runFallbackPollTask() {
    if (!isInitialized || isScanning) {
        return;
    }
    scanUpstreamLatency(false);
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

function startFallbackPoll() {
    if (pollTask) {
        pollTask.cancel();
    }
    pollTask = new Task(runFallbackPollTask, this);
    pollTask.interval = FALLBACK_POLL_MS;
    pollTask.repeat(-1);
}

// -----------------------------------------------------------------------------
// Lifecycle Entrypoints
// -----------------------------------------------------------------------------

function init() {
    isInitialized = true;
    refreshSongMetaFromLiveSet();
    scanUpstreamLatency(true);
    outlet(0, "tempo", hostBpm);
    outlet(0, "timesig", hostSigNum, hostSigDen);
    startFallbackPoll();
}

function rescan() {
    isInitialized = true;
    scanUpstreamLatency(true);
}

function bang() {
    rescan();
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
    if (pollTask) {
        pollTask.cancel();
        pollTask = null;
    }
    disposeObservers(structuralObservers);
    disposeObservers(latencyObservers);
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        init: init,
        rescan: rescan,
        notifydeleted: notifydeleted,
        scanUpstreamLatency: scanUpstreamLatency,
        computeShiftedTicks: computeShiftedTicks,
        host_state: host_state,
        host_ticks: host_ticks,
        host_timesig: host_timesig,
        host_bpm: host_bpm,
        hosted_latency: hosted_latency,
        getUpstreamLatencyMs: function () { return upstreamLatencyMs; }
    };
}
