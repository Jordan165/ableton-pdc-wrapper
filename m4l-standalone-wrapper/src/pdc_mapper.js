/**
 * src/pdc_mapper.js
 *
 * Ableton Configure-style 24-slot Horizontal Fader Parameter Mapper +
 * Plugin Dropdown Scanner + Drag-and-Drop (`dropfile`) Loader for
 * Standalone PDC_Wrapper.amxd.
 *
 * Features:
 *   - Plugin Dropdown (`plugin_dropdown` umenu): scans standard VST3 / AU / VST
 *     plugin folders (including manufacturer subfolders up to depth 2) using Max's
 *     built-in Folder API and loads any selected plugin into `vst~` in one click.
 *   - Drag-and-Drop (`plugin_dropzone` dropfile): accepts `.vst3`, `.component`,
 *     `.vst`, and `.dll` files/bundles dragged from Finder / File Explorer and
 *     loads them straight into `vst~`.
 *   - 24 horizontal `live.slider` slots (`map_slider_1`..`map_slider_24`) and
 *     24 matching `×` delete buttons (`map_del_1`..`map_del_24`), all hidden by default.
 *   - One-by-one reveal, Map-mode-only `×` delete buttons with compaction, and
 *     dynamic device width (`156 / 298 / 430 / 562 px`) via `live.thisdevice`.
 *
 * Outlets:
 *   0 -> Parameter messages to [vst~] inlet 0: "<paramIndex:int> <value:float>"
 *   1 -> Status hint message to [live.comment] (varname "status_hint"): "set <text>"
 *   2 -> Plugin name message to [live.comment] (varname "plugin_name_label"): "set <name>"
 *   3 -> Commands to [vst~] inlet 0 ("plug <path>", "params", "get -10", "open", "wclose")
 *   4 -> Dynamic width command to [deferlow] -> [live.thisdevice]: "setwidth <W:int>"
 */

inlets = 1;
outlets = 5;
autowatch = 1;

var NUM_SLOTS = 24;
var ROWS_PER_COL = 5;
var MAX_COLS = 5;
var DEVICE_HEIGHT = 169;
var MAX_SCAN_DEPTH = 2;

// Width lookup by active column count: 0->156, 1->298, 2->430, 3->562, 4->694, 5->826
var WIDTH_BY_COLS = [156, 298, 430, 562, 694, 826];

var mapMode = false;
var isSyncing = false;
var uiWindowOpen = false;
var currentPluginName = "No Plugin Loaded";
var lastDeviceWidth = 156;

// 1-based parameter name cache populated by vst~ `params` dump (outlet 2)
var paramNames = [];

// Discovered plugin catalog for `plugin_dropdown` umenu (index 0 is header placeholder)
// Each entry: { label: "Name [VST3]", name: "Name", path: "/full/path/Name.vst3", format: "VST3" }
var scannedPlugins = [];

// Slot index [0..23] state
var slotToParam = [];
var slotValues = [];
var slotNames = [];

(function initSlotArrays() {
    for (var i = 0; i < NUM_SLOTS; i++) {
        slotToParam.push(-1);
        slotValues.push(0.0);
        slotNames.push("Map " + (i + 1));
    }
})();

// -----------------------------------------------------------------------------
// Patcher & UI Helpers
// -----------------------------------------------------------------------------

function getPatcherRef() {
    if (typeof this !== "undefined" && this && this.patcher) {
        return this.patcher;
    }
    if (typeof patcher !== "undefined" && patcher) {
        return patcher;
    }
    return null;
}

function getNamedBox(name) {
    var p = getPatcherRef();
    if (!p || typeof p.getnamed !== "function") {
        return null;
    }
    return p.getnamed(name);
}

function sendBoxMsg(varname) {
    var box = getNamedBox(varname);
    if (!box) {
        return;
    }
    var args = [];
    for (var i = 1; i < arguments.length; i++) {
        args.push(arguments[i]);
    }
    try {
        box.message.apply(box, args);
    } catch (e) {
        // Ignore in headless environments
    }
}

function setHint(text) {
    outlet(1, "set", String(text));
}

function setPluginLabel(name) {
    currentPluginName = (name && String(name).length > 0) ? String(name) : "No Plugin Loaded";
    outlet(2, "set", currentPluginName);
}

function updateSliderShortName(slotIndex, label) {
    slotNames[slotIndex] = label;
    sendBoxMsg("map_slider_" + (slotIndex + 1), "_parameter_shortname", label);
}

function setSliderSilent(slotIndex, normalizedValue) {
    var clamped = Math.max(0.0, Math.min(1.0, Number(normalizedValue) || 0.0));
    slotValues[slotIndex] = clamped;
    sendBoxMsg("map_slider_" + (slotIndex + 1), "set", clamped);
}

function findSlotForParam(paramIndex) {
    for (var i = 0; i < NUM_SLOTS; i++) {
        if (slotToParam[i] === paramIndex) {
            return i;
        }
    }
    return -1;
}

function findFirstFreeSlot() {
    for (var i = 0; i < NUM_SLOTS; i++) {
        if (slotToParam[i] < 0) {
            return i;
        }
    }
    return -1;
}

function countMappedSlots() {
    var n = 0;
    for (var i = 0; i < NUM_SLOTS; i++) {
        if (slotToParam[i] >= 1) {
            n++;
        }
    }
    return n;
}

function sanitizeParamLabel(rawName, paramIndex) {
    var s = rawName ? String(rawName).replace(/^\s+|\s+$/g, "") : "";
    if (!s) {
        return "Param " + paramIndex;
    }
    if (s.length > 16) {
        return s.substring(0, 16);
    }
    return s;
}

function getWidthForMappedCount(mappedCount) {
    var activeCols = mappedCount > 0 ? Math.ceil(mappedCount / ROWS_PER_COL) : 0;
    if (activeCols > MAX_COLS) {
        activeCols = MAX_COLS;
    }
    return WIDTH_BY_COLS[activeCols];
}

/**
 * Synchronizes visibility of all 24 sliders, 24 `×` delete buttons,
 * vertical divider, background panel rect, and `live.thisdevice` width.
 */
function updateDynamicLayout() {
    var mappedCount = countMappedSlots();
    var activeCols = mappedCount > 0 ? Math.ceil(mappedCount / ROWS_PER_COL) : 0;
    if (activeCols > MAX_COLS) {
        activeCols = MAX_COLS;
    }
    var targetWidth = WIDTH_BY_COLS[activeCols];

    for (var i = 0; i < NUM_SLOTS; i++) {
        var isMapped = (slotToParam[i] >= 1);
        sendBoxMsg("map_slider_" + (i + 1), "hidden", isMapped ? 0 : 1);
        sendBoxMsg("map_del_" + (i + 1), "hidden", (isMapped && mapMode) ? 0 : 1);
    }

    sendBoxMsg("vertical_divider", "hidden", activeCols > 0 ? 0 : 1);
    sendBoxMsg("bg_panel", "presentation_rect", 0, 0, targetWidth, DEVICE_HEIGHT);
    lastDeviceWidth = targetWidth;
    outlet(4, "setwidth", targetWidth);
}

// -----------------------------------------------------------------------------
// Plugin Dropdown Scanner (`Folder` API) & Drag-and-Drop (`dropfile`) Loader
// -----------------------------------------------------------------------------

function detectPluginFormat(filename) {
    if (!filename) {
        return null;
    }
    var lower = String(filename).toLowerCase();
    if (/\.vst3$/.test(lower)) {
        return "VST3";
    }
    if (/\.component$/.test(lower)) {
        return "AU";
    }
    if (/\.vst$/.test(lower)) {
        return "VST";
    }
    if (/\.dll$/.test(lower)) {
        return "VST";
    }
    return null;
}

function stripPluginExtension(name) {
    return String(name)
        .replace(/\.vst3$/i, "")
        .replace(/\.component$/i, "")
        .replace(/\.vst$/i, "")
        .replace(/\.dll$/i, "");
}

function extractBasename(fullPath) {
    var cleaned = String(fullPath).replace(/[\/\\]+$/, "");
    var parts = cleaned.split(/[\/\\]/);
    return parts.length > 0 ? parts[parts.length - 1] : cleaned;
}

function isSelfWrapperPlugin(cleanName) {
    var lower = String(cleanName).toLowerCase();
    return lower === "pdc_wrapper" || lower === "pdc wrapper";
}

function getDefaultPluginDirectories() {
    var osName = "";
    if (typeof max !== "undefined" && max && max.os) {
        osName = String(max.os).toLowerCase();
    }

    if (osName.indexOf("win") !== -1) {
        return [
            "C:/Program Files/Common Files/VST3",
            "C:/Program Files/Steinberg/VstPlugins",
            "C:/Program Files/VstPlugins"
        ];
    }

    if (osName.indexOf("mac") !== -1) {
        return [
            "/Library/Audio/Plug-Ins/VST3",
            "~/Library/Audio/Plug-Ins/VST3",
            "/Library/Audio/Plug-Ins/Components",
            "~/Library/Audio/Plug-Ins/Components",
            "/Library/Audio/Plug-Ins/VST",
            "~/Library/Audio/Plug-Ins/VST"
        ];
    }

    // Fallback when OS string is unavailable
    return [
        "/Library/Audio/Plug-Ins/VST3",
        "/Library/Audio/Plug-Ins/Components",
        "C:/Program Files/Common Files/VST3"
    ];
}

function scanDirectoryRecursive(dirPath, depth, seenKeys, results) {
    if (typeof Folder === "undefined") {
        return;
    }
    var folder = null;
    try {
        folder = new Folder(dirPath);
    } catch (e) {
        return;
    }
    if (!folder) {
        return;
    }

    var basePath = folder.pathname ? String(folder.pathname) : String(dirPath);
    if (basePath.length > 0 && !/[\/\\]$/.test(basePath)) {
        basePath += "/";
    }

    try {
        while (!folder.end) {
            var fname = folder.filename ? String(folder.filename) : "";
            var ftype = folder.filetype ? String(folder.filetype) : "";

            if (fname && fname.charAt(0) !== ".") {
                var fmt = detectPluginFormat(fname);
                if (fmt !== null) {
                    var cleanName = stripPluginExtension(fname);
                    if (!isSelfWrapperPlugin(cleanName)) {
                        var dedupKey = cleanName.toLowerCase() + "|" + fmt;
                        if (!seenKeys[dedupKey]) {
                            seenKeys[dedupKey] = true;
                            results.push({
                                label: cleanName + " [" + fmt + "]",
                                name: cleanName,
                                path: basePath + fname,
                                format: fmt
                            });
                        }
                    }
                } else if (ftype === "fold" && depth < MAX_SCAN_DEPTH) {
                    scanDirectoryRecursive(basePath + fname, depth + 1, seenKeys, results);
                }
            }
            folder.next();
        }
    } catch (e) {
        // Ignore unreadable system directories
    } finally {
        try {
            folder.close();
        } catch (closeErr) {
            // Ignore close errors
        }
    }
}

function populateDropdownMenu() {
    sendBoxMsg("plugin_dropdown", "clear");
    if (scannedPlugins.length === 0) {
        sendBoxMsg("plugin_dropdown", "append", "Select Plugin...");
    } else {
        sendBoxMsg("plugin_dropdown", "append", "Select Plugin (" + scannedPlugins.length + ")...");
        for (var i = 0; i < scannedPlugins.length; i++) {
            sendBoxMsg("plugin_dropdown", "append", scannedPlugins[i].label);
        }
    }
    sendBoxMsg("plugin_dropdown", "set", 0);
}

/**
 * Scans system VST3 / AU / VST directories and populates `plugin_dropdown` umenu.
 */
function scan_plugins() {
    var results = [];
    var seenKeys = {};
    var dirs = getDefaultPluginDirectories();

    for (var i = 0; i < dirs.length; i++) {
        scanDirectoryRecursive(dirs[i], 0, seenKeys, results);
    }

    results.sort(function (a, b) {
        var al = a.label.toLowerCase();
        var bl = b.label.toLowerCase();
        if (al < bl) return -1;
        if (al > bl) return 1;
        return 0;
    });

    scannedPlugins = results;
    populateDropdownMenu();

    if (scannedPlugins.length > 0) {
        setHint("Found " + scannedPlugins.length + " plugins");
    } else {
        setHint("Ready (use Load or Drop)");
    }
}

/**
 * Called when the user selects an item from `plugin_dropdown` umenu (0-based index).
 * Index 0 is the "Select Plugin..." placeholder.
 */
function select_plugin(menuIndex) {
    var idx = parseInt(menuIndex, 10);
    if (isNaN(idx) || idx <= 0) {
        return;
    }
    var pluginIdx = idx - 1;
    if (pluginIdx < 0 || pluginIdx >= scannedPlugins.length) {
        return;
    }

    var entry = scannedPlugins[pluginIdx];
    loadPluginByPath(entry.path, entry.name);
}

/**
 * Called when a file/bundle is dragged onto `plugin_dropzone` (`dropfile`).
 */
function drop_plugin() {
    var parts = [];
    for (var i = 0; i < arguments.length; i++) {
        parts.push(String(arguments[i]));
    }
    var rawPath = parts.join(" ").replace(/^\s+|\s+$/g, "");
    if (!rawPath) {
        return;
    }

    // Strip any trailing slash added to macOS .vst3 / .component bundle folders
    var cleanPath = rawPath.replace(/[\/\\]+$/, "");
    var base = extractBasename(cleanPath);
    var fmt = detectPluginFormat(base);

    if (fmt === null) {
        setHint("Drop .vst3 / .component / .vst");
        return;
    }

    var cleanName = stripPluginExtension(base);
    if (isSelfWrapperPlugin(cleanName)) {
        setHint("Cannot nest PDC_Wrapper");
        return;
    }

    loadPluginByPath(cleanPath, cleanName);
}

function loadPluginByPath(fullPath, displayName) {
    setPluginLabel(displayName);
    paramNames = [];
    uiWindowOpen = false;
    outlet(3, "plug", fullPath);
    outlet(3, "params");
    outlet(3, "get", -10);
    setHint("Loaded: " + displayName);
}

// -----------------------------------------------------------------------------
// vst~ Plugin Load Notification, Parameter Name Cache, & UI Toggle
// -----------------------------------------------------------------------------

function plug_loaded() {
    var parts = [];
    for (var i = 0; i < arguments.length; i++) {
        parts.push(String(arguments[i]));
    }
    var raw = parts.join(" ");
    var base = extractBasename(raw);
    var name = stripPluginExtension(base);
    if (!name) {
        name = "Loaded Plugin";
    }
    setPluginLabel(name);

    paramNames = [];
    uiWindowOpen = false;

    outlet(3, "params");
    outlet(3, "get", -10);
    setHint("Loaded (" + countMappedSlots() + "/" + NUM_SLOTS + ")");
}

function param_name() {
    var parts = [];
    for (var i = 0; i < arguments.length; i++) {
        parts.push(String(arguments[i]));
    }
    var name = parts.join(" ");
    paramNames.push(name);

    var paramIdx = paramNames.length;
    var slot = findSlotForParam(paramIdx);
    if (slot >= 0) {
        updateSliderShortName(slot, sanitizeParamLabel(name, paramIdx));
    }
}

function toggle_ui() {
    uiWindowOpen = !uiWindowOpen;
    outlet(3, uiWindowOpen ? "open" : "wclose");
}

// -----------------------------------------------------------------------------
// Map Mode, One-by-One Reveal, Delete & Compaction, Bidirectional Sync
// -----------------------------------------------------------------------------

function set_map_mode(enabled) {
    mapMode = !!enabled;
    updateDynamicLayout();

    var mapped = countMappedSlots();
    if (mapMode) {
        setHint(mapped >= NUM_SLOTS ? "All 24 slots full" : "Touch param...");
    } else {
        setHint(mapped > 0 ? ("Ready (" + mapped + "/" + NUM_SLOTS + ")") : "Ready");
    }
}

function vst_param(paramIndex, value) {
    var idx = parseInt(paramIndex, 10);
    var val = Number(value);
    if (isNaN(idx) || idx < 1 || !isFinite(val)) {
        return;
    }
    if (isSyncing) {
        return;
    }

    var clamped = Math.max(0.0, Math.min(1.0, val));
    var slot = findSlotForParam(idx);

    if (slot < 0 && mapMode) {
        slot = findFirstFreeSlot();
        if (slot < 0) {
            setHint("All 24 slots full");
            return;
        }
        slotToParam[slot] = idx;
        var rawName = (idx >= 1 && idx <= paramNames.length) ? paramNames[idx - 1] : ("Param " + idx);
        var label = sanitizeParamLabel(rawName, idx);
        updateSliderShortName(slot, label);

        isSyncing = true;
        setSliderSilent(slot, clamped);
        isSyncing = false;

        updateDynamicLayout();
        setHint("Mapped: " + label);
        return;
    }

    if (slot >= 0) {
        isSyncing = true;
        setSliderSilent(slot, clamped);
        isSyncing = false;
    }
}

function slider(slotIndex, value) {
    var slot = parseInt(slotIndex, 10);
    var val = Number(value);
    if (isNaN(slot) || slot < 0 || slot >= NUM_SLOTS || !isFinite(val)) {
        return;
    }
    if (isSyncing) {
        return;
    }

    var clamped = Math.max(0.0, Math.min(1.0, val));
    slotValues[slot] = clamped;

    var hostedParamIdx = slotToParam[slot];
    if (hostedParamIdx < 1) {
        return;
    }

    isSyncing = true;
    outlet(0, hostedParamIdx, clamped);
    isSyncing = false;
}

function dial(slotIndex, value) {
    slider(slotIndex, value);
}

function delete_slot(slotIndex) {
    var slot = parseInt(slotIndex, 10);
    if (isNaN(slot) || slot < 0 || slot >= NUM_SLOTS) {
        return;
    }
    if (slotToParam[slot] < 1) {
        return;
    }

    for (var i = slot; i < NUM_SLOTS - 1; i++) {
        slotToParam[i] = slotToParam[i + 1];
        slotValues[i] = slotValues[i + 1];
        slotNames[i] = slotNames[i + 1];
    }

    slotToParam[NUM_SLOTS - 1] = -1;
    slotValues[NUM_SLOTS - 1] = 0.0;
    slotNames[NUM_SLOTS - 1] = "Map " + NUM_SLOTS;

    isSyncing = true;
    for (var j = slot; j < NUM_SLOTS; j++) {
        if (slotToParam[j] >= 1) {
            updateSliderShortName(j, slotNames[j]);
            setSliderSilent(j, slotValues[j]);
        } else {
            updateSliderShortName(j, "Map " + (j + 1));
            setSliderSilent(j, 0.0);
        }
    }
    isSyncing = false;

    updateDynamicLayout();

    var mapped = countMappedSlots();
    if (mapMode) {
        setHint(mapped > 0 ? ("Touch param... (" + mapped + "/24)") : "Touch param...");
    } else {
        setHint(mapped > 0 ? ("Ready (" + mapped + "/" + NUM_SLOTS + ")") : "Ready");
    }
}

function clear_maps() {
    isSyncing = true;
    for (var i = 0; i < NUM_SLOTS; i++) {
        slotToParam[i] = -1;
        slotValues[i] = 0.0;
        updateSliderShortName(i, "Map " + (i + 1));
        setSliderSilent(i, 0.0);
    }
    isSyncing = false;

    updateDynamicLayout();
    setHint(mapMode ? "Touch param..." : "Ready");
}

// -----------------------------------------------------------------------------
// Pattr State Persistence
// -----------------------------------------------------------------------------

function getvalueof() {
    return slotToParam.slice();
}

function setvalueof() {
    var compacted = [];
    for (var i = 0; i < arguments.length && compacted.length < NUM_SLOTS; i++) {
        var idx = parseInt(arguments[i], 10);
        if (!isNaN(idx) && idx >= 1) {
            compacted.push(idx);
        }
    }

    isSyncing = true;
    for (var s = 0; s < NUM_SLOTS; s++) {
        if (s < compacted.length) {
            var pIdx = compacted[s];
            slotToParam[s] = pIdx;
            var rawName = (pIdx <= paramNames.length) ? paramNames[pIdx - 1] : ("Param " + pIdx);
            updateSliderShortName(s, sanitizeParamLabel(rawName, pIdx));
        } else {
            slotToParam[s] = -1;
            slotValues[s] = 0.0;
            updateSliderShortName(s, "Map " + (s + 1));
            setSliderSilent(s, 0.0);
        }
    }
    isSyncing = false;

    updateDynamicLayout();
}

function init() {
    updateDynamicLayout();
    scan_plugins();
    var mapped = countMappedSlots();
    if (mapped > 0) {
        setHint("Ready (" + mapped + "/" + NUM_SLOTS + ")");
    }
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        NUM_SLOTS: NUM_SLOTS,
        WIDTH_BY_COLS: WIDTH_BY_COLS,
        init: init,
        scan_plugins: scan_plugins,
        select_plugin: select_plugin,
        drop_plugin: drop_plugin,
        plug_loaded: plug_loaded,
        param_name: param_name,
        toggle_ui: toggle_ui,
        set_map_mode: set_map_mode,
        vst_param: vst_param,
        slider: slider,
        delete_slot: delete_slot,
        clear_maps: clear_maps,
        getvalueof: getvalueof,
        setvalueof: setvalueof,
        getWidthForMappedCount: getWidthForMappedCount,
        getLastDeviceWidth: function () { return lastDeviceWidth; },
        getScannedPlugins: function () { return scannedPlugins.slice(); },
        getSlotToParam: function () { return slotToParam.slice(); },
        getSlotValues: function () { return slotValues.slice(); },
        getSlotNames: function () { return slotNames.slice(); }
    };
}
