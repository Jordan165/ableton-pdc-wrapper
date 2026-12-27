/**
 * src/pdc_mapper.js
 *
 * Ableton Configure-style 24-slot Horizontal Fader Parameter Mapper +
 * Smart Plugin Browser (Live Search, Favorites ★, Recents ↺, Format Filter) +
 * Drag-and-Drop (`dropfile`) Loader for Standalone PDC_Wrapper.amxd.
 *
 * Features:
 *   - Live Search (`plugin_search` textedit): multi-token substring filtering on every
 *     keystroke (debounced 25ms) + Enter-to-load top match + `×` clear button.
 *   - Format Filter (`format_filter_btn`): cycles `All / VST3 / AU / VST` to cut duplicate
 *     plugin formats by 50-65% in one click.
 *   - Favorites (`fav_btn` ★) & Recents (↺, up to 8): pinned right at the top of the
 *     dropdown and shared/persisted across instances & sessions via Max `Dict` + JSON.
 *   - Drag-and-Drop (`plugin_dropzone` dropfile): accepts `.vst3`, `.component`, `.vst`, `.dll`.
 *   - 24 horizontal `live.slider` slots + 24 matching `×` delete buttons (Map-mode-only),
 *     one-by-one reveal, gap-free compaction, and dynamic device width via `live.thisdevice`.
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
var MAX_RECENTS = 8;
var SEARCH_DEBOUNCE_MS = 25;
var NOTIFY_DEBOUNCE_MS = 250;
var DEFER_MENU_THRESHOLD = 80;
var SHARED_DICT_NAME = "pdc_wrapper_shared_prefs";
var CATALOG_DICT_NAME = "pdc_wrapper_plugin_catalog";

// Width lookup by active column count: 0->156, 1->298, 2->430, 3->562, 4->694, 5->826
var WIDTH_BY_COLS = [156, 298, 430, 562, 694, 826];

var mapMode = false;
var isSyncing = false;
var uiWindowOpen = false;
var currentPluginName = "No Plugin Loaded";
var currentPluginPath = "";
var lastDeviceWidth = 156;
var lastSentWidth = -1;

// Smart Plugin Browser state
var scannedPlugins = [];       // Full discovered catalog
var dropdownEntries = [null];  // 1-to-1 lookup from umenu index -> plugin entry (or null)
var lastDropdownFingerprint = "";
var lastFirstMatch = null;
var searchQuery = "";
var formatFilter = "ALL";      // "ALL" | "VST3" | "AU" | "VST"
var favoritePaths = [];
var recentPaths = [];
var pendingEnterLoad = false;
var searchTask = null;
var verifyRestoreTask = null;
var notifyTask = null;
var deferredPopulateTask = null;
var sharedPrefsDict = null;
var sharedCatalogDict = null;
var boxCache = {};
var lastHiddenState = {};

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
    if (boxCache[name]) {
        return boxCache[name];
    }
    var p = getPatcherRef();
    if (!p || typeof p.getnamed !== "function") {
        return null;
    }
    var box = p.getnamed(name);
    if (box) {
        boxCache[name] = box;
    }
    return box;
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

function setBoxHidden(varname, hiddenVal) {
    var next = hiddenVal ? 1 : 0;
    if (lastHiddenState[varname] === next) {
        return;
    }
    lastHiddenState[varname] = next;
    sendBoxMsg(varname, "hidden", next);
}

function notifyStateChanged() {
    if (notifyTask) {
        notifyTask.cancel();
    }
    if (typeof notifyclients === "function") {
        try {
            notifyclients();
        } catch (e) {
            // Ignore in headless test environments
        }
    }
}

function notifyStateChangedDebounced() {
    if (typeof Task === "undefined") {
        notifyStateChanged();
        return;
    }
    if (!notifyTask) {
        notifyTask = new Task(notifyStateChanged, this);
    }
    notifyTask.cancel();
    notifyTask.schedule(NOTIFY_DEBOUNCE_MS);
}

function getHostedPluginFromVst() {
    var box = getNamedBox("vst_host");
    if (!box || typeof box.getattr !== "function") {
        return "";
    }
    try {
        var plug = box.getattr("currentplug");
        if (Array.isArray(plug)) {
            plug = plug.length > 0 ? plug[0] : "";
        }
        var s = plug ? String(plug).replace(/^\s+|\s+$/g, "") : "";
        if (!s || s === "<none>" || s === "none") {
            return "";
        }
        return s;
    } catch (e) {
        return "";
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

function updateDynamicLayout() {
    var mappedCount = countMappedSlots();
    var activeCols = mappedCount > 0 ? Math.ceil(mappedCount / ROWS_PER_COL) : 0;
    if (activeCols > MAX_COLS) {
        activeCols = MAX_COLS;
    }
    var targetWidth = WIDTH_BY_COLS[activeCols];

    for (var i = 0; i < NUM_SLOTS; i++) {
        var isMapped = (slotToParam[i] >= 1);
        setBoxHidden("map_slider_" + (i + 1), isMapped ? 0 : 1);
        setBoxHidden("map_del_" + (i + 1), (isMapped && mapMode) ? 0 : 1);
    }

    setBoxHidden("vertical_divider", activeCols > 0 ? 0 : 1);
    lastDeviceWidth = targetWidth;
    if (targetWidth !== lastSentWidth) {
        lastSentWidth = targetWidth;
        sendBoxMsg("bg_panel", "presentation_rect", 0, 0, targetWidth, DEVICE_HEIGHT);
        outlet(4, "setwidth", targetWidth);
    }
}

// -----------------------------------------------------------------------------
// Shared & Persistent Preferences (Favorites ★, Recents ↺, Format Filter)
// -----------------------------------------------------------------------------

function getOsName() {
    if (typeof max !== "undefined" && max && max.os) {
        return String(max.os).toLowerCase();
    }
    return "";
}

function getPrefsFilePath() {
    var osName = getOsName();
    if (osName.indexOf("mac") !== -1) {
        return "~/Library/Preferences/pdc_wrapper_prefs.json";
    }
    return "pdc_wrapper_prefs.json";
}

function normalizeStringArray(raw) {
    var out = [];
    if (!raw) {
        return out;
    }
    if (Array.isArray(raw)) {
        for (var i = 0; i < raw.length; i++) {
            var s = String(raw[i] || "").replace(/^\s+|\s+$/g, "");
            if (s && out.indexOf(s) === -1) {
                out.push(s);
            }
        }
    } else if (typeof raw === "string") {
        var single = raw.replace(/^\s+|\s+$/g, "");
        if (single) {
            out.push(single);
        }
    }
    return out;
}

function getPrefsDict() {
    if (sharedPrefsDict) {
        return sharedPrefsDict;
    }
    if (typeof Dict === "undefined") {
        return null;
    }
    try {
        sharedPrefsDict = new Dict(SHARED_DICT_NAME);
        return sharedPrefsDict;
    } catch (e) {
        return null;
    }
}

function loadSharedPrefs() {
    var d = getPrefsDict();
    if (!d) {
        return;
    }
    try {
        // Only import from disk if the shared in-memory Dict hasn't been populated yet
        if (!d.contains("loaded")) {
            try {
                d.import_json(getPrefsFilePath());
            } catch (diskErr) {
                // First run — no prefs file on disk yet
            }
            d.set("loaded", 1);
        }
        if (d.contains("favorites")) {
            favoritePaths = normalizeStringArray(d.get("favorites"));
        }
        if (d.contains("recents")) {
            recentPaths = normalizeStringArray(d.get("recents")).slice(0, MAX_RECENTS);
        }
        if (d.contains("formatFilter")) {
            var ff = String(d.get("formatFilter") || "ALL").toUpperCase();
            if (ff === "ALL" || ff === "VST3" || ff === "AU" || ff === "VST") {
                formatFilter = ff;
            }
        }
    } catch (e) {
        // Ignore Dict errors in restricted environments
    }
}

function saveSharedPrefs() {
    var d = getPrefsDict();
    if (!d) {
        return;
    }
    try {
        d.set("loaded", 1);
        d.set("formatFilter", formatFilter);
        if (favoritePaths.length > 0) {
            d.set("favorites", favoritePaths);
        } else if (d.contains("favorites")) {
            d.remove("favorites");
        }
        if (recentPaths.length > 0) {
            d.set("recents", recentPaths);
        } else if (d.contains("recents")) {
            d.remove("recents");
        }
        try {
            d.export_json(getPrefsFilePath());
        } catch (diskErr) {
            // Disk write optional; in-memory shared Dict still persists across all Live instances
        }
    } catch (e) {
        // Ignore Dict errors
    }
}

function isFavoritePath(path) {
    if (!path) {
        return false;
    }
    return favoritePaths.indexOf(path) !== -1;
}

function syncFavoriteButtonUI() {
    var isFav = isFavoritePath(currentPluginPath);
    sendBoxMsg("fav_btn", "set", isFav ? 1 : 0);
}

function syncFormatButtonUI() {
    var label = (formatFilter === "ALL") ? "All" : formatFilter;
    sendBoxMsg("format_filter_btn", "text", label);
    sendBoxMsg("format_filter_btn", "texton", label);
    // Subtle amber text tint when actively filtered, neutral white when All
    if (formatFilter === "ALL") {
        sendBoxMsg("format_filter_btn", "activetextcolor", 0.898, 0.9059, 0.9216, 1.0);
    } else {
        sendBoxMsg("format_filter_btn", "activetextcolor", 0.9608, 0.6196, 0.0431, 1.0);
    }
}

function recordRecentPlugin(fullPath) {
    if (!fullPath) {
        return;
    }
    var updated = [fullPath];
    for (var i = 0; i < recentPaths.length && updated.length < MAX_RECENTS; i++) {
        if (recentPaths[i] !== fullPath) {
            updated.push(recentPaths[i]);
        }
    }
    recentPaths = updated;
    saveSharedPrefs();
}

// -----------------------------------------------------------------------------
// Plugin Dropdown Scanner (`Folder` API), Search, Favorites, Recents & Dropfile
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
    var osName = getOsName();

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

    return [
        "/Library/Audio/Plug-Ins/VST3",
        "/Library/Audio/Plug-Ins/Components",
        "C:/Program Files/Common Files/VST3"
    ];
}

function getAvailableFormatOrder() {
    var osName = getOsName();
    if (osName.indexOf("win") !== -1) {
        return ["ALL", "VST3", "VST"];
    }
    return ["ALL", "VST3", "AU", "VST"];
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

function findEntryByPath(path) {
    for (var i = 0; i < scannedPlugins.length; i++) {
        if (scannedPlugins[i].path === path) {
            return scannedPlugins[i];
        }
    }
    return null;
}

function entryMatchesFormat(entry) {
    if (formatFilter === "ALL") {
        return true;
    }
    return entry.format === formatFilter;
}

function entryMatchesSearch(entry, tokens) {
    if (!tokens || tokens.length === 0) {
        return true;
    }
    var hay = entry.label.toLowerCase();
    for (var i = 0; i < tokens.length; i++) {
        if (hay.indexOf(tokens[i]) === -1) {
            return false;
        }
    }
    return true;
}

function getSearchTokens(query) {
    var trimmed = String(query || "").toLowerCase().replace(/^\s+|\s+$/g, "");
    if (!trimmed) {
        return [];
    }
    return trimmed.split(/\s+/);
}

function getCatalogDict() {
    if (sharedCatalogDict) {
        return sharedCatalogDict;
    }
    if (typeof Dict === "undefined") {
        return null;
    }
    try {
        sharedCatalogDict = new Dict(CATALOG_DICT_NAME);
        return sharedCatalogDict;
    } catch (e) {
        return null;
    }
}

function loadPluginsFromSharedCache() {
    var d = getCatalogDict();
    if (!d) {
        return null;
    }
    try {
        if (!d.contains("catalog_json")) {
            return null;
        }
        var raw = d.get("catalog_json");
        if (typeof raw !== "string" || raw.charAt(0) !== "[") {
            return null;
        }
        var parsed = JSON.parse(raw);
        return Array.isArray(parsed) ? parsed : null;
    } catch (e) {
        return null;
    }
}

function savePluginsToSharedCache(list) {
    var d = getCatalogDict();
    if (!d) {
        return;
    }
    try {
        d.set("catalog_json", JSON.stringify(list));
    } catch (e) {
        // Ignore Dict serialization errors
    }
}

function computeDropdownFingerprint() {
    return formatFilter + "|" + searchQuery + "|" + scannedPlugins.length
        + "|" + favoritePaths.join(",") + "|" + recentPaths.join(",");
}

/**
 * Rebuilds `plugin_dropdown` umenu with:
 *   1. Header placeholder showing live match count & format
 *   2. ★ Favorites matching current format & search
 *   3. ↺ Recents (excluding Favorites) matching current format & search
 *   4. Visual separator (when pinned items exist above remaining catalog)
 *   5. Filtered alphabetical catalog (no duplicate entries)
 * Skips redundant full umenu rebuilds when inputs haven't changed (e.g. loadPluginByPath -> plug_loaded).
 * Returns the first matching plugin entry (for Enter-to-load).
 */
function populateDropdownMenu(forceRebuild) {
    var fingerprint = computeDropdownFingerprint();
    if (!forceRebuild && fingerprint === lastDropdownFingerprint && dropdownEntries.length > 0) {
        return lastFirstMatch;
    }
    lastDropdownFingerprint = fingerprint;

    var tokens = getSearchTokens(searchQuery);
    var isSearching = tokens.length > 0;

    var formatTotal = 0;
    for (var f = 0; f < scannedPlugins.length; f++) {
        if (entryMatchesFormat(scannedPlugins[f])) {
            formatTotal++;
        }
    }

    var favMatches = [];
    var recMatches = [];
    var mainMatches = [];
    var usedPaths = {};

    // 1. Pinned Favorites ★
    for (var i = 0; i < favoritePaths.length; i++) {
        var fp = favoritePaths[i];
        var fEntry = findEntryByPath(fp);
        if (!fEntry) {
            // Keep favorited dropped plugins even if outside standard scan folders
            var fBase = extractBasename(fp);
            var fFmt = detectPluginFormat(fBase);
            if (fFmt) {
                var fName = stripPluginExtension(fBase);
                fEntry = { label: fName + " [" + fFmt + "]", name: fName, path: fp, format: fFmt };
            }
        }
        if (fEntry && entryMatchesFormat(fEntry) && entryMatchesSearch(fEntry, tokens)) {
            favMatches.push(fEntry);
            usedPaths[fEntry.path] = true;
        }
    }

    // 2. Pinned Recents ↺ (up to MAX_RECENTS, skipping duplicates already in Favorites)
    for (var r = 0; r < recentPaths.length; r++) {
        var rp = recentPaths[r];
        if (usedPaths[rp]) {
            continue;
        }
        var rEntry = findEntryByPath(rp);
        if (!rEntry) {
            var rBase = extractBasename(rp);
            var rFmt = detectPluginFormat(rBase);
            if (rFmt) {
                var rName = stripPluginExtension(rBase);
                rEntry = { label: rName + " [" + rFmt + "]", name: rName, path: rp, format: rFmt };
            }
        }
        if (rEntry && entryMatchesFormat(rEntry) && entryMatchesSearch(rEntry, tokens)) {
            recMatches.push(rEntry);
            usedPaths[rEntry.path] = true;
        }
    }

    // 3. Remaining alphabetical catalog
    for (var m = 0; m < scannedPlugins.length; m++) {
        var entry = scannedPlugins[m];
        if (usedPaths[entry.path]) {
            continue;
        }
        if (entryMatchesFormat(entry) && entryMatchesSearch(entry, tokens)) {
            mainMatches.push(entry);
        }
    }

    var totalMatches = favMatches.length + recMatches.length + mainMatches.length;
    var headerText = "Select Plugin...";
    if (isSearching) {
        headerText = (totalMatches > 0)
            ? ("Matches (" + totalMatches + "/" + formatTotal + ")...")
            : "No matches...";
    } else if (formatTotal > 0) {
        headerText = (formatFilter === "ALL")
            ? ("Select Plugin (" + formatTotal + ")...")
            : (formatFilter + " (" + formatTotal + ")...");
    }

    dropdownEntries = [null];
    sendBoxMsg("plugin_dropdown", "clear");
    sendBoxMsg("plugin_dropdown", "append", headerText);

    var firstMatch = null;
    for (var a = 0; a < favMatches.length; a++) {
        if (!firstMatch) firstMatch = favMatches[a];
        dropdownEntries.push(favMatches[a]);
        sendBoxMsg("plugin_dropdown", "append", "\u2605 " + favMatches[a].label);
    }
    for (var b = 0; b < recMatches.length; b++) {
        if (!firstMatch) firstMatch = recMatches[b];
        dropdownEntries.push(recMatches[b]);
        sendBoxMsg("plugin_dropdown", "append", "\u21BA " + recMatches[b].label);
    }
    if ((favMatches.length > 0 || recMatches.length > 0) && mainMatches.length > 0) {
        dropdownEntries.push(null); // Non-selectable visual divider
        sendBoxMsg("plugin_dropdown", "append", "\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500");
    }
    for (var c = 0; c < mainMatches.length; c++) {
        if (!firstMatch) firstMatch = mainMatches[c];
        dropdownEntries.push(mainMatches[c]);
        sendBoxMsg("plugin_dropdown", "append", mainMatches[c].label);
    }

    sendBoxMsg("plugin_dropdown", "set", 0);
    lastFirstMatch = firstMatch;
    return firstMatch;
}

function runDeferredPopulateMenu() {
    populateDropdownMenu(true);
}

function scheduleDeferredPopulateMenu() {
    if (typeof Task === "undefined") {
        populateDropdownMenu(true);
        return;
    }
    if (!deferredPopulateTask) {
        deferredPopulateTask = new Task(runDeferredPopulateMenu, this);
    }
    deferredPopulateTask.cancel();
    // Stagger 35..215ms so opening a set with 15+ wrappers never freezes Live's UI on one frame
    deferredPopulateTask.schedule(35 + Math.floor(Math.random() * 180));
}

function performDiskPluginScan() {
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
    savePluginsToSharedCache(results);
}

/**
 * Called by `init()`: loads the plugin catalog instantaneously from the shared in-memory
 * Max Dict if another PDC_Wrapper already scanned disk in this Ableton session, avoiding
 * N redundant recursive filesystem scans when opening large projects or duplicating.
 */
function loadOrScanPlugins() {
    var cached = loadPluginsFromSharedCache();
    if (cached !== null) {
        scannedPlugins = cached;
    } else {
        performDiskPluginScan();
    }

    if (scannedPlugins.length > DEFER_MENU_THRESHOLD) {
        // Show instant count header while staggering full umenu append across instances
        sendBoxMsg("plugin_dropdown", "clear");
        sendBoxMsg("plugin_dropdown", "append", "Select Plugin (" + scannedPlugins.length + ")...");
        sendBoxMsg("plugin_dropdown", "set", 0);
        lastDropdownFingerprint = "";
        scheduleDeferredPopulateMenu();
    } else {
        populateDropdownMenu(true);
    }

    if (scannedPlugins.length > 0) {
        setHint("Found " + scannedPlugins.length + " plugins");
    } else {
        setHint("Ready (use Load or Drop)");
    }
}

/**
 * Manual `↻` Rescan button handler: always performs a fresh recursive disk scan,
 * updates the shared RAM catalog for all instances, and rebuilds `plugin_dropdown`.
 */
function scan_plugins() {
    performDiskPluginScan();
    populateDropdownMenu(true);

    if (scannedPlugins.length > 0) {
        setHint("Found " + scannedPlugins.length + " plugins");
    } else {
        setHint("Ready (use Load or Drop)");
    }
}

// -----------------------------------------------------------------------------
// Live Search, Format Filter, & Favorite Star Handlers
// -----------------------------------------------------------------------------

function runSearchPollTask() {
    sendBoxMsg("plugin_search", "bang");
}

function scheduleSearchPoll() {
    if (typeof Task === "undefined") {
        sendBoxMsg("plugin_search", "bang");
        return;
    }
    if (!searchTask) {
        searchTask = new Task(runSearchPollTask, this);
    }
    searchTask.cancel();
    searchTask.schedule(SEARCH_DEBOUNCE_MS);
}

/**
 * Receives ASCII keycodes from `plugin_search` (`textedit`) middle outlet.
 * Triggers live debounced filtering on every keystroke, Enter-to-load, and Esc-to-clear.
 */
function search_key(asciiCode) {
    var code = parseInt(asciiCode, 10);
    if (isNaN(code)) {
        return;
    }
    if (code === 32) {
        // Prevent [key] Spacebar Play/Stop handler from firing while typing spaces in Search
        var d = getPrefsDict();
        if (d) {
            try {
                d.set("last_space_ms", (new Date()).getTime());
            } catch (e) {
                // Ignore Dict errors
            }
        }
    }
    if (code === 13 || code === 3) {
        pendingEnterLoad = true;
        return;
    }
    if (code === 27) {
        clear_search();
        return;
    }
    pendingEnterLoad = false;
    scheduleSearchPoll();
}

/**
 * Receives text from `plugin_search` (`textedit` outlet 0 -> `route text`).
 */
function search_text() {
    var parts = [];
    for (var i = 0; i < arguments.length; i++) {
        var token = String(arguments[i]);
        if (token === "bang" && arguments.length === 1) {
            continue;
        }
        parts.push(token);
    }
    var cleaned = parts.join(" ").replace(/^"|"$/g, "").replace(/^\s+|\s+$/g, "");
    searchQuery = cleaned;

    sendBoxMsg("search_placeholder", "hidden", searchQuery.length > 0 ? 1 : 0);
    var firstMatch = populateDropdownMenu();

    if (pendingEnterLoad) {
        pendingEnterLoad = false;
        if (searchQuery.length > 0 && firstMatch) {
            loadPluginByPath(firstMatch.path, firstMatch.name);
            return;
        }
    }

    if (searchQuery.length > 0) {
        var matchCount = 0;
        for (var j = 1; j < dropdownEntries.length; j++) {
            if (dropdownEntries[j] !== null) {
                matchCount++;
            }
        }
        setHint(matchCount > 0 ? ("Found " + matchCount + " (Enter=Load)") : "No matching plugins");
    } else {
        var mapped = countMappedSlots();
        setHint(mapped > 0 ? ("Ready (" + mapped + "/" + NUM_SLOTS + ")") : "Ready");
    }
}

function clear_search() {
    pendingEnterLoad = false;
    searchQuery = "";
    if (searchTask) {
        searchTask.cancel();
    }
    sendBoxMsg("plugin_search", "clear");
    sendBoxMsg("search_placeholder", "hidden", 0);
    populateDropdownMenu();
    var mapped = countMappedSlots();
    setHint(mapped > 0 ? ("Ready (" + mapped + "/" + NUM_SLOTS + ")") : "Ready");
}

function cycle_format() {
    var order = getAvailableFormatOrder();
    var idx = order.indexOf(formatFilter);
    formatFilter = order[(idx + 1) % order.length];
    syncFormatButtonUI();
    saveSharedPrefs();
    populateDropdownMenu();
    setHint("Filter: " + (formatFilter === "ALL" ? "All formats" : formatFilter + " only"));
}

function toggle_favorite(toggleState) {
    if (!currentPluginPath) {
        // Attempt to resolve path by current plugin display name
        for (var i = 0; i < scannedPlugins.length; i++) {
            if (scannedPlugins[i].name.toLowerCase() === currentPluginName.toLowerCase()) {
                currentPluginPath = scannedPlugins[i].path;
                break;
            }
        }
    }
    if (!currentPluginPath) {
        sendBoxMsg("fav_btn", "set", 0);
        setHint("Load a plugin first");
        return;
    }

    var wantFav = !!toggleState;
    var existingIdx = favoritePaths.indexOf(currentPluginPath);
    if (wantFav && existingIdx === -1) {
        favoritePaths.unshift(currentPluginPath);
        setHint("\u2605 Favorited: " + currentPluginName);
    } else if (!wantFav && existingIdx !== -1) {
        favoritePaths.splice(existingIdx, 1);
        setHint("Removed from favorites");
    }

    saveSharedPrefs();
    syncFavoriteButtonUI();
    populateDropdownMenu();
}

/**
 * Called when the user selects an item from `plugin_dropdown` umenu (0-based index).
 */
function select_plugin(menuIndex) {
    var idx = parseInt(menuIndex, 10);
    if (isNaN(idx) || idx <= 0 || idx >= dropdownEntries.length) {
        return;
    }

    var entry = dropdownEntries[idx];
    if (!entry) {
        // Separator clicked; reset selection to placeholder
        sendBoxMsg("plugin_dropdown", "set", 0);
        return;
    }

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
    currentPluginPath = fullPath;
    setPluginLabel(displayName);
    paramNames = [];
    uiWindowOpen = false;
    recordRecentPlugin(fullPath);
    syncFavoriteButtonUI();
    populateDropdownMenu();
    outlet(3, "plug", fullPath);
    outlet(3, "params");
    outlet(3, "get", -10);
    setHint("Loaded: " + displayName);
    notifyStateChanged();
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

    // Resolve full path if loaded via native [Load] file dialog so Recent & ★ Favorite work too!
    if (raw.indexOf("/") !== -1 || raw.indexOf("\\") !== -1) {
        currentPluginPath = raw.replace(/[\/\\]+$/, "");
    } else if (!currentPluginPath || stripPluginExtension(extractBasename(currentPluginPath)).toLowerCase() !== name.toLowerCase()) {
        for (var i = 0; i < scannedPlugins.length; i++) {
            if (scannedPlugins[i].name.toLowerCase() === name.toLowerCase()) {
                currentPluginPath = scannedPlugins[i].path;
                break;
            }
        }
    }
    if (currentPluginPath) {
        recordRecentPlugin(currentPluginPath);
        syncFavoriteButtonUI();
        populateDropdownMenu();
    }

    paramNames = [];
    uiWindowOpen = false;

    outlet(3, "params");
    outlet(3, "get", -10);
    setHint("Loaded (" + countMappedSlots() + "/" + NUM_SLOTS + ")");
    notifyStateChanged();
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
        notifyStateChanged();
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
    notifyStateChangedDebounced();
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
    notifyStateChanged();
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
    notifyStateChanged();
}

// -----------------------------------------------------------------------------
// Pattr State Persistence (Save / Load / Cmd+D Duplicate) & Lifecycle
// -----------------------------------------------------------------------------

function verifyRestoredPlugin() {
    var hosted = getHostedPluginFromVst();
    if (hosted) {
        // vst~ already restored its native Blob preset cleanly — do NOT call `plug`
        // (which would overwrite the restored internal plugin preset with defaults).
        if (currentPluginName === "No Plugin Loaded") {
            var clean = stripPluginExtension(extractBasename(hosted));
            if (clean) {
                setPluginLabel(clean);
            }
        }
        outlet(3, "params");
        outlet(3, "get", -10);
        return;
    }

    // Fallback: if vst~ Blob did not restore a plugin (e.g. cross-machine path or legacy set)
    // and we saved a pluginPath, load it automatically and re-apply mapped slider values.
    if (currentPluginPath) {
        outlet(3, "plug", currentPluginPath);
        outlet(3, "params");
        outlet(3, "get", -10);
        isSyncing = true;
        for (var i = 0; i < NUM_SLOTS; i++) {
            if (slotToParam[i] >= 1) {
                outlet(0, slotToParam[i], slotValues[i]);
            }
        }
        isSyncing = false;
    }
}

function scheduleVerifyRestoredPlugin() {
    if (typeof Task === "undefined") {
        return;
    }
    if (!verifyRestoreTask) {
        verifyRestoreTask = new Task(verifyRestoredPlugin, this);
    }
    verifyRestoreTask.cancel();
    verifyRestoreTask.schedule(350);
}

function getvalueof() {
    return JSON.stringify({
        v: 2,
        pluginName: currentPluginName,
        pluginPath: currentPluginPath,
        slots: slotToParam.slice(),
        names: slotNames.slice(),
        values: slotValues.slice()
    });
}

function setvalueof() {
    var parsedObj = null;
    if (arguments.length >= 1) {
        var joined = "";
        for (var a = 0; a < arguments.length; a++) {
            if (a > 0) joined += " ";
            joined += String(arguments[a]);
        }
        var trimmed = joined.replace(/^\s+|\s+$/g, "");
        if (trimmed.charAt(0) === "{") {
            try {
                parsedObj = JSON.parse(trimmed);
            } catch (e) {
                parsedObj = null;
            }
        }
    }

    var compactedSlots = [];
    var compactedNames = [];
    var compactedValues = [];

    if (parsedObj && typeof parsedObj === "object") {
        if (typeof parsedObj.pluginPath === "string") {
            currentPluginPath = parsedObj.pluginPath;
        }
        if (typeof parsedObj.pluginName === "string" && parsedObj.pluginName.length > 0) {
            setPluginLabel(parsedObj.pluginName);
        }
        var srcSlots = Array.isArray(parsedObj.slots) ? parsedObj.slots : [];
        var srcNames = Array.isArray(parsedObj.names) ? parsedObj.names : [];
        var srcValues = Array.isArray(parsedObj.values) ? parsedObj.values : [];

        for (var i = 0; i < srcSlots.length && compactedSlots.length < NUM_SLOTS; i++) {
            var idx = parseInt(srcSlots[i], 10);
            if (!isNaN(idx) && idx >= 1) {
                compactedSlots.push(idx);
                var nm = (i < srcNames.length && typeof srcNames[i] === "string" && srcNames[i].length > 0)
                    ? srcNames[i]
                    : ((idx <= paramNames.length) ? sanitizeParamLabel(paramNames[idx - 1], idx) : ("Param " + idx));
                compactedNames.push(nm);
                var val = (i < srcValues.length && isFinite(Number(srcValues[i])))
                    ? Math.max(0.0, Math.min(1.0, Number(srcValues[i])))
                    : 0.0;
                compactedValues.push(val);
            }
        }
    } else {
        // Legacy format fallback: flat list of 1-based hosted parameter indices
        for (var k = 0; k < arguments.length && compactedSlots.length < NUM_SLOTS; k++) {
            var legacyIdx = parseInt(arguments[k], 10);
            if (!isNaN(legacyIdx) && legacyIdx >= 1) {
                compactedSlots.push(legacyIdx);
                var legacyName = (legacyIdx <= paramNames.length)
                    ? sanitizeParamLabel(paramNames[legacyIdx - 1], legacyIdx)
                    : ("Param " + legacyIdx);
                compactedNames.push(legacyName);
                compactedValues.push(0.0);
            }
        }
    }

    isSyncing = true;
    for (var s = 0; s < NUM_SLOTS; s++) {
        if (s < compactedSlots.length) {
            slotToParam[s] = compactedSlots[s];
            updateSliderShortName(s, compactedNames[s]);
            setSliderSilent(s, compactedValues[s]);
        } else {
            slotToParam[s] = -1;
            slotValues[s] = 0.0;
            updateSliderShortName(s, "Map " + (s + 1));
            setSliderSilent(s, 0.0);
        }
    }
    isSyncing = false;

    syncFavoriteButtonUI();
    updateDynamicLayout();

    var mapped = countMappedSlots();
    if (mapped > 0) {
        setHint("Ready (" + mapped + "/" + NUM_SLOTS + ")");
    }
    scheduleVerifyRestoredPlugin();
}

function init() {
    loadSharedPrefs();
    syncFormatButtonUI();
    syncFavoriteButtonUI();
    updateDynamicLayout();
    loadOrScanPlugins();

    // If vst~ already restored a hosted plugin from Ableton's saved Blob (e.g. Duplicate / Set load),
    // sync its display name and query params + latency right away.
    var restoredPlug = getHostedPluginFromVst();
    if (restoredPlug) {
        if (currentPluginName === "No Plugin Loaded") {
            var cleanName = stripPluginExtension(extractBasename(restoredPlug));
            if (cleanName) {
                setPluginLabel(cleanName);
                for (var i = 0; i < scannedPlugins.length; i++) {
                    if (scannedPlugins[i].name.toLowerCase() === cleanName.toLowerCase()) {
                        currentPluginPath = scannedPlugins[i].path;
                        break;
                    }
                }
                syncFavoriteButtonUI();
            }
        }
        outlet(3, "params");
        outlet(3, "get", -10);
    }

    var mapped = countMappedSlots();
    if (mapped > 0) {
        setHint("Ready (" + mapped + "/" + NUM_SLOTS + ")");
    }
}

function notifydeleted() {
    if (searchTask) {
        searchTask.cancel();
        searchTask = null;
    }
    if (verifyRestoreTask) {
        verifyRestoreTask.cancel();
        verifyRestoreTask = null;
    }
    if (notifyTask) {
        notifyTask.cancel();
        notifyTask = null;
    }
    if (deferredPopulateTask) {
        deferredPopulateTask.cancel();
        deferredPopulateTask = null;
    }
    boxCache = {};
    lastHiddenState = {};
    lastSentWidth = -1;
    lastDropdownFingerprint = "";
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        NUM_SLOTS: NUM_SLOTS,
        WIDTH_BY_COLS: WIDTH_BY_COLS,
        init: init,
        notifydeleted: notifydeleted,
        scan_plugins: scan_plugins,
        loadOrScanPlugins: loadOrScanPlugins,
        select_plugin: select_plugin,
        drop_plugin: drop_plugin,
        search_key: search_key,
        search_text: search_text,
        clear_search: clear_search,
        cycle_format: cycle_format,
        toggle_favorite: toggle_favorite,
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
        verifyRestoredPlugin: verifyRestoredPlugin,
        getWidthForMappedCount: getWidthForMappedCount,
        getLastDeviceWidth: function () { return lastDeviceWidth; },
        getCurrentPluginName: function () { return currentPluginName; },
        getCurrentPluginPath: function () { return currentPluginPath; },
        getScannedPlugins: function () { return scannedPlugins.slice(); },
        getDropdownEntries: function () { return dropdownEntries.slice(); },
        getFormatFilter: function () { return formatFilter; },
        getFavoritePaths: function () { return favoritePaths.slice(); },
        getRecentPaths: function () { return recentPaths.slice(); },
        getSlotToParam: function () { return slotToParam.slice(); },
        getSlotValues: function () { return slotValues.slice(); },
        getSlotNames: function () { return slotNames.slice(); }
    };
}
