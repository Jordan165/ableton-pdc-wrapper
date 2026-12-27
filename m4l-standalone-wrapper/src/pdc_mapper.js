/**
 * src/pdc_mapper.js
 *
 * Ableton Configure-style 8-slot Parameter Mapper for Standalone PDC_Wrapper.amxd.
 * Decouples all parameter-learning, naming, bidirectional sync, and vst~ metadata
 * handling from the Max patcher UI.
 *
 * Outlets:
 *   0 -> Parameter messages to [vst~] inlet 0: "<paramIndex:int> <value:float>"
 *   1 -> Status hint message to [live.comment] (varname "status_hint"): "set <text>"
 *   2 -> Plugin name message to [live.comment] (varname "plugin_name_label"): "set <name>"
 *   3 -> Query trigger to [vst~] inlet 0 ("params", "get -10") after plugin load
 */

inlets = 1;
outlets = 4;
autowatch = 1;

var NUM_SLOTS = 8;

var mapMode = false;
var isSyncing = false;
var uiWindowOpen = false;
var currentPluginName = "No Plugin Loaded";

// 1-based parameter name cache populated by vst~ `params` dump (outlet 2)
var paramNames = [];
var collectingParamNames = false;

// Slot index [0..7] -> hosted 1-based parameter index (-1 if unmapped)
var slotToParam = [-1, -1, -1, -1, -1, -1, -1, -1];
var slotNames = [
    "Map 1", "Map 2", "Map 3", "Map 4",
    "Map 5", "Map 6", "Map 7", "Map 8"
];

// -----------------------------------------------------------------------------
// UI & Patcher Helpers
// -----------------------------------------------------------------------------

function setHint(text) {
    outlet(1, "set", String(text));
}

function setPluginLabel(name) {
    currentPluginName = name && String(name).length > 0 ? String(name) : "No Plugin Loaded";
    outlet(2, "set", currentPluginName);
}

function getDialBox(slotIndex) {
    if (typeof this.patcher === "undefined" || !this.patcher) {
        return null;
    }
    return this.patcher.getnamed("map_dial_" + (slotIndex + 1));
}

function updateDialShortName(slotIndex, label) {
    slotNames[slotIndex] = label;
    var dial = getDialBox(slotIndex);
    if (dial) {
        try {
            dial.message("_parameter_shortname", label);
        } catch (e) {
            // Ignore in headless test environment
        }
    }
}

function setDialSilent(slotIndex, normalizedValue) {
    var dial = getDialBox(slotIndex);
    if (dial) {
        try {
            dial.message("set", Math.max(0.0, Math.min(1.0, normalizedValue)));
        } catch (e) {
            // Ignore in headless test environment
        }
    }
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
        if (slotToParam[i] >= 0) {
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
    if (s.length > 14) {
        return s.substring(0, 14);
    }
    return s;
}

// -----------------------------------------------------------------------------
// vst~ Plugin Load, Parameter Name Cache, & UI Toggle
// -----------------------------------------------------------------------------

/**
 * Triggered when `vst~` dumpout reports a loaded plugin (e.g. `plug_loaded ShaperBox 3`).
 */
function plug_loaded() {
    var parts = [];
    for (var i = 0; i < arguments.length; i++) {
        parts.push(String(arguments[i]));
    }
    var name = parts.join(" ").replace(/\.vst3$/i, "").replace(/\.component$/i, "").replace(/\.vst$/i, "");
    if (!name) {
        name = "Loaded Plugin";
    }
    setPluginLabel(name);

    // Reset parameter name cache and query vst~ for parameter names + latency
    paramNames = [];
    collectingParamNames = true;
    uiWindowOpen = false;

    outlet(3, "params");
    outlet(3, "get", -10);
    setHint("Loaded (" + countMappedSlots() + "/" + NUM_SLOTS + " mapped)");
}

/**
 * Receives each parameter name symbol from `vst~` outlet 2 after `params` is sent.
 */
function param_name() {
    var parts = [];
    for (var i = 0; i < arguments.length; i++) {
        parts.push(String(arguments[i]));
    }
    var name = parts.join(" ");
    paramNames.push(name);

    // If a slot was already mapped to this 1-based index, refresh its label
    var paramIdx = paramNames.length;
    var slot = findSlotForParam(paramIdx);
    if (slot >= 0) {
        updateDialShortName(slot, sanitizeParamLabel(name, paramIdx));
    }
}

/**
 * Toggles hosted plugin native editor window (`open` / `wclose`).
 */
function toggle_ui() {
    uiWindowOpen = !uiWindowOpen;
    outlet(3, uiWindowOpen ? "open" : "wclose");
}

// -----------------------------------------------------------------------------
// Map Mode & Bidirectional Parameter Sync
// -----------------------------------------------------------------------------

function set_map_mode(enabled) {
    mapMode = !!enabled;
    if (mapMode) {
        if (countMappedSlots() >= NUM_SLOTS) {
            setHint("All 8 slots full");
        } else {
            setHint("Touch param...");
        }
    } else {
        var mapped = countMappedSlots();
        setHint(mapped > 0 ? ("Ready (" + mapped + "/" + NUM_SLOTS + " mapped)") : "Ready");
    }
}

/**
 * Called when `vst~` outlet 3 emits a parameter change `<paramIndex> <floatVal>`.
 * Negative indices (e.g. -10 latency) are ignored here (handled by pdc_scanner.js).
 */
function vst_param(paramIndex, value) {
    var idx = parseInt(paramIndex, 10);
    var val = Number(value);
    if (isNaN(idx) || idx < 1 || !isFinite(val)) {
        return;
    }
    if (isSyncing) {
        return;
    }

    var slot = findSlotForParam(idx);

    if (slot < 0 && mapMode) {
        slot = findFirstFreeSlot();
        if (slot < 0) {
            setHint("All 8 slots full");
            return;
        }
        slotToParam[slot] = idx;
        var rawName = (idx >= 1 && idx <= paramNames.length) ? paramNames[idx - 1] : ("Param " + idx);
        var label = sanitizeParamLabel(rawName, idx);
        updateDialShortName(slot, label);
        setHint("Mapped: " + label);
    }

    if (slot >= 0) {
        isSyncing = true;
        setDialSilent(slot, val);
        isSyncing = false;
    }
}

/**
 * Called when the user or Ableton automation moves `live.dial` slot [0..7].
 */
function dial(slotIndex, value) {
    var slot = parseInt(slotIndex, 10);
    var val = Number(value);
    if (isNaN(slot) || slot < 0 || slot >= NUM_SLOTS || !isFinite(val)) {
        return;
    }
    if (isSyncing) {
        return;
    }

    var hostedParamIdx = slotToParam[slot];
    if (hostedParamIdx < 1) {
        return;
    }

    isSyncing = true;
    outlet(0, hostedParamIdx, Math.max(0.0, Math.min(1.0, val)));
    isSyncing = false;
}

/**
 * Resets all 8 mappings and restores default "Map 1" .. "Map 8" labels.
 */
function clear_maps() {
    for (var i = 0; i < NUM_SLOTS; i++) {
        slotToParam[i] = -1;
        updateDialShortName(i, "Map " + (i + 1));
    }
    setHint(mapMode ? "Touch param..." : "Ready");
}

// -----------------------------------------------------------------------------
// Pattr State Persistence (saves/restores slot mappings in Live Sets & .adv)
// -----------------------------------------------------------------------------

function getvalueof() {
    return slotToParam.slice();
}

function setvalueof() {
    for (var i = 0; i < NUM_SLOTS; i++) {
        var idx = (i < arguments.length) ? parseInt(arguments[i], 10) : -1;
        if (!isNaN(idx) && idx >= 1) {
            slotToParam[i] = idx;
            var rawName = (idx <= paramNames.length) ? paramNames[idx - 1] : ("Param " + idx);
            updateDialShortName(i, sanitizeParamLabel(rawName, idx));
        } else {
            slotToParam[i] = -1;
            updateDialShortName(i, "Map " + (i + 1));
        }
    }
}

function init() {
    setHint("Ready");
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        init: init,
        plug_loaded: plug_loaded,
        param_name: param_name,
        toggle_ui: toggle_ui,
        set_map_mode: set_map_mode,
        vst_param: vst_param,
        dial: dial,
        clear_maps: clear_maps,
        getvalueof: getvalueof,
        setvalueof: setvalueof,
        getSlotToParam: function () { return slotToParam.slice(); },
        getSlotNames: function () { return slotNames.slice(); }
    };
}
