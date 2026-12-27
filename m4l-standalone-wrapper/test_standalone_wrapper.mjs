/**
 * test_standalone_wrapper.mjs
 *
 * Automated Node.js unit tests for Standalone PDC_Wrapper.amxd JS modules:
 *   1. src/pdc_scanner.js (untouched): this_device LOM lookup, shifted transport
 *      tick math, and hosted latency forwarding.
 *   2. src/pdc_mapper.js (refactored 24-fader dynamic Configure-style UI):
 *      - One-by-one reveal (only mapped sliders become visible, never unmapped slots)
 *      - Map-mode-only `×` delete button visibility
 *      - Individual slot delete (`×`) + compaction (zero gaps, shifted indices, values, names)
 *      - Dynamic width calculation (0 -> 156, 1..8 -> 298, 9..16 -> 430, 17..24 -> 562)
 *        with `setwidth` on outlet 4, `bg_panel` presentation_rect resize, and divider visibility
 *      - `Clear` resets all 24 slots, hides all sliders/buttons/divider, shrinks to 156px
 *      - Bidirectional slider <-> vst~ sync & pattr save/restore
 */

import assert from "node:assert/strict";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);

// -----------------------------------------------------------------------------
// Part 1: Verify untouched src/pdc_scanner.js still passes 100%
// -----------------------------------------------------------------------------

const lom = new Map();
const scannerOut = { 0: [], 1: [], 2: [], 3: [], 4: [] };
let currentThisDeviceId = 0;
const liveApiCalls = [];

function reg(id, props) {
    lom.set(id, { id, ...props });
    return id;
}

function idList(...ids) {
    const res = [];
    for (const id of ids) res.push("id", id);
    return res;
}

globalThis.inlets = 1;
globalThis.outlets = 5;
globalThis.autowatch = 1;
globalThis.post = () => {};
globalThis.outlet = (idx, ...args) => {
    scannerOut[idx].push(args);
};
const scheduledTasks = [];
globalThis.Task = class {
    constructor(fn, ctx) {
        this.fn = fn;
        this.ctx = ctx;
        this.interval = 0;
        this.scheduledDelay = null;
        this.active = false;
        scheduledTasks.push(this);
    }
    schedule(ms) {
        this.scheduledDelay = ms;
        this.active = true;
    }
    repeat() { this.active = true; }
    cancel() { this.active = false; }
    fire() {
        if (this.active) {
            this.active = false;
            this.fn.call(this.ctx);
        }
    }
};
globalThis.LiveAPI = class {
    constructor(cb, path) {
        this.cb = cb;
        this.path = path;
        this._property = "";
        if (path === "live_set") this.id = 1;
        else if (path === "this_device") this.id = currentThisDeviceId;
        else if (typeof path === "string" && path.startsWith("id ")) this.id = parseInt(path.slice(3), 10);
        else this.id = 0;
    }
    get property() { return this._property; }
    set property(v) { this._property = v; }
    get(prop) {
        const obj = lom.get(this.id);
        if (!obj || !(prop in obj)) return [];
        const v = obj[prop];
        return Array.isArray(v) ? v : [v];
    }
    call(method, ...args) {
        liveApiCalls.push([this.id, method, ...args]);
        const obj = lom.get(this.id);
        if (obj && method === "start_playing") obj.is_playing = 1;
        if (obj && method === "stop_playing") obj.is_playing = 0;
    }
};

const sharedDictStore = {};
globalThis.Dict = class MockDict {
    constructor(name) {
        if (!sharedDictStore[name]) sharedDictStore[name] = {};
        this._store = sharedDictStore[name];
    }
    contains(k) { return k in this._store; }
    get(k) { return this._store[k]; }
    set(k, v) { this._store[k] = v; }
    remove(k) { delete this._store[k]; }
    import_json() {}
    export_json() {}
};

let mockHostedPlugName = "";
const vstHostMessages = [];
globalThis.patcher = {
    getnamed(name) {
        if (name === "vst_host") {
            return {
                message(...args) { vstHostMessages.push(args); },
                getattr(attr) { return attr === "currentplug" ? mockHostedPlugName : ""; },
            };
        }
        return null;
    },
};

const scanner = require("./src/pdc_scanner.js");

reg(101, { latency_in_ms: 12.0, is_active: 1, can_have_chains: 0 });
reg(102, { latency_in_ms: 18.0, is_active: 0, can_have_chains: 0 }); // Bypassed
reg(121, { latency_in_ms: 5.0, is_active: 1, can_have_chains: 0 });
reg(120, { devices: idList(121) });
reg(131, { latency_in_ms: 35.0, is_active: 1, can_have_chains: 0 });
reg(130, { devices: idList(131) });
reg(103, { latency_in_ms: 35.0, is_active: 1, can_have_chains: 1, chains: idList(120, 130), return_chains: [] });
reg(100, { group_track: idList(200), devices: idList(101, 102, 103), mixer_device: [] });

reg(201, { latency_in_ms: 10.0, is_active: 1, can_have_chains: 0 });
reg(202, { latency_in_ms: 5.0, is_active: 1, can_have_chains: 0 });
reg(203, { latency_in_ms: 0.0, is_active: 1, can_have_chains: 0 });
reg(200, { group_track: ["id", 0], devices: idList(201, 202, 203), mixer_device: [] });

// Add 10 unrelated tracks (40 unrelated devices) to prove track-scoped observers ignore unrelated tracks!
const extraTrackIds = [];
for (let ut = 0; ut < 10; ut++) {
    const tBase = 1000 + ut * 10;
    const dIds = [];
    for (let d = 1; d <= 4; d++) {
        reg(tBase + d, { latency_in_ms: 15.0, is_active: 1, can_have_chains: 0 });
        dIds.push(tBase + d);
    }
    reg(tBase, { group_track: ["id", 0], devices: idList(...dIds), mixer_device: [] });
    extraTrackIds.push(tBase);
}
// Regular track 300 with 1 upstream device (301) + wrapper (302) + 1 downstream device (303)
reg(301, { latency_in_ms: 25.0, is_active: 1, can_have_chains: 0 });
reg(302, { latency_in_ms: 0.0, is_active: 1, can_have_chains: 0 });
reg(303, { latency_in_ms: 40.0, is_active: 1, can_have_chains: 0 });
reg(300, { group_track: ["id", 0], devices: idList(301, 302, 303), mixer_device: [] });

reg(1, {
    tracks: idList(200, 100, 300, ...extraTrackIds),
    return_tracks: [],
    master_track: ["id", 0],
    tempo: 120.0,
    signature_numerator: 4,
    signature_denominator: 4,
    current_song_time: 0.0,
    is_playing: 0,
});

// Verify regular track 300 attaches ONLY minimal scoped observers (<= 10, NOT 70+!)
currentThisDeviceId = 302;
scanner.init();
assert.equal(scanner.getUpstreamLatencyMs(), 25.0, "Regular track must compute exact 25.0 ms upstream latency");
assert.ok(
    scanner.getObserverCount() <= 10,
    `Regular track must attach <= 10 scoped observers (got ${scanner.getObserverCount()}), ignoring 10 unrelated tracks & downstream devices`
);

// Switch back to Group Track 200 wrapper (203) -> must still compute exact 80.0ms AND ignore the 10 unrelated tracks!
currentThisDeviceId = 203;
scanner.init();
assert.equal(scanner.getUpstreamLatencyMs(), 80.0, "Scanner must report 80.0 ms");
assert.ok(
    scanner.getObserverCount() <= 22,
    `Group track must observe ONLY itself + child track 100 (got ${scanner.getObserverCount()}), ignoring 10 unrelated tracks`
);
assert.equal(scanner.getUniqueTransportName(), "pdc_tr_203", "Each instance must bind its own unique LOM device transport name");
assert.equal(scanner.getHasHostedPlugin(), false, "Empty wrapper must start with hasHostedPlugin === false");
assert.ok(
    vstHostMessages.some((m) => m[0] === "bypass" && m[1] === 1),
    "Empty wrapper must bypass vst~ so audio passes untouched"
);
assert.ok(
    vstHostMessages.some((m) => m[0] === "transport" && m[1] === "pdc_tr_203"),
    "vst~ must be bound to unique per-instance transport pdc_tr_203"
);

// Test 0: Empty wrapper MUST NOT drive [transport] or hijack another wrapper's transport!
scannerOut[0].length = 0;
scannerOut[1].length = 0;
scannerOut[4].length = 0;
scanner.host_state(1);
scanner.host_ticks(2.0);
assert.equal(scannerOut[0].length, 0, "Empty wrapper must NOT send play/stop/bang to [transport]");
assert.equal(scannerOut[1].length, 0, "Empty wrapper must NOT seek [transport]");
assert.equal(scannerOut[4].length, 0, "Empty wrapper must NOT schedule pre-roll delay");
scanner.host_state(0);

// Now load a hosted plugin -> unbypasses vst~ and activates isolated shifted transport!
mockHostedPlugName = "Janggo.vst3";
vstHostMessages.length = 0;
scanner.plug_loaded("Janggo.vst3");
assert.equal(scanner.getHasHostedPlugin(), true, "plug_loaded must mark wrapper active");
assert.ok(
    vstHostMessages.some((m) => m[0] === "bypass" && m[1] === 0),
    "plug_loaded must unbypass vst~"
);
assert.ok(Math.abs(scanner.computeShiftedTicks(4800.0, 80.0, 120.0) - (4800.0 - 76.8)) < 1e-6);

// Test A: Starting at Bar 1.1.1 (0.0 beats) with 80ms latency MUST hold local transport in pre-roll
// and schedule high-priority Max [delay] via outlet 4!
scannerOut[0].length = 0;
scannerOut[1].length = 0;
scannerOut[4].length = 0;
scanner.host_state(1);
assert.equal(scanner.getTransportState().inPreroll, true, "Bar 1.1.1 start must enter pre-roll hold");
assert.equal(scanner.getTransportState().localTransportRunning, 0, "Local transport must NOT start early at t=0");
assert.deepEqual(scannerOut[0][scannerOut[0].length - 1], [0], "Must send 0 (stopped) during pre-roll");
assert.deepEqual(scannerOut[1][scannerOut[1].length - 1], [0.0], "Must hold position at 0.0 during pre-roll");
assert.ok(Math.abs(scannerOut[4][scannerOut[4].length - 1][0] - 80.0) < 1e-6, "Outlet 4 must schedule exact 80ms [delay]");

// When high-priority [delay] fires at t=80ms, local transport starts cleanly at 0.0
scannerOut[0].length = 0;
scannerOut[1].length = 0;
scanner.preroll_release();
assert.equal(scanner.getTransportState().inPreroll, false);
assert.equal(scanner.getTransportState().localTransportRunning, 1);
assert.deepEqual(scannerOut[1][scannerOut[1].length - 1], [0.0]);
assert.deepEqual(scannerOut[0][scannerOut[0].length - 1], [1]);

// Test B: Post-start 250ms grace window prevents Beat 1 double-seek glitch;
// 2Hz local_ticks poll fires once then suppresses rapid back-to-back bangs; after grace, drift > 15 ticks corrects!
scannerOut[0].length = 0;
scannerOut[1].length = 0;
scanner.host_ticks(4.0);
assert.deepEqual(scannerOut[0][scannerOut[0].length - 1], ["bang"], "Must poll local transport outlet 7 on first check");
const bangCountAfterFirst = scannerOut[0].length;
scanner.host_ticks(4.05);
assert.equal(scannerOut[0].length, bangCountAfterFirst, "2Hz drift poll must throttle rapid back-to-back [transport] bangs");
scanner.host_ticks(4.0);
scanner.local_ticks(1868.2);
assert.equal(scannerOut[1].length, 0, "Grace window must suppress Beat 1 double-seek glitch");
scanner.clearGraceForTest();
scanner.local_ticks(1868.2);
assert.ok(Math.abs(scannerOut[1][scannerOut[1].length - 1][0] - (1920.0 - 76.8)) < 1e-6, "Must correct drift > 15 ticks after grace");

// Test C: Loop wrap (from 4.0 beats -> 0.0 beats) enters smooth loop-tail instead of cutting off early!
scannerOut[0].length = 0;
scannerOut[1].length = 0;
scanner.host_ticks(0.0);
assert.equal(scanner.getTransportState().inLoopTail, true, "Backward jump must preserve loop tail");
assert.equal(scannerOut[1].length, 0, "Must NOT snap to 0 immediately during loop tail");
scanner.onLoopTailRelease();
assert.equal(scanner.getTransportState().inLoopTail, false);
assert.deepEqual(scannerOut[1][scannerOut[1].length - 1], [0.0], "Loop tail release must snap cleanly to loop start");

// Test D: Pressing Stop preserves 80ms stop-tail drain instead of snapping LFOs/envelopes to 0 mid-audio!
scannerOut[0].length = 0;
scannerOut[1].length = 0;
scanner.host_state(0);
assert.equal(scanner.getTransportState().inStopTail, true, "Stop must enter smooth stop-tail drain");
assert.equal(scanner.getTransportState().localTransportRunning, 1, "Local transport must finish draining 80ms tail");
assert.equal(scannerOut[1].length, 0, "Stop must NOT jerk transport to 0 mid-tail");
scanner.onStopTailRelease();
assert.equal(scanner.getTransportState().inStopTail, false);
assert.equal(scanner.getTransportState().localTransportRunning, 0);
assert.deepEqual(scannerOut[0][scannerOut[0].length - 1], [0], "Stop tail release must cleanly stop local transport");

// Test E: Starting at Bar 5.1.1 (16.0 beats = 7680 ticks >= 76.8) starts immediately at 7603.2
lom.get(1).current_song_time = 16.0;
scannerOut[0].length = 0;
scannerOut[1].length = 0;
scanner.host_state(1);
assert.equal(scanner.getTransportState().inPreroll, false);
assert.equal(scanner.getTransportState().localTransportRunning, 1);
assert.ok(Math.abs(scannerOut[1][scannerOut[1].length - 1][0] - (7680.0 - 76.8)) < 1e-6);
assert.deepEqual(scannerOut[0][scannerOut[0].length - 1], [1]);

// Test F: M4L clock-lock detection (after grace window)
scanner.clearGraceForTest();
scanner.host_ticks(20.0); // 9600 ticks, target = 9523.2
for (let i = 0; i < 5; i++) {
    scanner.local_ticks(9600.0);
}
assert.equal(scanner.getTransportState().clockLockedWarning, true, "Must detect if M4L locks named transport");
assert.ok(
    scannerOut[2][scannerOut[2].length - 1][1].includes("M4L Lock"),
    "UI label must surface M4L Lock diagnostic if host blocks named transport"
);

// Test G1: Spacebar when plugin UI is CLOSED (Ableton handles Spacebar natively!)
// Live toggles is_playing -> onLivePlayingChanged fires -> 55ms check MUST NOT double-toggle!
liveApiCalls.length = 0;
lom.get(1).is_playing = 0;
scanner.onLivePlayingChanged();
scanner.toggle_live_play();
scanner.onSpaceCheck();
assert.equal(liveApiCalls.length, 0, "When Live already reacted to Spacebar natively, wrapper MUST NOT double-toggle!");

// Test G2: Spacebar when floating vst~ UI window SWALLOWS Spacebar (Live does NOT react for >150ms)
const realGetTime = Date.prototype.getTime;
let fakeNow = Date.now() + 500;
Date.prototype.getTime = function () { return fakeNow; };
liveApiCalls.length = 0;
lom.get(1).is_playing = 0;
scanner.toggle_live_play();
fakeNow += 60;
scanner.onSpaceCheck();
assert.deepEqual(liveApiCalls[0], [1, "start_playing"], "When floating vst~ UI swallows Spacebar, 55ms check must start Live");
// Immediate second call from another instance within 250ms MUST be debounced via shared Dict!
fakeNow += 10;
scanner.toggle_live_play();
scanner.onSpaceCheck();
assert.equal(liveApiCalls.length, 1, "Multi-instance Spacebar debounce must prevent double-toggle");
Date.prototype.getTime = realGetTime;

scanner.hosted_latency(256);
assert.deepEqual(scannerOut[3][scannerOut[3].length - 1], ["latency", 256]);
scanner.notifydeleted();

// -----------------------------------------------------------------------------
// Part 2: Verify refactored 24-fader dynamic src/pdc_mapper.js
// -----------------------------------------------------------------------------

const mapperOut = { 0: [], 1: [], 2: [], 3: [], 4: [] };
globalThis.outlet = (idx, ...args) => {
    mapperOut[idx].push(args);
};

// Track live box state in mocked Max patcher
const boxState = {};
function ensureBox(name) {
    if (!boxState[name]) {
        boxState[name] = {
            hidden: 1,
            shortname: "",
            value: 0.0,
            presentation_rect: [0, 0, 156, 169],
            items: [],
        };
    }
    return boxState[name];
}

let notifyClientsCount = 0;
globalThis.notifyclients = () => { notifyClientsCount++; };
let mapperMockVstCurrentPlug = "";

let dropdownClearCount = 0;
globalThis.patcher = {
    getnamed(name) {
        const st = ensureBox(name);
        return {
            message(cmd, ...args) {
                if (cmd === "hidden") st.hidden = args[0];
                else if (cmd === "_parameter_shortname") st.shortname = args[0];
                else if (cmd === "set") st.value = args[0];
                else if (cmd === "presentation_rect") st.presentation_rect = args;
                else if (cmd === "clear") {
                    st.items = [];
                    if (name === "plugin_dropdown") dropdownClearCount++;
                } else if (cmd === "append") st.items.push(args.join(" "));
            },
            getattr(attr) {
                if (name === "vst_host" && attr === "currentplug") return mapperMockVstCurrentPlug;
                return "";
            },
        };
    },
};

// Mock Max OS & Folder API for plugin dropdown scan test
globalThis.max = { os: "macintosh" };
const mockFs = {
    "/Library/Audio/Plug-Ins/VST3": [
        { filename: "Cableguys", filetype: "fold" },
        { filename: "PDC_Wrapper.vst3", filetype: "fold" }, // Must be excluded!
        { filename: "FabFilter Pro-Q 3.vst3", filetype: "fold" },
    ],
    "/Library/Audio/Plug-Ins/VST3/Cableguys": [
        { filename: "ShaperBox 3.vst3", filetype: "fold" },
    ],
    "/Library/Audio/Plug-Ins/Components": [
        { filename: "ValhallaVintageVerb.component", filetype: "fold" },
    ],
};
let folderOpenCount = 0;
globalThis.Folder = class MockFolder {
    constructor(dirPath) {
        folderOpenCount++;
        const clean = String(dirPath).replace(/\/+$/, "");
        this.pathname = clean + "/";
        this._entries = mockFs[clean] ? mockFs[clean].slice() : [];
        this._idx = 0;
    }
    get end() { return this._idx >= this._entries.length; }
    get filename() { return this._entries[this._idx]?.filename || ""; }
    get filetype() { return this._entries[this._idx]?.filetype || ""; }
    next() { this._idx++; }
    close() {}
};

// Mock shared Max Dict for Favorites/Recents/Format persistence & shared plugin catalog cache
const mockDictStore = {};
globalThis.Dict = class MockDict {
    constructor(name) {
        if (!mockDictStore[name]) mockDictStore[name] = {};
        this._store = mockDictStore[name];
    }
    contains(k) { return k in this._store; }
    get(k) { return this._store[k]; }
    set(k, v) { this._store[k] = v; }
    remove(k) { delete this._store[k]; }
    import_json() {}
    export_json() {}
};

const mapper = require("./src/pdc_mapper.js");
mapper.init();
assert.ok(folderOpenCount > 0, "First instance must scan disk once and populate shared RAM catalog");

// Subsequent instance loading via loadOrScanPlugins() MUST hit shared RAM Dict with ZERO disk scans!
const scansAfterFirst = folderOpenCount;
mapper.loadOrScanPlugins();
assert.equal(folderOpenCount, scansAfterFirst, "Instances #2+ must use shared RAM catalog with 0 disk Folder scans");

// Manual Rescan (`↻` button) MUST force a fresh disk scan
mapper.scan_plugins();
assert.ok(folderOpenCount > scansAfterFirst, "Manual scan_plugins() must rescan disk when requested");

// Verify dropdown auto-populated on init (sorted, recursive subfolder found, self-wrapper excluded)
const scanned = mapper.getScannedPlugins();
assert.equal(scanned.length, 3, "Should discover 3 plugins across VST3, subfolder, and AU Components");
assert.deepEqual(
    scanned.map((p) => p.label),
    ["FabFilter Pro-Q 3 [VST3]", "ShaperBox 3 [VST3]", "ValhallaVintageVerb [AU]"],
    "Plugins must be sorted alphabetically with format tags and exclude PDC_Wrapper"
);
assert.equal(boxState["plugin_dropdown"].items.length, 4, "Dropdown must have placeholder + 3 plugins");
assert.equal(boxState["plugin_dropdown"].items[0], "Select Plugin (3)...");

// Test Live Multi-Token Search ("fab q") -> hides placeholder & filters dropdown to 1 match
mapper.search_text("fab q");
assert.equal(boxState["search_placeholder"].hidden, 1, "Placeholder must hide while searching");
assert.equal(boxState["plugin_dropdown"].items[0], "Matches (1/3)...");
assert.equal(boxState["plugin_dropdown"].items[1], "FabFilter Pro-Q 3 [VST3]");

// Test Enter-to-load top search match
mapperOut[3].length = 0;
mapper.search_key(13);
mapper.search_text("shaper");
assert.deepEqual(
    mapperOut[3][0],
    ["plug", "/Library/Audio/Plug-Ins/VST3/Cableguys/ShaperBox 3.vst3"],
    "Pressing Enter in search box must load top matching plugin immediately"
);
assert.equal(mapper.getRecentPaths()[0], "/Library/Audio/Plug-Ins/VST3/Cableguys/ShaperBox 3.vst3");

// Test Clear Search -> restores placeholder & full dropdown (with Recent pinned at top!)
mapper.clear_search();
assert.equal(boxState["search_placeholder"].hidden, 0, "Placeholder must return when search cleared");
assert.ok(boxState["plugin_dropdown"].items[1].startsWith("\u21BA ShaperBox 3"), "Recent plugin must appear pinned at top");
assert.equal(boxState["plugin_dropdown"].items[2], "\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500", "Divider must separate pinned items");

// Test ★ Favorite Toggle -> pins ★ ShaperBox 3 at top (and deduplicates from Recents!)
mapper.toggle_favorite(1);
assert.deepEqual(mapper.getFavoritePaths(), ["/Library/Audio/Plug-Ins/VST3/Cableguys/ShaperBox 3.vst3"]);
assert.ok(boxState["plugin_dropdown"].items[1].startsWith("\u2605 ShaperBox 3"), "Favorite must be pinned with ★");
assert.equal(boxState["fav_btn"].value, 1, "Favorite button must highlight when loaded plugin is favorited");

// Test Format Filter Cycling: ALL -> VST3 (2 plugins) -> AU (1 plugin) -> VST (0) -> ALL
mapper.cycle_format();
assert.equal(mapper.getFormatFilter(), "VST3");
assert.equal(boxState["plugin_dropdown"].items[0], "VST3 (2)...");
mapper.cycle_format();
assert.equal(mapper.getFormatFilter(), "AU");
assert.equal(boxState["plugin_dropdown"].items[0], "AU (1)...");
assert.equal(boxState["plugin_dropdown"].items[1], "ValhallaVintageVerb [AU]");
mapper.cycle_format(); // VST
mapper.cycle_format(); // back to ALL
assert.equal(mapper.getFormatFilter(), "ALL");

// Selecting item 1 ("★ ShaperBox 3 [VST3]") from dropdown must load via `plug <fullPath>`
mapperOut[3].length = 0;
mapper.select_plugin(1);
assert.deepEqual(
    mapperOut[3][0],
    ["plug", "/Library/Audio/Plug-Ins/VST3/Cableguys/ShaperBox 3.vst3"],
    "Dropdown selection must emit exact plug <path> to vst~"
);

// Drag-and-drop via dropfile (including macOS trailing slash on .component bundle)
mapperOut[3].length = 0;
mapper.drop_plugin("/Library/Audio/Plug-Ins/Components/ValhallaVintageVerb.component/");
assert.deepEqual(
    mapperOut[3][0],
    ["plug", "/Library/Audio/Plug-Ins/Components/ValhallaVintageVerb.component"],
    "drop_plugin must strip trailing slash and emit plug <path> to vst~"
);
assert.equal(mapper.getRecentPaths()[0], "/Library/Audio/Plug-Ins/Components/ValhallaVintageVerb.component");

// Reject unsupported file types cleanly
mapperOut[3].length = 0;
mapper.drop_plugin("/Users/me/Desktop/notes.txt");
assert.equal(mapperOut[3].length, 0, "Unsupported dropped file must NOT be sent to vst~");

// Initially: 0 mapped -> width 156, divider hidden, all 24 sliders & `×` buttons hidden
assert.equal(mapper.getLastDeviceWidth(), 156, "Initial width must be 156px");
assert.deepEqual(boxState["bg_panel"].presentation_rect, [0, 0, 156, 169], "Initial bg_panel must be 156x169");
assert.equal(boxState["vertical_divider"].hidden, 1, "Vertical divider must be hidden at 0 mapped");
for (let i = 1; i <= 24; i++) {
    assert.equal(boxState[`map_slider_${i}`].hidden, 1, `map_slider_${i} must start hidden`);
    assert.equal(boxState[`map_del_${i}`].hidden, 1, `map_del_${i} must start hidden`);
}

// Load plugin & populate 20 parameter names
mapperOut[2].length = 0;
mapper.plug_loaded("ShaperBox", "3.vst3");
assert.deepEqual(mapperOut[2][0], ["set", "ShaperBox 3"]);
for (let p = 1; p <= 20; p++) {
    mapper.param_name(`ParamName_${p}`);
}

// Enable Map Mode and touch 1st parameter (param #3, val 0.25)
mapper.set_map_mode(1);
mapper.vst_param(3, 0.25);

// One-by-one reveal: ONLY map_slider_1 & map_del_1 visible; map_slider_2..24 MUST stay hidden!
assert.equal(boxState["map_slider_1"].hidden, 0, "Slot 1 slider must be revealed");
assert.equal(boxState["map_del_1"].hidden, 0, "Slot 1 × button must be visible while Map Mode is ON");
assert.equal(boxState["map_slider_2"].hidden, 1, "Unmapped Slot 2 slider must remain hidden!");
assert.equal(boxState["map_del_2"].hidden, 1, "Unmapped Slot 2 × button must remain hidden!");
assert.equal(boxState["map_slider_1"].shortname, "ParamName_3", "Slot 1 shortname must update");
assert.equal(boxState["map_slider_1"].value, 0.25, "Slot 1 value must sync to 0.25");
assert.equal(boxState["vertical_divider"].hidden, 0, "Vertical divider must show at >= 1 mapped");
assert.equal(mapper.getLastDeviceWidth(), 298, "1 mapped -> width 298px");
assert.deepEqual(boxState["bg_panel"].presentation_rect, [0, 0, 298, 169]);
assert.deepEqual(mapperOut[4][mapperOut[4].length - 1], ["setwidth", 298]);

// Map 2nd & 3rd parameters (param #7 = 0.60, param #11 = 0.85)
mapper.vst_param(7, 0.60);
mapper.vst_param(11, 0.85);
assert.equal(boxState["map_slider_3"].hidden, 0);
assert.equal(boxState["map_slider_4"].hidden, 1);

// Turn Map Mode OFF -> active sliders STAY visible, ALL `×` buttons MUST hide!
mapper.set_map_mode(0);
assert.equal(boxState["map_slider_1"].hidden, 0);
assert.equal(boxState["map_slider_2"].hidden, 0);
assert.equal(boxState["map_slider_3"].hidden, 0);
assert.equal(boxState["map_del_1"].hidden, 1, "× buttons must hide when Map Mode is OFF");
assert.equal(boxState["map_del_2"].hidden, 1);
assert.equal(boxState["map_del_3"].hidden, 1);

// Test bidirectional slider -> vst~
mapperOut[0].length = 0;
mapper.slider(1, 0.77); // slot 1 is bound to param #7
assert.deepEqual(mapperOut[0][0], [7, 0.77], "Moving slot 1 slider must send '7 0.77' to vst~");

// Turn Map Mode ON and delete middle slot (slot 1 -> param #7) -> must compact slot 2 into slot 1!
mapper.set_map_mode(1);
assert.equal(boxState["map_del_2"].hidden, 0, "× buttons must reappear when Map Mode is ON");
mapper.delete_slot(1);

assert.equal(mapper.getSlotToParam()[0], 3, "Slot 0 stays param #3");
assert.equal(mapper.getSlotToParam()[1], 11, "Slot 2 (param #11) must compact up into Slot 1");
assert.equal(mapper.getSlotToParam()[2], -1, "Slot 2 must now be empty (-1)");
assert.equal(boxState["map_slider_2"].shortname, "ParamName_11", "Compacted Slot 1 must inherit name ParamName_11");
assert.equal(boxState["map_slider_2"].value, 0.85, "Compacted Slot 1 must inherit value 0.85");
assert.equal(boxState["map_slider_3"].shortname, "Map 3", "Vacated Slot 2 label must reset to 'Map 3'");
assert.equal(boxState["map_slider_3"].hidden, 1, "Vacated Slot 2 slider must be hidden");
assert.equal(boxState["map_del_3"].hidden, 1, "Vacated Slot 2 × button must be hidden");

// Test column width expansion thresholds (5 rows/col): 5->298, 6->430, 11->562, 16->694
for (let p = 1; p <= 20; p++) {
    mapper.vst_param(p, 0.5);
    const count = mapper.getSlotToParam().filter((x) => x >= 1).length;
    if (count === 5) assert.equal(mapper.getLastDeviceWidth(), 298, "5 mapped -> 298px (1 col)");
    if (count === 6) assert.equal(mapper.getLastDeviceWidth(), 430, "6 mapped -> 430px (2 cols)");
    if (count === 11) assert.equal(mapper.getLastDeviceWidth(), 562, "11 mapped -> 562px (3 cols)");
    if (count === 16) assert.equal(mapper.getLastDeviceWidth(), 694, "16 mapped -> 694px (4 cols)");
}
assert.deepEqual(boxState["bg_panel"].presentation_rect, [0, 0, 694, 169], "20 mapped -> bg_panel 694x169");

// Test Clear All -> resets all 24 slots, hides everything, shrinks back to 156px
mapper.clear_maps();
assert.equal(mapper.getLastDeviceWidth(), 156, "Clear must shrink device back to 156px");
assert.deepEqual(boxState["bg_panel"].presentation_rect, [0, 0, 156, 169]);
assert.equal(boxState["vertical_divider"].hidden, 1, "Clear must hide vertical divider");
for (let i = 1; i <= 24; i++) {
    assert.equal(boxState[`map_slider_${i}`].hidden, 1, `Clear must hide map_slider_${i}`);
    assert.equal(boxState[`map_del_${i}`].hidden, 1, `Clear must hide map_del_${i}`);
    assert.equal(boxState[`map_slider_${i}`].shortname, `Map ${i}`, `Clear must reset Map ${i} label`);
}

// Test Duplicate (Cmd+D) / Pattr JSON state round-trip
assert.ok(notifyClientsCount > 0, "State mutations must notify pattr via notifyclients()");
mapper.set_map_mode(1);
mapper.select_plugin(1); // loads ShaperBox 3 [VST3]
mapper.param_name("Mix");
mapper.param_name("Drive");
mapper.vst_param(1, 0.42);
mapper.vst_param(2, 0.88);
const savedBlob = mapper.getvalueof();
assert.equal(typeof savedBlob, "string", "getvalueof must return JSON string for pattr Blob");

// Simulate fresh duplicated instance receiving pattr setvalueof()
mapper.clear_maps();
assert.equal(mapper.getLastDeviceWidth(), 156);
mapper.set_map_mode(0);
mapper.setvalueof(savedBlob);

assert.equal(mapper.getCurrentPluginName(), "ShaperBox 3", "Duplicate must restore plugin display name");
assert.equal(mapper.getCurrentPluginPath(), "/Library/Audio/Plug-Ins/VST3/Cableguys/ShaperBox 3.vst3");
assert.equal(mapper.getSlotToParam()[0], 1);
assert.equal(mapper.getSlotToParam()[1], 2);
assert.equal(boxState["map_slider_1"].shortname, "Mix");
assert.equal(boxState["map_slider_2"].shortname, "Drive");
assert.equal(boxState["map_slider_1"].value, 0.42);
assert.equal(boxState["map_slider_2"].value, 0.88);
assert.equal(boxState["map_slider_1"].hidden, 0, "Restored mapped sliders must be visible immediately");
assert.equal(boxState["map_slider_2"].hidden, 0);
assert.equal(mapper.getLastDeviceWidth(), 298, "Duplicate must expand width automatically to fit restored mappings");

// Case 1: vst~ Blob ALREADY restored hosted plugin -> verifyRestoredPlugin MUST NOT overwrite preset with `plug`!
mapperMockVstCurrentPlug = "ShaperBox 3";
mapperOut[3].length = 0;
mapper.verifyRestoredPlugin();
assert.ok(!mapperOut[3].some((m) => m[0] === "plug"), "Must NOT re-send plug when vst~ Blob already restored plugin");
assert.ok(mapperOut[3].some((m) => m[0] === "params"), "Must query params after Blob restore");

// Case 2: vst~ Blob was empty -> fallback loads saved pluginPath and re-applies slider values!
mapperMockVstCurrentPlug = "";
mapperOut[3].length = 0;
mapperOut[0].length = 0;
mapper.verifyRestoredPlugin();
assert.deepEqual(mapperOut[3][0], ["plug", "/Library/Audio/Plug-Ins/VST3/Cableguys/ShaperBox 3.vst3"]);
assert.deepEqual(mapperOut[0][0], [1, 0.42]);
assert.deepEqual(mapperOut[0][1], [2, 0.88]);

// Case 3: Performance regression guard — plug_loaded right after select_plugin must NOT rebuild umenu twice,
// and rapid continuous slider automation must debounce notifyclients() instead of serializing JSON on every tick!
mapper.select_plugin(1);
const clearsAfterSelect = dropdownClearCount;
mapper.plug_loaded("ShaperBox", "3.vst3");
assert.equal(dropdownClearCount, clearsAfterSelect, "plug_loaded for same plugin must NOT rebuild full umenu a second time");

const notifyBeforeAutomation = notifyClientsCount;
for (let step = 0; step < 5; step++) {
    mapper.slider(0, 0.1 * (step + 1));
}
assert.equal(
    notifyClientsCount,
    notifyBeforeAutomation,
    "Rapid slider automation must debounce notifyclients() instead of running JSON.stringify synchronously on every tick"
);

console.log("PASS: All standalone v1.3.3 multi-instance performance, scoped observer, RAM cache, Duplicate persistence, isolated transport, and Spacebar tests passed!");
