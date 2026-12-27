# Universal Ableton PDC Wrapper & M4L Bridge

Solves Ableton Live's **Plugin Delay Compensation (PDC) Transport / Timeline sync bug** for any third-party VST3 (and AU on macOS) plugin without adding extra audio buffering latency.

This monorepo provides **two complete solutions** — choose whichever fits your workflow:

---

## Option A: Standalone Max for Live Wrapper (`m4l-standalone-wrapper/PDC_Wrapper.amxd`)
*Zero C++ installation and zero Master-track bridge required — single drop-in `.amxd` device for Ableton Live 12.*

- **Self-Contained LOM Scanner (`src/pdc_scanner.js`)**: Starts from `this_device`, traverses Tracks, nested Group Tracks, Return Tracks, Master Track, and recursive `RackDevice` parallel chains (matching Ableton's max-chain PDC rule and including bypassed/disabled devices).
- **Hosted Plugin + Shifted Transport**: Uses `vst~ 2 2 @autosave 1 @transport #0_pdc_transport` coupled to a dedicated local `#0_pdc_transport` shifted backwards by `upstream_latency_ms` (converted to ticks at 480 ticks/beat), and forwards the hosted plugin's own latency (`get -10`) to `live.thisdevice`.
- **Configure-Style 8-Slot Mapper (`src/pdc_mapper.js`)**: 8 `live.dial` slots (`Map 1`–`Map 8`) inside a validated `360 x 169 px` Ableton Device View grid with automatic parameter learning, dynamic `_parameter_shortname` renaming, bidirectional sync, `Clear`, and `pattr` persistence.

## Option B: Native C++/JUCE VST3 Wrapper + M4L Bridge (`vst3-wrapper/` + `m4l-bridge/`)
*Native embedded plugin UI, 32 automatable `Map` slots, sidechain bus forwarding, dynamic window resizing, and clean OS pop-out window.*

1. **`m4l-bridge/PDC_Bridge.amxd`** — Placed once on the **Master** track (zero-latency bit-transparent pass-through). Scans the entire Live Object Model and broadcasts `/pdc <Bridge_ID> <latency_ms>` over local UDP (`127.0.0.1:47110`).
2. **`vst3-wrapper/PDC_Wrapper.vst3`** — Lean C++17 / JUCE 8 VST3 plugin host with:
   - **`UdpLatencyReceiver`**: Process-wide unique `Bridge_ID` registry (`1..9999`) with Ctrl+D/Cmd+D duplicate collision protection + `SO_REUSEADDR` UDP/OSC listener.
   - **`ShiftedPlayHead`**: Lock-free `juce::AudioPlayHead` shifting `timeInSamples`, `timeInSeconds`, `ppqPosition`, and bar boundaries.
   - **`PluginHostManager`**: VST3 + AU (macOS) hosting, cached `KnownPluginList` + background scanner, Stereo I/O + optional Stereo Sidechain forwarding, hosted latency forwarding, and lock-free `processBlock`.
   - **`ParameterMapper`**: 32 generic `"Map 1"`–`"Map 32"` slots with dynamic Ableton renaming and XML state persistence for `.adv` presets.
   - **`PluginEditor`**: 24 px dark top bar (collapses to 8 px hover strip), amber `[Map]` toggle, green/grey PDC heartbeat indicator, `[Pop-out]` OS window, and `childBoundsChanged()` auto-resizing.

---

## Downloads

Download pre-built binaries directly from the **[Releases](../../releases)** page or the latest **[GitHub Actions](../../actions)** run:
- **`PDC_Wrapper.amxd`** — Standalone Max for Live device (macOS & Windows, Ableton Live 12)
- **`Ableton-PDC-Wrapper-Windows-x64.zip`** — `PDC_Wrapper.vst3` (x64) + `PDC_Bridge.amxd` + `PDC_Wrapper.amxd`
- **`Ableton-PDC-Wrapper-macOS-Universal.zip`** — `PDC_Wrapper.vst3` (Universal `arm64 + x86_64`, ad-hoc signed) + `PDC_Bridge.amxd` + `PDC_Wrapper.amxd`

---

## Building from Source

```bash
# 1. Build & validate Standalone M4L PDC_Wrapper.amxd
python3 m4l-standalone-wrapper/build_amxd.py
node m4l-standalone-wrapper/test_standalone_wrapper.mjs

# 2. Build & validate Master-track M4L PDC_Bridge.amxd
python3 m4l-bridge/build_amxd.py
node m4l-bridge/test_pdc_scanner.mjs

# 3. Build C++/JUCE VST3 Wrapper & run unit tests (CMake fetches JUCE 8 automatically)
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --target PDC_Wrapper_VST3 PDC_Wrapper_Tests --parallel
ctest --test-dir build -C Release --output-on-failure
```
