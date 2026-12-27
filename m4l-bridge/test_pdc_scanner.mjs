/**
 * test_pdc_scanner.mjs
 *
 * Automated Node.js unit test suite for m4l-bridge/pdc_scanner.js.
 * Mocks Max's LiveAPI, Task, outlet(), and post() globals to verify:
 *   1. Linear track latency accumulation including bypassed devices (is_active = 0)
 *   2. Chained PDC_Wrapper instances on the same track (forwarding hosted latency)
 *   3. Audio Effect Rack parallel chains (Ableton max-chain PDC rule) + nested Racks
 *   4. Group Tracks & Nested Group Tracks (bottom-up max child track latency)
 *   5. Return Tracks receiving sends from high-latency tracks
 *   6. Renamed PDC_Wrapper PluginDevice discovery via Bridge_ID parameter
 *   7. Master Track wrapper receiving max(tracks, return_tracks)
 */

import assert from "node:assert/strict";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);

// -----------------------------------------------------------------------------
// Mock Max/MSP + Live Object Model Runtime
// -----------------------------------------------------------------------------

const lomObjects = new Map();
const emittedPackets = [];
let lastStatus = null;
let lastCountMsg = null;

function registerObj(id, props) {
    lomObjects.set(id, { id, ...props });
    return id;
}

function idList(...ids) {
    const out = [];
    for (const id of ids) {
        out.push("id", id);
    }
    return out;
}

globalThis.inlets = 1;
globalThis.outlets = 3;
globalThis.autowatch = 1;

globalThis.post = (...args) => {
    // Uncomment for debugging: console.log("[MAX]", ...args);
};

globalThis.outlet = (outletIdx, ...args) => {
    if (outletIdx === 0) {
        emittedPackets.push(args);
    } else if (outletIdx === 1) {
        lastStatus = args[0];
    } else if (outletIdx === 2) {
        lastCountMsg = args;
    }
};

globalThis.Task = class MockTask {
    constructor(fn, ctx) {
        this.fn = fn;
        this.ctx = ctx;
        this.interval = 0;
    }
    schedule() {}
    repeat() {}
    cancel() {}
};

globalThis.LiveAPI = class MockLiveAPI {
    constructor(cb, path) {
        this.cb = cb;
        this.path = path;
        this._property = "";
        if (path === "live_set") {
            this.id = 1;
        } else if (typeof path === "string" && path.startsWith("id ")) {
            this.id = parseInt(path.slice(3), 10);
        } else {
            this.id = 0;
        }
    }
    get property() {
        return this._property;
    }
    set property(val) {
        this._property = val;
    }
    get(prop) {
        const obj = lomObjects.get(this.id);
        if (!obj || !(prop in obj)) {
            return [];
        }
        const v = obj[prop];
        return Array.isArray(v) ? v : [v];
    }
};

// Load pdc_scanner.js under the mocked Max globals
const scanner = require("./pdc_scanner.js");

// -----------------------------------------------------------------------------
// Construct Realistic Multi-Track Ableton Live Set Topology
// -----------------------------------------------------------------------------

function buildTestLiveSet() {
    lomObjects.clear();
    emittedPackets.length = 0;
    lastStatus = null;
    lastCountMsg = null;

    // --- Track 100 (Child of Group 200): Bypassed device + Chained PDC_Wrappers ---
    // Device 101: Linear Phase EQ (12.5 ms, active)
    registerObj(101, { name: "Pro-Q 3", class_name: "PluginDevice", latency_in_ms: 12.5, is_active: 1, can_have_chains: 0, parameters: [] });
    // Device 102: Bypassed Oversampling Saturator (20.0 ms, is_active = 0 -> MUST STILL COUNT!)
    registerObj(102, { name: "Saturn 2", class_name: "PluginDevice", latency_in_ms: 20.0, is_active: 0, can_have_chains: 0, parameters: [] });
    // Device 103: PDC_Wrapper #1 (Bridge_ID = 1001, hosted plugin reports 8.0 ms latency)
    // Expected upstream latency for #1001: 12.5 + 20.0 = 32.5 ms
    registerObj(1030, { name: "Bridge_ID", value: 1001 });
    registerObj(103, { name: "PDC_Wrapper", class_name: "PluginDevice", latency_in_ms: 8.0, is_active: 1, can_have_chains: 0, parameters: idList(1030) });
    // Device 104: Renamed PDC_Wrapper #2 (Bridge_ID = 1002, hosted plugin reports 4.5 ms latency)
    // Expected upstream latency for #1002: 32.5 + 8.0 = 40.5 ms
    // Total exit latency of Track 100: 40.5 + 4.5 = 45.0 ms
    registerObj(1040, { name: "Bridge_ID", value: 1002 });
    registerObj(104, { name: "ShaperBox Wrapped", class_name: "PluginDevice", latency_in_ms: 4.5, is_active: 1, can_have_chains: 0, parameters: idList(1040) });

    // Send 0 on Track 100 sends to Return Track A (500)
    registerObj(1090, { value: 0.75 });
    registerObj(109, { sends: idList(1090) });
    registerObj(100, {
        name: "Kick",
        is_foldable: 0,
        group_track: idList(200),
        devices: idList(101, 102, 103, 104),
        mixer_device: idList(109),
    });

    // --- Track 110 (Child of Group 200): Audio Effect Rack with Parallel Chains ---
    // Pre-rack device 111: 5.0 ms
    registerObj(111, { name: "PreEQ", class_name: "PluginDevice", latency_in_ms: 5.0, is_active: 1, can_have_chains: 0, parameters: [] });
    // Rack 112 (2 parallel chains):
    //   Chain 120: Device 121 (10 ms) -> PDC_Wrapper #1003 (0 ms) -> Device 123 (5 ms) => Chain 120 exit = 5 + 10 + 0 + 5 = 20 ms
    //     Expected for #1003: 5 + 10 = 15.0 ms
    //   Chain 130: Nested Rack 131 with Chain 132 having Device 133 (55 ms) => Chain 130 exit = 5 + 55 = 60 ms
    //   Rack 112 exit = max(20, 60) = 60.0 ms (Ableton reports Rack latency_in_ms = 55.0 ms)
    // Post-rack device 113: PDC_Wrapper #1004 (2.0 ms) -> Expected upstream = 60.0 ms!
    // Total exit latency of Track 110: 60.0 + 2.0 = 62.0 ms
    registerObj(121, { name: "Comp", class_name: "PluginDevice", latency_in_ms: 10.0, is_active: 1, can_have_chains: 0, parameters: [] });
    registerObj(1220, { name: "Bridge_ID", value: 1003 });
    registerObj(122, { name: "PDC_Wrapper", class_name: "PluginDevice", latency_in_ms: 0.0, is_active: 1, can_have_chains: 0, parameters: idList(1220) });
    registerObj(123, { name: "Limiter", class_name: "PluginDevice", latency_in_ms: 5.0, is_active: 1, can_have_chains: 0, parameters: [] });
    registerObj(120, { devices: idList(121, 122, 123) });

    registerObj(133, { name: "MasteringEQ", class_name: "PluginDevice", latency_in_ms: 55.0, is_active: 1, can_have_chains: 0, parameters: [] });
    registerObj(132, { devices: idList(133) });
    registerObj(131, { name: "Nested Rack", class_name: "AudioEffectGroupDevice", latency_in_ms: 55.0, is_active: 1, can_have_chains: 1, chains: idList(132), return_chains: [] });
    registerObj(130, { devices: idList(131) });

    registerObj(112, { name: "Audio Effect Rack", class_name: "AudioEffectGroupDevice", latency_in_ms: 55.0, is_active: 1, can_have_chains: 1, chains: idList(120, 130), return_chains: [] });

    registerObj(1130, { name: "Bridge_ID", value: 1004 });
    registerObj(113, { name: "PDC_Wrapper", class_name: "PluginDevice", latency_in_ms: 2.0, is_active: 1, can_have_chains: 0, parameters: idList(1130) });

    registerObj(1190, { value: 0.0 });
    registerObj(119, { sends: idList(1190) });
    registerObj(110, {
        name: "Snare",
        is_foldable: 0,
        group_track: idList(200),
        devices: idList(111, 112, 113),
        mixer_device: idList(119),
    });

    // --- Track 200 (Group Track "Drums", nested inside Group 300 "Music Bus") ---
    // Note: Group 200 appears BEFORE its children in live_set.tracks just like real Ableton Live!
    // Incoming latency = max(Track 100 = 45.0, Track 110 = 62.0) = 62.0 ms
    // Device 201: Bus Glue (6.0 ms) -> PDC_Wrapper #1005 (0 ms) -> Expected upstream = 62.0 + 6.0 = 68.0 ms
    // Total exit latency of Group 200 = 68.0 ms
    registerObj(201, { name: "Glue", class_name: "PluginDevice", latency_in_ms: 6.0, is_active: 1, can_have_chains: 0, parameters: [] });
    registerObj(2020, { name: "Bridge_ID", value: 1005 });
    registerObj(202, { name: "PDC_Wrapper", class_name: "PluginDevice", latency_in_ms: 0.0, is_active: 1, can_have_chains: 0, parameters: idList(2020) });
    registerObj(200, {
        name: "Drums Group",
        is_foldable: 1,
        group_track: idList(300),
        devices: idList(201, 202),
        mixer_device: [],
    });

    // --- Track 300 (Outer Group Track "Music Bus") ---
    // Incoming latency = max(Group 200 = 68.0) = 68.0 ms
    // Device 301: PDC_Wrapper #1006 (3.0 ms) -> Expected upstream = 68.0 ms
    // Total exit latency of Group 300 = 71.0 ms
    registerObj(3010, { name: "Bridge_ID", value: 1006 });
    registerObj(301, { name: "PDC_Wrapper", class_name: "PluginDevice", latency_in_ms: 3.0, is_active: 1, can_have_chains: 0, parameters: idList(3010) });
    registerObj(300, {
        name: "Music Bus",
        is_foldable: 1,
        group_track: ["id", 0],
        devices: idList(301),
        mixer_device: [],
    });

    // --- Return Track 500 (Receives send from Track 100 whose exit = 45.0 ms) ---
    // Device 501: Reverb (10.0 ms) -> PDC_Wrapper #1007 (0 ms) -> Expected upstream = 45.0 + 10.0 = 55.0 ms
    registerObj(501, { name: "Reverb", class_name: "PluginDevice", latency_in_ms: 10.0, is_active: 1, can_have_chains: 0, parameters: [] });
    registerObj(5020, { name: "Bridge_ID", value: 1007 });
    registerObj(502, { name: "PDC_Wrapper", class_name: "PluginDevice", latency_in_ms: 0.0, is_active: 1, can_have_chains: 0, parameters: idList(5020) });
    registerObj(500, {
        name: "A-Reverb",
        devices: idList(501, 502),
    });

    // --- Master Track 900 ---
    // Incoming latency = max(top-level Group 300 = 71.0, Return 500 = 55.0) = 71.0 ms
    // Device 901: PDC_Wrapper #1008 -> Expected upstream = 71.0 ms
    registerObj(9010, { name: "Bridge_ID", value: 1008 });
    registerObj(901, { name: "PDC_Wrapper", class_name: "PluginDevice", latency_in_ms: 0.0, is_active: 1, can_have_chains: 0, parameters: idList(9010) });
    registerObj(900, {
        name: "Master",
        devices: idList(901),
    });

    // Root live_set (Note: Group 300 & Group 200 appear BEFORE their child tracks 100 & 110!)
    registerObj(1, {
        tracks: idList(300, 200, 100, 110),
        return_tracks: idList(500),
        master_track: idList(900),
    });
}

// -----------------------------------------------------------------------------
// Run Assertions
// -----------------------------------------------------------------------------

buildTestLiveSet();
scanner.init();

const byId = new Map();
for (const pkt of emittedPackets) {
    assert.equal(pkt[0], "/pdc", "OSC address must be /pdc");
    byId.set(pkt[1], pkt[2]);
}

assert.equal(byId.size, 8, "Should discover all 8 PDC_Wrapper instances");
assert.equal(byId.get(1001), 32.5, "Wrapper 1001 must include bypassed device (12.5 + 20.0 = 32.5 ms)");
assert.equal(byId.get(1002), 40.5, "Renamed chained Wrapper 1002 must include Wrapper 1001 latency (32.5 + 8.0 = 40.5 ms)");
assert.equal(byId.get(1003), 15.0, "Wrapper 1003 inside Rack Chain 1 must see pre-rack + chain prefix (5 + 10 = 15.0 ms)");
assert.equal(byId.get(1004), 60.0, "Wrapper 1004 after Rack must see max parallel chain including nested rack (5 + 55 = 60.0 ms)");
assert.equal(byId.get(1005), 68.0, "Wrapper 1005 on Group track must see max child track (62.0) + pre-wrapper bus device (6.0) = 68.0 ms");
assert.equal(byId.get(1006), 68.0, "Wrapper 1006 on Nested Outer Group track must see inner group exit (68.0 ms)");
assert.equal(byId.get(1007), 55.0, "Wrapper 1007 on Return track must see sending track exit (45.0) + reverb (10.0) = 55.0 ms");
assert.equal(byId.get(1008), 71.0, "Wrapper 1008 on Master track must see max top-level track exit (71.0 ms)");

assert.equal(lastStatus, 1, "Status outlet must report Active (1) after scan");
assert.deepEqual(lastCountMsg, ["set", "8 wrappers"], "Count outlet must display '8 wrappers'");

scanner.notifydeleted();
console.log("PASS: All 8 LOM PDC traversal, rack, bypassed, group, return, and master tests passed!");
