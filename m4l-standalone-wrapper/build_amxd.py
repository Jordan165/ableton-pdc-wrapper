#!/usr/bin/env python3
"""
build_amxd.py

Generates/loads PDC_Wrapper.maxpat, runs strict mandatory automated validators:
  1. Initial devicewidth == 156.0 and openinpresentation == 1 (rect == [0, 0, 156, 169]).
  2. All patchlines reference valid existing box IDs and valid inlet/outlet indices.
  3. Every presentation == 1 object (excluding bg_panel) satisfies
     x >= 0, y >= 0, x + w <= 562, and y + h <= 165.
  4. Zero bounding-box overlaps across all 24 horizontal sliders, 24 `×` delete buttons,
     and all left-column interactive controls.
  5. All 24 sliders, 24 `×` buttons, and vertical_divider start with hidden == 1,
     all non-UI objects have presentation == 0, and all varnames are unique.

Compiles src/pdc_scanner.js + src/pdc_mapper.js + PDC_Wrapper.maxpat into a
frozen binary PDC_Wrapper.amxd (mx@c Audio Effect container) and round-trip
verifies every embedded file.
"""

from __future__ import annotations

import argparse
import json
import struct
import sys
import time
from pathlib import Path
from typing import Any

from generate_patch import (
    DEVICE_HEIGHT,
    INITIAL_DEVICE_WIDTH,
    MAX_DEVICE_WIDTH,
    NUM_SLOTS,
    write_maxpat,
)

MAC_HFS_EPOCH_OFFSET = 2082844800
INTERACTIVE_CLASSES = {"live.slider", "live.text", "live.dial", "umenu", "dropfile", "textedit"}
UI_MAX_Y_BOUND = 165.0


def rects_overlap(r1: list[float], r2: list[float]) -> bool:
    """Returns True if two [x, y, w, h] rectangles have non-zero overlapping area."""
    x1, y1, w1, h1 = r1
    x2, y2, w2, h2 = r2
    return (x1 < x2 + w2) and (x2 < x1 + w1) and (y1 < y2 + h2) and (y2 < y1 + h1)


def validate_standalone_maxpat(data: dict[str, Any]) -> list[str]:
    """Runs all mandatory structural, patchline, bounds, hidden, and overlap checks."""
    errors: list[str] = []

    if not isinstance(data, dict) or "patcher" not in data:
        return ["Top-level JSON must contain 'patcher'."]

    patcher = data["patcher"]
    if not isinstance(patcher, dict):
        return ["'patcher' must be a JSON object."]

    # --- Check 1: Initial devicewidth == 156.0 and openinpresentation == 1 ---
    if patcher.get("openinpresentation") != 1:
        errors.append(
            f"Check 1 failed: openinpresentation must be 1 (got {patcher.get('openinpresentation')!r})."
        )
    if float(patcher.get("devicewidth", 0.0)) != INITIAL_DEVICE_WIDTH:
        errors.append(
            f"Check 1 failed: initial devicewidth must be {INITIAL_DEVICE_WIDTH} "
            f"(got {patcher.get('devicewidth')!r})."
        )
    if patcher.get("rect") != [0, 0, int(INITIAL_DEVICE_WIDTH), int(DEVICE_HEIGHT)]:
        errors.append(
            f"Check 1 failed: initial rect must be [0, 0, 156, 169] (got {patcher.get('rect')!r})."
        )

    boxes_raw = patcher.get("boxes", [])
    lines_raw = patcher.get("lines", [])
    if not isinstance(boxes_raw, list) or not isinstance(lines_raw, list):
        return ["'boxes' and 'lines' must be arrays."]

    box_by_id: dict[str, dict[str, Any]] = {}
    seen_varnames: set[str] = set()
    interactive_rects: list[tuple[str, str, list[float]]] = []
    slider_count = 0
    del_count = 0

    for idx, entry in enumerate(boxes_raw):
        if not isinstance(entry, dict) or "box" not in entry or not isinstance(entry["box"], dict):
            errors.append(f"boxes[{idx}] malformed.")
            continue
        box = entry["box"]
        box_id = box.get("id")
        if not isinstance(box_id, str) or not box_id:
            errors.append(f"boxes[{idx}] missing string id.")
            continue
        if box_id in box_by_id:
            errors.append(f"Duplicate box id: '{box_id}'.")
        box_by_id[box_id] = box

        varname = box.get("varname")
        if not isinstance(varname, str) or not varname.strip():
            errors.append(f"Box '{box_id}' missing scripting name ('varname').")
        elif varname in seen_varnames:
            errors.append(f"Duplicate varname: '{varname}'.")
        else:
            seen_varnames.add(varname)

        pres = box.get("presentation")
        maxclass = box.get("maxclass", "")

        if pres not in (0, 1):
            errors.append(f"Box '{box_id}' must explicitly set presentation to 0 or 1 (got {pres!r}).")

        if maxclass == "live.dial":
            errors.append(f"Legacy live.dial '{box_id}' must be removed in favor of 24 horizontal live.sliders.")

        # --- Check 2 (Bounds): every presentation==1 object (excluding bg_panel) <= 562x165 ---
        if pres == 1:
            prect = box.get("presentation_rect")
            if not (isinstance(prect, list) and len(prect) == 4):
                errors.append(f"Bounds check failed: UI box '{box_id}' has invalid presentation_rect {prect!r}.")
            else:
                x, y, w, h = [float(v) for v in prect]
                is_bg_panel = (varname == "bg_panel" or box.get("background") == 1)
                if is_bg_panel:
                    if [x, y, w, h] != [0.0, 0.0, INITIAL_DEVICE_WIDTH, DEVICE_HEIGHT]:
                        errors.append(
                            f"Bounds check failed: bg_panel '{box_id}' initial rect must be "
                            f"[0, 0, 156, 169], got {prect}."
                        )
                else:
                    if x < 0 or y < 0 or (x + w) > MAX_DEVICE_WIDTH or (y + h) > UI_MAX_Y_BOUND:
                        errors.append(
                            f"Bounds check failed: UI box '{box_id}' ({varname}) rect {prect} "
                            f"violates [0..{MAX_DEVICE_WIDTH}, 0..{UI_MAX_Y_BOUND}]."
                        )

                if maxclass in INTERACTIVE_CLASSES:
                    interactive_rects.append((box_id, varname or box_id, [x, y, w, h]))

            # Verify 24 sliders, 24 `×` buttons, solid button appearance, and vertical_divider initial hidden
            if maxclass == "live.text" and box.get("appearance") != 0:
                errors.append(
                    f"Button '{box_id}' ({varname}) must use appearance == 0 (solid button, not checkbox)."
                )

            if varname and varname.startswith("map_slider_"):
                slider_count += 1
                if maxclass != "live.slider" or box.get("orientation") != 1:
                    errors.append(f"Slider '{box_id}' must be horizontal live.slider (orientation: 1).")
                if box.get("hidden") != 1:
                    errors.append(f"Slider '{box_id}' must start with hidden == 1.")
                if box.get("fontsize") != 9.0:
                    errors.append(f"Slider '{box_id}' must have fontsize 9.0.")
                if prect and [float(prect[2]), float(prect[3])] != [110.0, 27.0]:
                    errors.append(f"Slider '{box_id}' must be 110x27px, got {prect[2]}x{prect[3]}.")
            elif varname and varname.startswith("map_del_"):
                del_count += 1
                if maxclass != "live.text" or box.get("mode") != 0 or box.get("text") != "\u00d7":
                    errors.append(f"Delete button '{box_id}' must be live.text mode 0 with text '×'.")
                if box.get("hidden") != 1:
                    errors.append(f"Delete button '{box_id}' must start with hidden == 1.")
                if box.get("fontsize") != 9.0:
                    errors.append(f"Delete button '{box_id}' must have fontsize 9.0.")
                if prect and [float(prect[2]), float(prect[3])] != [14.0, 16.0]:
                    errors.append(f"Delete button '{box_id}' must be 14x16px, got {prect[2]}x{prect[3]}.")
            elif varname == "vertical_divider":
                if box.get("hidden") != 1:
                    errors.append("vertical_divider must start with hidden == 1.")
        else:
            if maxclass in INTERACTIVE_CLASSES:
                errors.append(f"Interactive control '{box_id}' must have presentation == 1.")

    if slider_count != NUM_SLOTS:
        errors.append(f"Expected exactly {NUM_SLOTS} horizontal live.slider slots, found {slider_count}.")
    if del_count != NUM_SLOTS:
        errors.append(f"Expected exactly {NUM_SLOTS} delete '×' buttons, found {del_count}.")
    for required_ui in (
        "plugin_dropdown",
        "scan_plugins_btn",
        "plugin_dropzone",
        "plugin_search",
        "format_filter_btn",
        "clear_search_btn",
        "fav_btn",
    ):
        if required_ui not in seen_varnames:
            errors.append(f"Missing required UI object varname '{required_ui}'.")

    # Verify M4L device-local named transport uses `---` prefix and `@clocksource internal`
    transport_box = box_by_id.get("obj-transport")
    vst_box = box_by_id.get("obj-vst")
    pattr_box = box_by_id.get("obj-pattr-map")
    if not transport_box or "@name ---pdc_transport" not in transport_box.get("text", "") or "@clocksource internal" not in transport_box.get("text", ""):
        errors.append("obj-transport must declare '@name ---pdc_transport @clocksource internal'.")
    if not vst_box or "@transport ---pdc_transport" not in vst_box.get("text", ""):
        errors.append("obj-vst must declare '@transport ---pdc_transport'.")
    if not vst_box or "@floateditorwindow 1" not in vst_box.get("text", ""):
        errors.append("obj-vst must declare '@floateditorwindow 1' so clicking Ableton never hides the plugin UI.")

    # Verify Blob persistence (`parameter_enable: 1`, `parameter_type: 3`, `parameter_invisible: 1`)
    # so Ableton Live preserves hosted plugin + preset + mappings on Cmd+D Duplicate & Save/Load
    for persist_id, persist_box in (("obj-vst", vst_box), ("obj-pattr-map", pattr_box)):
        if not persist_box or persist_box.get("parameter_enable") != 1:
            errors.append(f"{persist_id} must set parameter_enable == 1 for Ableton Duplicate/Save persistence.")
        else:
            val_of = persist_box.get("saved_attribute_attributes", {}).get("valueof", {})
            if val_of.get("parameter_type") != 3 or val_of.get("parameter_invisible") != 1:
                errors.append(
                    f"{persist_id} must set parameter_type == 3 (Blob) and parameter_invisible == 1 (Stored Only)."
                )

    # --- Check 3: Zero bounding-box overlaps across all interactive controls ---
    for i in range(len(interactive_rects)):
        id_a, name_a, rect_a = interactive_rects[i]
        for j in range(i + 1, len(interactive_rects)):
            id_b, name_b, rect_b = interactive_rects[j]
            if rects_overlap(rect_a, rect_b):
                errors.append(
                    f"Overlap check failed: '{id_a}' ({name_a}, {rect_a}) overlaps "
                    f"'{id_b}' ({name_b}, {rect_b})!"
                )

    # --- Check 4: Patchline endpoint & port-index validation ---
    seen_cords: set[tuple[str, int, str, int]] = set()
    for idx, entry in enumerate(lines_raw):
        if not isinstance(entry, dict) or "patchline" not in entry or not isinstance(entry["patchline"], dict):
            errors.append(f"Patchline check failed: lines[{idx}] malformed.")
            continue
        pl = entry["patchline"]
        src = pl.get("source")
        dst = pl.get("destination")
        if not (isinstance(src, list) and len(src) == 2 and isinstance(dst, list) and len(dst) == 2):
            errors.append(f"Patchline check failed: lines[{idx}] malformed source/destination.")
            continue

        src_id, src_port = src[0], src[1]
        dst_id, dst_port = dst[0], dst[1]

        if src_id not in box_by_id:
            errors.append(f"Patchline check failed: lines[{idx}] unknown source '{src_id}'.")
            continue
        if dst_id not in box_by_id:
            errors.append(f"Patchline check failed: lines[{idx}] unknown destination '{dst_id}'.")
            continue
        if src_id == dst_id:
            errors.append(f"Patchline check failed: lines[{idx}] self-loop on '{src_id}'.")

        src_outlets = box_by_id[src_id].get("numoutlets", 0)
        dst_inlets = box_by_id[dst_id].get("numinlets", 0)
        if not isinstance(src_port, int) or src_port < 0 or src_port >= src_outlets:
            errors.append(
                f"Patchline check failed: lines[{idx}] outlet {src_port} out of range for '{src_id}' (numoutlets={src_outlets})."
            )
        if not isinstance(dst_port, int) or dst_port < 0 or dst_port >= dst_inlets:
            errors.append(
                f"Patchline check failed: lines[{idx}] inlet {dst_port} out of range for '{dst_id}' (numinlets={dst_inlets})."
            )

        cord = (src_id, src_port, dst_id, dst_port)
        if cord in seen_cords:
            errors.append(f"Patchline check failed: duplicate cord {cord}.")
        seen_cords.add(cord)

    if ("obj-prep-plugged", 0, "obj-js-scanner", 0) not in seen_cords:
        errors.append("Missing required cord ('obj-prep-plugged', 0) -> ('obj-js-scanner', 0) for plug_loaded activation.")

    return errors


# -----------------------------------------------------------------------------
# Frozen Max for Live (.amxd) Binary Container Builder (mx@c format)
# -----------------------------------------------------------------------------

def _be_chunk(tag: bytes, payload: bytes) -> bytes:
    assert len(tag) == 4
    return tag + struct.pack(">I", 8 + len(payload)) + payload


def _build_dire_entry(
    file_type: bytes,
    filename: str,
    size: int,
    offset: int,
    flag: int,
    mdat: int,
) -> bytes:
    name_bytes = filename.encode("utf-8") + b"\x00"
    pad_len = (4 - (len(name_bytes) % 4)) % 4
    name_padded = name_bytes + (b"\x00" * pad_len)

    fields = b"".join(
        [
            _be_chunk(b"type", file_type),
            _be_chunk(b"fnam", name_padded),
            _be_chunk(b"sz32", struct.pack(">I", size)),
            _be_chunk(b"of32", struct.pack(">I", offset)),
            _be_chunk(b"vers", struct.pack(">I", 0)),
            _be_chunk(b"flag", struct.pack(">I", flag)),
            _be_chunk(b"mdat", struct.pack(">I", mdat)),
        ]
    )
    return _be_chunk(b"dire", fields)


def pack_frozen_amxd(
    device_filename: str,
    patcher_bytes: bytes,
    embedded_files: list[tuple[str, bytes, bytes]],
    device_type: bytes = b"aaaa",
) -> bytes:
    """Packs patcher JSON and embedded JS scripts into a frozen mx@c .amxd binary."""
    mac_timestamp = int(time.time()) + MAC_HFS_EPOCH_OFFSET
    header_size = 16

    blobs: list[bytes] = []
    dires: list[bytes] = []
    cursor = header_size

    blobs.append(patcher_bytes)
    dires.append(
        _build_dire_entry(
            file_type=b"JSON",
            filename=device_filename,
            size=len(patcher_bytes),
            offset=cursor,
            flag=0x00000011,
            mdat=mac_timestamp,
        )
    )
    cursor += len(patcher_bytes)

    for fname, ftype, fbytes in embedded_files:
        blobs.append(fbytes)
        dires.append(
            _build_dire_entry(
                file_type=ftype,
                filename=fname,
                size=len(fbytes),
                offset=cursor,
                flag=0x00000000,
                mdat=mac_timestamp,
            )
        )
        cursor += len(fbytes)

    dlst_offset = cursor
    dlst_chunk = _be_chunk(b"dlst", b"".join(dires))
    mx_header = b"mx@c" + struct.pack(">I", header_size) + struct.pack(">Q", dlst_offset)
    ptch_payload = mx_header + b"".join(blobs) + dlst_chunk

    return b"".join(
        [
            b"ampf",
            struct.pack("<I", 4),
            device_type,
            b"meta",
            struct.pack("<I", 4),
            struct.pack("<I", 7),
            b"ptch",
            struct.pack("<I", len(ptch_payload)),
            ptch_payload,
        ]
    )


def verify_frozen_amxd(amxd_bytes: bytes, expected_files: dict[str, bytes]) -> None:
    """Round-trip parses and verifies headers, offsets, and exact embedded file payloads."""
    if amxd_bytes[0:4] != b"ampf" or amxd_bytes[8:12] != b"aaaa":
        raise ValueError("Invalid ampf Audio Effect header.")
    if amxd_bytes[12:16] != b"meta" or struct.unpack_from("<II", amxd_bytes, 16) != (4, 7):
        raise ValueError("Invalid meta frozen header.")
    if amxd_bytes[24:28] != b"ptch":
        raise ValueError("Missing ptch chunk.")

    ptch_len = struct.unpack_from("<I", amxd_bytes, 28)[0]
    ptch = amxd_bytes[32:]
    if len(ptch) != ptch_len or ptch[0:4] != b"mx@c":
        raise ValueError("Invalid ptch / mx@c payload.")

    dlst_offset = struct.unpack_from(">Q", ptch, 8)[0]
    if ptch[dlst_offset : dlst_offset + 4] != b"dlst":
        raise ValueError("Missing dlst directory table.")

    dlst_size = struct.unpack_from(">I", ptch, dlst_offset + 4)[0]
    pos = dlst_offset + 8
    end = dlst_offset + dlst_size
    extracted: dict[str, bytes] = {}

    while pos < end:
        if ptch[pos : pos + 4] != b"dire":
            raise ValueError("Unexpected chunk inside dlst.")
        chunk_size = struct.unpack_from(">I", ptch, pos + 4)[0]
        sub_pos = pos + 8
        sub_end = pos + chunk_size
        fields: dict[str, bytes] = {}
        while sub_pos < sub_end:
            sub_tag = ptch[sub_pos : sub_pos + 4].decode("ascii")
            sub_size = struct.unpack_from(">I", ptch, sub_pos + 4)[0]
            fields[sub_tag] = ptch[sub_pos + 8 : sub_pos + sub_size]
            sub_pos += sub_size
        fname = fields["fnam"].split(b"\x00", 1)[0].decode("utf-8")
        sz32 = struct.unpack(">I", fields["sz32"])[0]
        of32 = struct.unpack(">I", fields["of32"])[0]
        extracted[fname] = ptch[of32 : of32 + sz32]
        pos += chunk_size

    for name, expected_data in expected_files.items():
        if extracted.get(name) != expected_data:
            raise ValueError(f"Round-trip verification mismatch for embedded file '{name}'.")

    json.loads(extracted["PDC_Wrapper.amxd"].decode("utf-8"))


def main() -> int:
    parser = argparse.ArgumentParser(description="Build & validate standalone PDC_Wrapper.amxd")
    parser.add_argument(
        "--output",
        type=Path,
        default=None,
        help="Output path for PDC_Wrapper.amxd (default: m4l-standalone-wrapper/PDC_Wrapper.amxd)",
    )
    parser.add_argument(
        "--no-regenerate",
        action="store_true",
        help="Use existing PDC_Wrapper.maxpat instead of regenerating from generate_patch.py",
    )
    args = parser.parse_args()

    script_dir = Path(__file__).resolve().parent
    maxpat_path = script_dir / "PDC_Wrapper.maxpat"
    scanner_js_path = script_dir / "src" / "pdc_scanner.js"
    mapper_js_path = script_dir / "src" / "pdc_mapper.js"
    output_path = args.output.resolve() if args.output else (script_dir / "PDC_Wrapper.amxd")

    for js_file in (scanner_js_path, mapper_js_path):
        if not js_file.is_file():
            print(f"ERROR: Missing required JS file: {js_file}", file=sys.stderr)
            return 1

    if not args.no_regenerate or not maxpat_path.is_file():
        patch_dict = write_maxpat(maxpat_path)
        print(f"[build_amxd] Generated {maxpat_path.name}")
    else:
        patch_dict = json.loads(maxpat_path.read_text(encoding="utf-8"))

    errors = validate_standalone_maxpat(patch_dict)
    if errors:
        print("ERROR: Standalone PDC_Wrapper.maxpat validation FAILED:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    boxes = patch_dict["patcher"]["boxes"]
    lines = patch_dict["patcher"]["lines"]
    ui_count = sum(1 for b in boxes if b["box"].get("presentation") == 1)
    print(
        f"[build_amxd] Validation PASSED: {len(boxes)} boxes ({ui_count} UI: 24 horizontal sliders + 24 '×' + left column), "
        f"{len(lines)} patchlines, initial width=156px, max bounds<={int(MAX_DEVICE_WIDTH)}x165, 0 overlaps."
    )

    patcher_bytes = (json.dumps(patch_dict, indent="\t") + "\n").encode("utf-8")
    scanner_bytes = scanner_js_path.read_bytes()
    mapper_bytes = mapper_js_path.read_bytes()

    amxd_bytes = pack_frozen_amxd(
        device_filename="PDC_Wrapper.amxd",
        patcher_bytes=patcher_bytes,
        embedded_files=[
            ("pdc_scanner.js", b"TEXT", scanner_bytes),
            ("pdc_mapper.js", b"TEXT", mapper_bytes),
        ],
    )

    verify_frozen_amxd(
        amxd_bytes,
        expected_files={
            "PDC_Wrapper.amxd": patcher_bytes,
            "pdc_scanner.js": scanner_bytes,
            "pdc_mapper.js": mapper_bytes,
        },
    )

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_bytes(amxd_bytes)
    print(
        f"[build_amxd] Built & verified {output_path} "
        f"({len(amxd_bytes)} bytes, frozen mx@c audio effect embedding pdc_scanner.js + pdc_mapper.js)."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
