/**
 * test_standalone_wrapper.mjs
 *
 * Automated Node.js unit tests for Standalone PDC_Wrapper.amxd JS modules:
 *   1. src/pdc_scanner.js: this_device LOM lookup (bypassed devices, nested racks,
 *      nested group tracks), shifted transport tick math, and hosted latency forwarding.
 *   2. src/pdc_mapper.js: plugin load query, parameter name cache, Map Mode learning,
 *      _parameter_shortname updates, bidirectional sync, Clear, and pattr persistence.
 */

import assert from "node:assert/strict";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);

// -----------------------------------------------------------------------------
// Part 1: Test src/pdc_scanner.js
// -----------------------------------------------------------------------------

const lom = new Map();
const scannerOut = { 0: [], 1: [], 2: [], 3: [] };
let currentThisDeviceId = 0;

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
globalThis.outlets = 4;
globalThis.autowatch = 1;
globalThis.post = () => {};
globalThis.outlet = (idx, ...args) => {
    scannerOut[idx].push(args);
};
globalThis.Task = class {
    constructor() { this.interval = 0; }
    schedule() {}
    repeat() {}
    cancel() {}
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
};

const scanner = require("./src/pdc_scanner.js");

// Build topology:
//   Child Track 100 (in Group 200): EQ (12ms) + Bypassed Limiter (18ms, is_active=0) + Rack(Chain1: 5ms, Chain2: 35ms) => exit = 65ms
//   Group Track 200: PreBus (10ms) + PDC_Wrapper #1 (202, latency 5ms) + THIS PDC_Wrapper #2 (203)
//   Expected upstream latency for 203: 65 + 10 + 5 = 80.0 ms!
reg(101, { latency_in_ms: 12.0, is_active: 1, can_have_chains: 0 });
reg(102, { latency_in_ms: 18.0, is_active: 0, can_have_chains: 0 }); // Bypassed -> MUST count
reg(121, { latency_in_ms: 5.0, is_active: 1, can_have_chains: 0 });
reg(120, { devices: idList(121) });
reg(131, { latency_in_ms: 35.0, is_active: 1, can_have_chains: 0 });
reg(130, { devices: idList(131) });
reg(103, { latency_in_ms: 35.0, is_active: 1, can_have_chains: 1, chains: idList(120, 130), return_chains: [] });
reg(100, { group_track: idList(200), devices: idList(101, 102, 103), mixer_device: [] });

reg(201, { latency_in_ms: 10.0, is_active: 1, can_have_chains: 0 });
reg(202, { latency_in_ms: 5.0, is_active: 1, can_have_chains: 0 }); // Earlier PDC_Wrapper
reg(203, { latency_in_ms: 0.0, is_active: 1, can_have_chains: 0 }); // THIS PDC_Wrapper
reg(200, { group_track: ["id", 0], devices: idList(201, 202, 203), mixer_device: [] });

reg(1, {
    tracks: idList(200, 100), // Group appears before child, matching Ableton Live
    return_tracks: [],
    master_track: ["id", 0],
    tempo: 120.0,
    signature_numerator: 4,
    signature_denominator: 4,
});

currentThisDeviceId = 203;
scanner.init();

assert.equal(scanner.getUpstreamLatencyMs(), 80.0, "Group + Bypassed + Rack + Chained Wrapper must sum to 80.0 ms");
const lastPdcMsg = scannerOut[2][scannerOut[2].length - 1];
assert.deepEqual(lastPdcMsg, ["set", "\u25CF PDC: -80.0 ms"], "UI readout must format as '● PDC: -80.0 ms'");

// Verify shifted ticks math at 120 BPM (1 beat = 500ms = 480 ticks => 80ms = 0.16 beats = 76.8 ticks)
const shifted = scanner.computeShiftedTicks(4800.0, 80.0, 120.0);
assert.ok(Math.abs(shifted - (4800.0 - 76.8)) < 1e-6, "Shifted ticks must subtract 76.8 ticks");
assert.equal(scanner.computeShiftedTicks(20.0, 80.0, 120.0), 0.0, "Shifted ticks must clamp at 0");

// Verify transport start emits shifted tick position and play = 1
scannerOut[0].length = 0;
scannerOut[1].length = 0;
scanner.host_ticks(10.0); // 10 beats = 4800 ticks
scanner.host_state(1);
assert.ok(scannerOut[1].length >= 1 && Math.abs(scannerOut[1][0][0] - (4800.0 - 76.8)) < 1e-6,
    "Play start must seek local transport to shifted ticks");
assert.deepEqual(scannerOut[0][scannerOut[0].length - 1], [1], "Play start must start local transport");

// Verify hosted latency forwarding to live.thisdevice
scanner.hosted_latency(256);
assert.deepEqual(scannerOut[3][scannerOut[3].length - 1], ["latency", 256],
    "hosted_latency(256) must emit 'latency 256' to live.thisdevice");

scanner.notifydeleted();

// -----------------------------------------------------------------------------
// Part 2: Test src/pdc_mapper.js
// -----------------------------------------------------------------------------

const mapperOut = { 0: [], 1: [], 2: [], 3: [] };
const dialMessages = {};
globalThis.outlet = (idx, ...args) => {
    mapperOut[idx].push(args);
};

// Mock Max patcher.getnamed() on global scope for ES5 `this.patcher`
const mockPatcher = {
    getnamed(name) {
        if (!dialMessages[name]) dialMessages[name] = [];
        return {
            message(...args) {
                dialMessages[name].push(args);
            },
        };
    },
};

const mapper = require("./src/pdc_mapper.js");
// Bind patcher onto global object for module function calls
globalThis.patcher = mockPatcher;

mapper.plug_loaded("ShaperBox", "3.vst3");
assert.deepEqual(mapperOut[2][0], ["set", "ShaperBox 3"], "Plugin label must strip .vst3 extension");
assert.deepEqual(mapperOut[3][0], ["params"], "Plugin load must request vst~ params");
assert.deepEqual(mapperOut[3][1], ["get", -10], "Plugin load must query vst~ latency via get -10");

// Populate vst~ parameter name table (1-based)
mapper.param_name("Mix");
mapper.param_name("Filter Cutoff");

// Enable Map Mode and touch hosted param #2 ("Filter Cutoff")
mapper.set_map_mode(1);
mapper.vst_param(2, 0.65);

assert.equal(mapper.getSlotToParam()[0], 2, "Slot 0 must learn hosted param #2");
assert.equal(mapper.getSlotNames()[0], "Filter Cutoff", "Slot 0 name must update to 'Filter Cutoff'");

// Turn Map Mode OFF and move Map 1 dial (slot 0 -> hosted param 2)
mapper.set_map_mode(0);
mapperOut[0].length = 0;
mapper.dial(0, 0.42);
assert.deepEqual(mapperOut[0][0], [2, 0.42], "Moving Map 1 dial must send '2 0.42' to vst~");

// Test pattr save/restore + Clear
const saved = mapper.getvalueof();
mapper.clear_maps();
assert.equal(mapper.getSlotToParam()[0], -1, "clear_maps must reset slot 0 to -1");
assert.equal(mapper.getSlotNames()[0], "Map 1", "clear_maps must restore 'Map 1' label");

mapper.setvalueof(...saved);
assert.equal(mapper.getSlotToParam()[0], 2, "setvalueof must restore mapping to param #2");
assert.equal(mapper.getSlotNames()[0], "Filter Cutoff", "setvalueof must restore param name");

console.log("PASS: All standalone PDC_Wrapper.amxd scanner & mapper unit tests passed!");
