/**
 * src/pdc_mapper.js
 *
 * Ableton Configure-style 24-slot Horizontal Fader Parameter Mapper for
 * Standalone PDC_Wrapper.amxd.
 *
 * Features:
 *   - 24 horizontal `live.slider` slots (`map_slider_1`..`map_slider_24`) and
 *     24 matching `×` delete buttons (`map_del_1`..`map_del_24`), all hidden by default.
 *   - One-by-one reveal: touching a hosted plugin parameter while Map Mode is ON
 *     reveals ONLY the single next available slider, binds it bidirectionally,
 *     and sets its `_parameter_shortname`.
 *   - Individual delete (`×`): visible ONLY while Map Mode is ON; clicking deletes
 *     the slot, compacts all subsequent mappings up by one slot with zero gaps
 *     (re-binding indices, syncing values, and updating labels), and hides the
 *     newly vacated last slot.
 *   - Dynamic device width via `live.thisdevice` (`setwidth W`) + `bg_panel` resize:
 *       0 mapped (0 cols): 156px (vertical_divider hidden)
 *       1-8 mapped (1 col): 298px (vertical_divider shown)
 *       9-16 mapped (2 cols): 430px
 *       17-24 mapped (3 cols): 562px
 *
 * Outlets:
 *   0 -> Parameter messages to [vst~] inlet 0: "<paramIndex:int> <value:float>"
 *   1 -> Status hint message to [live.comment] (varname "status_hint"): "set <text>"
 *   2 -> Plugin name message to [live.comment] (varname "plugin_name_label"): "set <name>"
 *   3 -> Query / UI commands to [vst~] inlet 0 ("params", "get -10", "open", "wclose")
 *   4 -> Dynamic width command to [deferlow] -> [live.thisdevice]: "setwidth <W:int>"
 */

inlets = 1;
outlets = 5;
autowatch = 1;

var NUM_SLOTS = 24;
var ROWS_PER_COL = 8;
var DEVICE_HEIGHT = 169;

// Width lookup by active column count: 0 -> 156, 1 -> 298, 2 -> 430, 3 -> 562
var WIDTH_BY_COLS = [156, 298, 430, 562];

var mapMode = false;
var isSyncing = false;
var uiWindowOpen = false;
var currentPluginName = "No Plugin Loaded";
var lastDeviceWidth = 156;

// 1-based parameter name cache populated by vst~ `params` dump (outlet 2)
var paramNames = [];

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
    if (activeCols > 3) {
        activeCols = 3;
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
    if (activeCols > 3) {
        activeCols = 3;
    }
    var targetWidth = WIDTH_BY_COLS[activeCols];

    // Reveal ONLY mapped sliders; reveal `×` delete buttons ONLY for mapped slots while Map Mode is ON
    for (var i = 0; i < NUM_SLOTS; i++) {
        var isMapped = (slotToParam[i] >= 1);
        sendBoxMsg("map_slider_" + (i + 1), "hidden", isMapped ? 0 : 1);
        sendBoxMsg("map_del_" + (i + 1), "hidden", (isMapped && mapMode) ? 0 : 1);
    }

    // Show vertical divider when at least 1 column is active
    sendBoxMsg("vertical_divider", "hidden", activeCols > 0 ? 0 : 1);

    // Resize background panel to [0, 0, W, 169] and update Ableton device width
    sendBoxMsg("bg_panel", "presentation_rect", 0, 0, targetWidth, DEVICE_HEIGHT);
    lastDeviceWidth = targetWidth;
    outlet(4, "setwidth", targetWidth);
}

// -----------------------------------------------------------------------------
// vst~ Plugin Load, Parameter Name Cache, & UI Toggle
// -----------------------------------------------------------------------------

function plug_loaded() {
    var parts = [];
    for (var i = 0; i < arguments.length; i++) {
        parts.push(String(arguments[i]));
    }
    var name = parts.join(" ")
        .replace(/\.vst3$/i, "")
        .replace(/\.component$/i, "")
        .replace(/\.vst$/i, "");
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

/**
 * Receives parameter changes from `vst~` outlet 3: `<paramIndex> <floatVal>`.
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

        // Reveal ONLY this newly mapped slider (and its × button since Map Mode is ON)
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

/**
 * Called when user or Ableton automation moves horizontal `live.slider` slot [0..23].
 */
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

/**
 * Backwards-compatible alias for slider().
 */
function dial(slotIndex, value) {
    slider(slotIndex, value);
}

/**
 * Deletes a single mapped slot [0..23] and compacts all subsequent active
 * mappings up by one slot so there are zero empty gaps.
 */
function delete_slot(slotIndex) {
    var slot = parseInt(slotIndex, 10);
    if (isNaN(slot) || slot < 0 || slot >= NUM_SLOTS) {
        return;
    }
    if (slotToParam[slot] < 1) {
        return;
    }

    // Shift subsequent slots up by 1
    for (var i = slot; i < NUM_SLOTS - 1; i++) {
        slotToParam[i] = slotToParam[i + 1];
        slotValues[i] = slotValues[i + 1];
        slotNames[i] = slotNames[i + 1];
    }

    // Vacate the final slot
    slotToParam[NUM_SLOTS - 1] = -1;
    slotValues[NUM_SLOTS - 1] = 0.0;
    slotNames[NUM_SLOTS - 1] = "Map " + NUM_SLOTS;

    // Refresh labels and slider values across all slots from `slot` onward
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

/**
 * Resets all 24 mappings, hides all sliders & `×` buttons, and shrinks width to 156px.
 */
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
// Pattr State Persistence (saves/restores 24 slot mappings in Live Sets & .adv)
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
    var mapped = countMappedSlots();
    setHint(mapped > 0 ? ("Ready (" + mapped + "/" + NUM_SLOTS + ")") : "Ready");
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        NUM_SLOTS: NUM_SLOTS,
        WIDTH_BY_COLS: WIDTH_BY_COLS,
        init: init,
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
        getSlotToParam: function () { return slotToParam.slice(); },
        getSlotValues: function () { return slotValues.slice(); },
        getSlotNames: function () { return slotNames.slice(); }
    };
}
