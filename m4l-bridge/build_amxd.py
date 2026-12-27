#!/usr/bin/env python3
"""
build_amxd.py

Generates/loads PDC_Bridge.maxpat, validates all JSON structure, object schemas,
scripting names (varnames), and patchlines, embeds pdc_scanner.js into a valid
Max for Live frozen binary container (mx@c format), outputs PDC_Bridge.amxd,
and performs a full binary round-trip verification of the resulting device.

Usage:
    python3 m4l-bridge/build_amxd.py
    python3 m4l-bridge/build_amxd.py --output dist/PDC_Bridge.amxd
    python3 m4l-bridge/build_amxd.py --regenerate-maxpat
"""

from __future__ import annotations

import argparse
import json
import struct
import sys
import time
from pathlib import Path
from typing import Any

# Max HFS+ epoch offset: seconds between 1904-01-01 and 1970-01-01
MAC_HFS_EPOCH_OFFSET = 2082844800

DEVICE_WIDTH = 168.0
DEVICE_HEIGHT = 169.0

REQUIRED_SCRIPTING_NAMES = {
    "audio_in",
    "audio_out",
    "live_thisdevice",
    "pdc_scanner_js",
    "udp_sender",
    "rescan_btn",
    "status_led",
    "status_label",
    "wrapper_count_label",
}


def build_maxpat_dict() -> dict[str, Any]:
    """Constructs the decoupled PDC_Bridge.maxpat JSON patcher definition."""
    boxes = [
        # --- Audio Pass-Through (0 samples extra latency on Master track) ---
        {
            "box": {
                "id": "obj-1",
                "maxclass": "newobj",
                "numinlets": 2,
                "numoutlets": 2,
                "outlettype": ["signal", "signal"],
                "patching_rect": [30.0, 30.0, 55.0, 22.0],
                "text": "plugin~",
                "varname": "audio_in",
            }
        },
        {
            "box": {
                "id": "obj-2",
                "maxclass": "newobj",
                "numinlets": 2,
                "numoutlets": 2,
                "outlettype": ["signal", "signal"],
                "patching_rect": [30.0, 90.0, 55.0, 22.0],
                "text": "plugout~",
                "varname": "audio_out",
            }
        },
        # --- Initialization & Manual Rescan ---
        {
            "box": {
                "id": "obj-3",
                "maxclass": "newobj",
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["bang", "bang"],
                "patching_rect": [140.0, 30.0, 88.0, 22.0],
                "text": "live.thisdevice",
                "varname": "live_thisdevice",
            }
        },
        {
            "box": {
                "id": "obj-4",
                "maxclass": "message",
                "numinlets": 2,
                "numoutlets": 1,
                "outlettype": [""],
                "patching_rect": [140.0, 70.0, 35.0, 22.0],
                "text": "init",
                "varname": "msg_init",
            }
        },
        {
            "box": {
                "activebgcolor": [0.18, 0.2, 0.25, 1.0],
                "activebgoncolor": [0.96, 0.62, 0.04, 1.0],
                "activetextcolor": [0.95, 0.96, 0.98, 1.0],
                "activetextoncolor": [0.09, 0.09, 0.11, 1.0],
                "appearance": 1,
                "bgcolor": [0.16, 0.17, 0.21, 1.0],
                "bordercolor": [0.28, 0.3, 0.36, 1.0],
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 10.5,
                "id": "obj-5",
                "maxclass": "live.text",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "parameter_enable": 1,
                "patching_rect": [250.0, 30.0, 76.0, 24.0],
                "presentation": 1,
                "presentation_rect": [14.0, 102.0, 140.0, 24.0],
                "rounded": 4.0,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_enum": ["val1", "val2"],
                        "parameter_invisible": 2,
                        "parameter_longname": "Rescan",
                        "parameter_mmax": 1,
                        "parameter_shortname": "Rescan",
                        "parameter_type": 2,
                    }
                },
                "text": "Rescan",
                "texton": "Rescanning",
                "varname": "rescan_btn",
            }
        },
        {
            "box": {
                "id": "obj-6",
                "maxclass": "message",
                "numinlets": 2,
                "numoutlets": 1,
                "outlettype": [""],
                "patching_rect": [250.0, 70.0, 48.0, 22.0],
                "text": "rescan",
                "varname": "msg_rescan",
            }
        },
        # --- Core LOM Scanner Script (Embedded in Frozen AMXD) ---
        {
            "box": {
                "id": "obj-7",
                "maxclass": "newobj",
                "numinlets": 1,
                "numoutlets": 3,
                "outlettype": ["", "", ""],
                "patching_rect": [140.0, 120.0, 130.0, 22.0],
                "saved_object_attributes": {
                    "filename": "pdc_scanner.js",
                    "parameter_enable": 0,
                },
                "text": "js pdc_scanner.js",
                "varname": "pdc_scanner_js",
            }
        },
        # --- Local UDP OSC Broadcaster ---
        {
            "box": {
                "id": "obj-8",
                "maxclass": "newobj",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [140.0, 180.0, 155.0, 22.0],
                "text": "udpsend 127.0.0.1 47110",
                "varname": "udp_sender",
            }
        },
        # --- Status LED & Status Label ---
        {
            "box": {
                "bgcolor": [0.12, 0.13, 0.16, 1.0],
                "id": "obj-9",
                "ignoreclick": 1,
                "maxclass": "led",
                "numinlets": 1,
                "numoutlets": 1,
                "offcolor": [0.96, 0.62, 0.04, 1.0],
                "oncolor": [0.13, 0.77, 0.37, 1.0],
                "outlettype": ["int"],
                "parameter_enable": 0,
                "patching_rect": [320.0, 180.0, 24.0, 24.0],
                "presentation": 1,
                "presentation_rect": [14.0, 44.0, 16.0, 16.0],
                "varname": "status_led",
            }
        },
        {
            "box": {
                "id": "obj-10",
                "maxclass": "newobj",
                "numinlets": 1,
                "numoutlets": 3,
                "outlettype": ["bang", "bang", ""],
                "patching_rect": [365.0, 180.0, 65.0, 22.0],
                "text": "select 1 0",
                "varname": "status_select",
            }
        },
        {
            "box": {
                "id": "obj-11",
                "maxclass": "message",
                "numinlets": 2,
                "numoutlets": 1,
                "outlettype": [""],
                "patching_rect": [365.0, 220.0, 68.0, 22.0],
                "text": "set Active",
                "varname": "msg_status_active",
            }
        },
        {
            "box": {
                "id": "obj-12",
                "maxclass": "message",
                "numinlets": 2,
                "numoutlets": 1,
                "outlettype": [""],
                "patching_rect": [445.0, 220.0, 88.0, 22.0],
                "text": "set Scanning...",
                "varname": "msg_status_scanning",
            }
        },
        {
            "box": {
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 11.0,
                "id": "obj-13",
                "maxclass": "comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [365.0, 265.0, 110.0, 20.0],
                "presentation": 1,
                "presentation_rect": [36.0, 42.0, 118.0, 20.0],
                "text": "Scanning...",
                "textcolor": [0.9, 0.91, 0.94, 1.0],
                "varname": "status_label",
            }
        },
        # --- Linked Wrapper Count Readout ---
        {
            "box": {
                "fontname": "Ableton Sans Medium",
                "fontsize": 10.5,
                "id": "obj-14",
                "maxclass": "comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [250.0, 265.0, 100.0, 20.0],
                "presentation": 1,
                "presentation_rect": [14.0, 70.0, 140.0, 20.0],
                "text": "0 wrappers",
                "textcolor": [0.64, 0.67, 0.74, 1.0],
                "varname": "wrapper_count_label",
            }
        },
        # --- Compact Dark-Mode Presentation UI Chrome ---
        {
            "box": {
                "fontface": 1,
                "fontname": "Ableton Sans Bold",
                "fontsize": 11.0,
                "id": "obj-16",
                "maxclass": "comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 265.0, 120.0, 20.0],
                "presentation": 1,
                "presentation_rect": [14.0, 10.0, 140.0, 20.0],
                "text": "PDC BRIDGE",
                "textcolor": [0.96, 0.97, 0.99, 1.0],
                "varname": "title_label",
            }
        },
        {
            "box": {
                "angle": 270.0,
                "bgcolor": [0.22, 0.24, 0.29, 1.0],
                "border": 0,
                "id": "obj-17",
                "maxclass": "panel",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 295.0, 140.0, 2.0],
                "presentation": 1,
                "presentation_rect": [14.0, 32.0, 140.0, 1.0],
                "proportion": 0.5,
                "rounded": 0,
                "varname": "header_divider",
            }
        },
        {
            "box": {
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.0,
                "id": "obj-18",
                "maxclass": "comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 310.0, 140.0, 18.0],
                "presentation": 1,
                "presentation_rect": [14.0, 140.0, 140.0, 18.0],
                "text": "UDP 127.0.0.1:47110",
                "textcolor": [0.46, 0.49, 0.56, 1.0],
                "varname": "udp_info_label",
            }
        },
        {
            "box": {
                "angle": 270.0,
                "background": 1,
                "bgcolor": [0.11, 0.12, 0.15, 1.0],
                "border": 1,
                "bordercolor": [0.22, 0.24, 0.29, 1.0],
                "id": "obj-15",
                "maxclass": "panel",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [15.0, 250.0, 168.0, 169.0],
                "presentation": 1,
                "presentation_rect": [0.0, 0.0, DEVICE_WIDTH, DEVICE_HEIGHT],
                "proportion": 0.5,
                "rounded": 6,
                "varname": "bg_panel",
            }
        },
    ]

    lines = [
        # Stereo bit-transparent Master audio pass-through
        {"patchline": {"source": ["obj-1", 0], "destination": ["obj-2", 0]}},
        {"patchline": {"source": ["obj-1", 1], "destination": ["obj-2", 1]}},
        # live.thisdevice -> init -> js pdc_scanner.js
        {"patchline": {"source": ["obj-3", 0], "destination": ["obj-4", 0]}},
        {"patchline": {"source": ["obj-4", 0], "destination": ["obj-7", 0]}},
        # Rescan button -> rescan -> js pdc_scanner.js
        {"patchline": {"source": ["obj-5", 0], "destination": ["obj-6", 0]}},
        {"patchline": {"source": ["obj-6", 0], "destination": ["obj-7", 0]}},
        # js outlet 0 (/pdc <id> <ms>) -> udpsend 127.0.0.1 47110
        {"patchline": {"source": ["obj-7", 0], "destination": ["obj-8", 0]}},
        # js outlet 1 (status 0/1) -> status LED & status label
        {"patchline": {"source": ["obj-7", 1], "destination": ["obj-9", 0]}},
        {"patchline": {"source": ["obj-7", 1], "destination": ["obj-10", 0]}},
        {"patchline": {"source": ["obj-10", 0], "destination": ["obj-11", 0]}},
        {"patchline": {"source": ["obj-10", 1], "destination": ["obj-12", 0]}},
        {"patchline": {"source": ["obj-11", 0], "destination": ["obj-13", 0]}},
        {"patchline": {"source": ["obj-12", 0], "destination": ["obj-13", 0]}},
        # js outlet 2 (set "N wrappers") -> wrapper count label
        {"patchline": {"source": ["obj-7", 2], "destination": ["obj-14", 0]}},
    ]

    return {
        "patcher": {
            "fileversion": 1,
            "appversion": {
                "major": 8,
                "minor": 6,
                "revision": 4,
                "architecture": "x64",
                "modernui": 1,
            },
            "classnamespace": "box",
            "rect": [100.0, 100.0, 640.0, 480.0],
            "bglocked": 0,
            "openinpresentation": 1,
            "default_fontsize": 11.0,
            "default_fontface": 0,
            "default_fontname": "Ableton Sans Medium",
            "gridonopen": 1,
            "gridsize": [15.0, 15.0],
            "gridsnaponopen": 1,
            "objectsnaponopen": 1,
            "statusbarvisible": 2,
            "toolbarvisible": 1,
            "lefttoolbarpinned": 0,
            "toptoolbarpinned": 0,
            "righttoolbarpinned": 0,
            "bottomtoolbarpinned": 0,
            "toolbars_unpinned_last_save": 0,
            "tallnewobj": 0,
            "boxanimatetime": 200,
            "enablehscroll": 1,
            "enablevscroll": 1,
            "devicewidth": DEVICE_WIDTH,
            "description": "Scans Ableton Live Object Model PDC latencies and broadcasts /pdc <Bridge_ID> <latency_ms> over UDP.",
            "digest": "Universal Ableton PDC Bridge",
            "tags": "pdc latency bridge ableton",
            "style": "",
            "subpatcher_template": "",
            "assistshowspatchername": 0,
            "boxes": boxes,
            "lines": lines,
            "parameters": {
                "obj-5": ["Rescan", "Rescan", 0],
            },
            "dependency_cache": [
                {
                    "name": "pdc_scanner.js",
                    "bootpath": ".",
                    "type": "TEXT",
                    "implicit": 1,
                }
            ],
            "autosave": 0,
        }
    }


def validate_maxpat(data: dict[str, Any]) -> list[str]:
    """Validates patcher JSON schema, object IDs, scripting names, and patchlines."""
    errors: list[str] = []

    if not isinstance(data, dict) or "patcher" not in data:
        return ["Top-level JSON must be an object containing a 'patcher' key."]

    patcher = data["patcher"]
    if not isinstance(patcher, dict):
        return ["'patcher' must be a JSON object."]

    for required_key in ("fileversion", "boxes", "lines", "openinpresentation", "devicewidth"):
        if required_key not in patcher:
            errors.append(f"Missing required patcher key: '{required_key}'")

    if patcher.get("openinpresentation") != 1:
        errors.append("Expected 'openinpresentation' to be 1 for M4L device UI.")

    boxes_raw = patcher.get("boxes", [])
    lines_raw = patcher.get("lines", [])
    if not isinstance(boxes_raw, list) or not isinstance(lines_raw, list):
        return ["'boxes' and 'lines' must be JSON arrays."]

    box_by_id: dict[str, dict[str, Any]] = {}
    seen_varnames: set[str] = set()

    for idx, entry in enumerate(boxes_raw):
        if not isinstance(entry, dict) or "box" not in entry or not isinstance(entry["box"], dict):
            errors.append(f"boxes[{idx}] must be an object with a 'box' dict.")
            continue
        box = entry["box"]
        box_id = box.get("id")
        if not isinstance(box_id, str) or not box_id:
            errors.append(f"boxes[{idx}] is missing a valid string 'id'.")
            continue
        if box_id in box_by_id:
            errors.append(f"Duplicate box id: '{box_id}'")
        box_by_id[box_id] = box

        for req_field in ("maxclass", "numinlets", "numoutlets", "patching_rect"):
            if req_field not in box:
                errors.append(f"Box '{box_id}' missing required field '{req_field}'.")

        varname = box.get("varname")
        if not isinstance(varname, str) or not varname.strip():
            errors.append(f"Box '{box_id}' missing non-empty scripting name ('varname').")
        else:
            if varname in seen_varnames:
                errors.append(f"Duplicate scripting name ('varname'): '{varname}'")
            seen_varnames.add(varname)

        # Validate parameter_enable objects have saved_attribute_attributes
        if box.get("parameter_enable") == 1:
            if "saved_attribute_attributes" not in box:
                errors.append(f"Box '{box_id}' has parameter_enable=1 without saved_attribute_attributes.")

        # Validate presentation_rect bounds if shown in presentation
        if box.get("presentation") == 1:
            prect = box.get("presentation_rect")
            if not (isinstance(prect, list) and len(prect) == 4):
                errors.append(f"Box '{box_id}' has presentation=1 with invalid presentation_rect.")
            else:
                x, y, w, h = prect
                if x < 0 or y < 0 or x + w > DEVICE_WIDTH + 0.5 or y + h > DEVICE_HEIGHT + 0.5:
                    errors.append(
                        f"Box '{box_id}' presentation_rect {prect} exceeds device bounds ({DEVICE_WIDTH}x{DEVICE_HEIGHT})."
                    )

    missing_varnames = REQUIRED_SCRIPTING_NAMES - seen_varnames
    if missing_varnames:
        errors.append(f"Missing required scripting names: {sorted(missing_varnames)}")

    # Validate patchlines (endpoints, port index bounds, duplicates, self-loops)
    seen_cords: set[tuple[str, int, str, int]] = set()
    for idx, entry in enumerate(lines_raw):
        if not isinstance(entry, dict) or "patchline" not in entry or not isinstance(entry["patchline"], dict):
            errors.append(f"lines[{idx}] must be an object with a 'patchline' dict.")
            continue
        pl = entry["patchline"]
        src = pl.get("source")
        dst = pl.get("destination")
        if not (isinstance(src, list) and len(src) == 2 and isinstance(dst, list) and len(dst) == 2):
            errors.append(f"lines[{idx}] has malformed source/destination.")
            continue

        src_id, src_port = src[0], src[1]
        dst_id, dst_port = dst[0], dst[1]

        if src_id not in box_by_id:
            errors.append(f"lines[{idx}] references unknown source box '{src_id}'.")
            continue
        if dst_id not in box_by_id:
            errors.append(f"lines[{idx}] references unknown destination box '{dst_id}'.")
            continue
        if src_id == dst_id:
            errors.append(f"lines[{idx}] creates a self-loop on box '{src_id}'.")

        src_outlets = box_by_id[src_id].get("numoutlets", 0)
        dst_inlets = box_by_id[dst_id].get("numinlets", 0)
        if not isinstance(src_port, int) or src_port < 0 or src_port >= src_outlets:
            errors.append(
                f"lines[{idx}] source outlet {src_port} out of range for '{src_id}' (numoutlets={src_outlets})."
            )
        if not isinstance(dst_port, int) or dst_port < 0 or dst_port >= dst_inlets:
            errors.append(
                f"lines[{idx}] destination inlet {dst_port} out of range for '{dst_id}' (numinlets={dst_inlets})."
            )

        cord_key = (src_id, src_port, dst_id, dst_port)
        if cord_key in seen_cords:
            errors.append(f"Duplicate patchline detected: {cord_key}")
        seen_cords.add(cord_key)

    return errors


# -----------------------------------------------------------------------------
# Frozen Max for Live (.amxd) Binary Container Builder (mx@c format)
# -----------------------------------------------------------------------------

def _be_chunk(tag: bytes, payload: bytes) -> bytes:
    """Packs a big-endian Max collective sub-chunk where size includes the 8-byte header."""
    assert len(tag) == 4
    total_size = 8 + len(payload)
    return tag + struct.pack(">I", total_size) + payload


def _build_dire_entry(
    file_type: bytes,
    filename: str,
    size: int,
    offset: int,
    flag: int,
    mdat: int,
) -> bytes:
    """Builds a single 'dire' directory entry matching Max's frozen collective format."""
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
    patcher_bytes: bytes,
    js_bytes: bytes,
    device_type: bytes = b"aaaa",
    device_filename: str = "PDC_Bridge.amxd",
    js_filename: str = "pdc_scanner.js",
) -> bytes:
    """
    Packs patcher JSON and embedded JS into a frozen Max for Live .amxd binary.

    Top-level RIFF-style chunks (little-endian sizes):
      'ampf' [4] 'aaaa'        (Audio Effect device type)
      'meta' [4] uint32_LE(7)  (Frozen mx@c collective format)
      'ptch' [N] <mx@c payload>

    Inside 'ptch' (big-endian collective format):
      'mx@c' [uint32_BE(16)] [uint64_BE(dlst_offset)]
      <patcher JSON bytes>
      <pdc_scanner.js bytes>
      'dlst' [uint32_BE(size)] <dire entries>
    """
    assert len(device_type) == 4
    mac_timestamp = int(time.time()) + MAC_HFS_EPOCH_OFFSET

    header_size = 16  # 'mx@c' (4) + size (4) + dlst_offset (8)
    patcher_offset = header_size
    js_offset = patcher_offset + len(patcher_bytes)
    dlst_offset = js_offset + len(js_bytes)

    dire_patcher = _build_dire_entry(
        file_type=b"JSON",
        filename=device_filename,
        size=len(patcher_bytes),
        offset=patcher_offset,
        flag=0x00000011,  # Top-level device patcher flag
        mdat=mac_timestamp,
    )
    dire_js = _build_dire_entry(
        file_type=b"TEXT",
        filename=js_filename,
        size=len(js_bytes),
        offset=js_offset,
        flag=0x00000000,  # Embedded dependency flag
        mdat=mac_timestamp,
    )

    dlst_chunk = _be_chunk(b"dlst", dire_patcher + dire_js)
    mx_header = b"mx@c" + struct.pack(">I", header_size) + struct.pack(">Q", dlst_offset)
    ptch_payload = mx_header + patcher_bytes + js_bytes + dlst_chunk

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


def verify_frozen_amxd(amxd_bytes: bytes, expected_patcher: bytes, expected_js: bytes) -> None:
    """Round-trip parses and verifies every header, chunk, offset, and embedded payload."""
    if len(amxd_bytes) < 48:
        raise ValueError("AMXD binary is unexpectedly small.")

    # Verify top-level chunks
    if amxd_bytes[0:4] != b"ampf":
        raise ValueError("Missing 'ampf' magic header.")
    ampf_len = struct.unpack_from("<I", amxd_bytes, 4)[0]
    if ampf_len != 4 or amxd_bytes[8:12] != b"aaaa":
        raise ValueError(f"Expected Audio Effect ('aaaa'), got {amxd_bytes[8:12]!r}.")

    if amxd_bytes[12:16] != b"meta":
        raise ValueError("Missing 'meta' chunk.")
    meta_len, meta_ver = struct.unpack_from("<II", amxd_bytes, 16)
    if meta_len != 4 or meta_ver != 7:
        raise ValueError(f"Unexpected meta chunk: len={meta_len}, ver={meta_ver}.")

    if amxd_bytes[24:28] != b"ptch":
        raise ValueError("Missing 'ptch' chunk.")
    ptch_len = struct.unpack_from("<I", amxd_bytes, 28)[0]
    ptch = amxd_bytes[32:]
    if len(ptch) != ptch_len:
        raise ValueError(f"ptch length mismatch: header={ptch_len}, actual={len(ptch)}.")

    # Verify mx@c header
    if ptch[0:4] != b"mx@c":
        raise ValueError("Missing 'mx@c' frozen container header.")
    hdr_size = struct.unpack_from(">I", ptch, 4)[0]
    dlst_offset = struct.unpack_from(">Q", ptch, 8)[0]
    if hdr_size != 16:
        raise ValueError(f"Expected mx@c header size 16, got {hdr_size}.")
    if ptch[dlst_offset : dlst_offset + 4] != b"dlst":
        raise ValueError(f"Expected 'dlst' at offset {dlst_offset}.")

    dlst_size = struct.unpack_from(">I", ptch, dlst_offset + 4)[0]
    if dlst_offset + dlst_size != len(ptch):
        raise ValueError("dlst chunk does not end cleanly at end of ptch payload.")

    # Parse dire entries and extract embedded files
    pos = dlst_offset + 8
    end = dlst_offset + dlst_size
    extracted: dict[str, bytes] = {}

    while pos < end:
        tag = ptch[pos : pos + 4]
        chunk_size = struct.unpack_from(">I", ptch, pos + 4)[0]
        if tag != b"dire":
            raise ValueError(f"Unexpected chunk {tag!r} inside dlst.")
        sub_pos = pos + 8
        sub_end = pos + chunk_size
        meta_fields: dict[str, bytes] = {}
        while sub_pos < sub_end:
            sub_tag = ptch[sub_pos : sub_pos + 4].decode("ascii")
            sub_size = struct.unpack_from(">I", ptch, sub_pos + 4)[0]
            meta_fields[sub_tag] = ptch[sub_pos + 8 : sub_pos + sub_size]
            sub_pos += sub_size

        fname = meta_fields["fnam"].split(b"\x00", 1)[0].decode("utf-8")
        sz32 = struct.unpack(">I", meta_fields["sz32"])[0]
        of32 = struct.unpack(">I", meta_fields["of32"])[0]
        extracted[fname] = ptch[of32 : of32 + sz32]
        pos += chunk_size

    if extracted.get("PDC_Bridge.amxd") != expected_patcher:
        raise ValueError("Round-trip verification failed: embedded patcher JSON mismatch.")
    if extracted.get("pdc_scanner.js") != expected_js:
        raise ValueError("Round-trip verification failed: embedded pdc_scanner.js mismatch.")

    # Confirm extracted patcher is valid JSON
    json.loads(extracted["PDC_Bridge.amxd"].decode("utf-8"))


def main() -> int:
    parser = argparse.ArgumentParser(description="Build and validate PDC_Bridge.amxd")
    parser.add_argument(
        "--output",
        type=Path,
        default=None,
        help="Output path for PDC_Bridge.amxd (default: m4l-bridge/PDC_Bridge.amxd)",
    )
    parser.add_argument(
        "--regenerate-maxpat",
        action="store_true",
        help="Regenerate PDC_Bridge.maxpat from the canonical builder definition before compiling.",
    )
    args = parser.parse_args()

    script_dir = Path(__file__).resolve().parent
    maxpat_path = script_dir / "PDC_Bridge.maxpat"
    js_path = script_dir / "pdc_scanner.js"
    output_path = args.output.resolve() if args.output else (script_dir / "PDC_Bridge.amxd")

    if not js_path.is_file():
        print(f"ERROR: Missing scanner script: {js_path}", file=sys.stderr)
        return 1

    if args.regenerate_maxpat or not maxpat_path.is_file():
        patch_dict = build_maxpat_dict()
        maxpat_path.write_text(json.dumps(patch_dict, indent=4) + "\n", encoding="utf-8")
        print(f"[build_amxd] Generated {maxpat_path}")
    else:
        patch_dict = json.loads(maxpat_path.read_text(encoding="utf-8"))

    # 1. Validate .maxpat JSON structure, scripting names, and patchlines
    errors = validate_maxpat(patch_dict)
    if errors:
        print("ERROR: Max patcher validation failed:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print(
        f"[build_amxd] Validated {maxpat_path.name}: "
        f"{len(patch_dict['patcher']['boxes'])} boxes, "
        f"{len(patch_dict['patcher']['lines'])} patchlines, all scripting names valid."
    )

    # 2. Read pdc_scanner.js and check basic integrity
    js_bytes = js_path.read_bytes()
    js_text = js_bytes.decode("utf-8")
    for required_token in ("latency_in_ms", "Bridge_ID", "/pdc", "can_have_chains"):
        if required_token not in js_text:
            print(f"ERROR: pdc_scanner.js is missing expected token '{required_token}'.", file=sys.stderr)
            return 1

    # 3. Compile frozen binary PDC_Bridge.amxd
    patcher_bytes = (json.dumps(patch_dict, indent="\t") + "\n").encode("utf-8")
    amxd_bytes = pack_frozen_amxd(patcher_bytes=patcher_bytes, js_bytes=js_bytes)

    # 4. Round-trip verify binary container
    verify_frozen_amxd(amxd_bytes, expected_patcher=patcher_bytes, expected_js=js_bytes)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_bytes(amxd_bytes)
    print(
        f"[build_amxd] Built & verified {output_path} "
        f"({len(amxd_bytes)} bytes, frozen mx@c audio effect with embedded pdc_scanner.js)."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
