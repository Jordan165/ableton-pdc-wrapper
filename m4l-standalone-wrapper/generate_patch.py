#!/usr/bin/env python3
"""
generate_patch.py

Programmatically generates m4l-standalone-wrapper/PDC_Wrapper.maxpat using the
strict 360 x 169 px Ableton Live Device View pixel grid, completely decoupling
Max patcher layout from JS logic (src/pdc_scanner.js, src/pdc_mapper.js).
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

DEVICE_WIDTH = 360.0
DEVICE_HEIGHT = 169.0

DIAL_RECTS: list[list[float]] = [
    # Row 1 (y = 24)
    [166.0, 24.0, 44.0, 48.0],
    [214.0, 24.0, 44.0, 48.0],
    [262.0, 24.0, 44.0, 48.0],
    [310.0, 24.0, 44.0, 48.0],
    # Row 2 (y = 88)
    [166.0, 88.0, 44.0, 48.0],
    [214.0, 88.0, 44.0, 48.0],
    [262.0, 88.0, 44.0, 48.0],
    [310.0, 88.0, 44.0, 48.0],
]


def _rgba(hex_color: str, alpha: float = 1.0) -> list[float]:
    h = hex_color.lstrip("#")
    return [
        round(int(h[0:2], 16) / 255.0, 4),
        round(int(h[2:4], 16) / 255.0, 4),
        round(int(h[4:6], 16) / 255.0, 4),
        alpha,
    ]


def _newobj(
    box_id: str,
    text: str,
    numinlets: int,
    numoutlets: int,
    outlettype: list[str],
    rect: list[float],
    varname: str,
    extra: dict[str, Any] | None = None,
) -> dict[str, Any]:
    box: dict[str, Any] = {
        "id": box_id,
        "maxclass": "newobj",
        "numinlets": numinlets,
        "numoutlets": numoutlets,
        "outlettype": outlettype,
        "patching_rect": rect,
        "presentation": 0,
        "text": text,
        "varname": varname,
    }
    if extra:
        box.update(extra)
    return {"box": box}


def _message(
    box_id: str,
    text: str,
    rect: list[float],
    varname: str,
) -> dict[str, Any]:
    return {
        "box": {
            "id": box_id,
            "maxclass": "message",
            "numinlets": 2,
            "numoutlets": 1,
            "outlettype": [""],
            "patching_rect": rect,
            "presentation": 0,
            "text": text,
            "varname": varname,
        }
    }


def _line(src_id: str, src_out: int, dst_id: str, dst_in: int) -> dict[str, Any]:
    return {
        "patchline": {
            "source": [src_id, src_out],
            "destination": [dst_id, dst_in],
        }
    }


def build_standalone_maxpat() -> dict[str, Any]:
    """Constructs the complete PDC_Wrapper.maxpat patcher JSON dictionary."""
    boxes: list[dict[str, Any]] = []
    lines: list[dict[str, Any]] = []
    parameters_map: dict[str, list[Any]] = {}

    # =========================================================================
    # 1. Presentation UI Objects (Strict 360 x 169 px Grid, fontsize: 9.5)
    # =========================================================================

    # Plugin Name Label: [8, 8, 140, 18]
    boxes.append(
        {
            "box": {
                "fontface": 1,
                "fontname": "Ableton Sans Bold",
                "fontsize": 9.5,
                "id": "obj-ui-plugin-name",
                "maxclass": "live.comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 420.0, 140.0, 18.0],
                "presentation": 1,
                "presentation_rect": [8.0, 8.0, 140.0, 18.0],
                "text": "No Plugin Loaded",
                "textcolor": _rgba("#FFFFFF"),
                "textjustification": 0,
                "varname": "plugin_name_label",
            }
        }
    )

    # [Load] Button (live.text, mode 0): [8, 30, 66, 22]
    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#2D2F36"),
                "activebgoncolor": _rgba("#3F4450"),
                "activetextcolor": _rgba("#FFFFFF"),
                "activetextoncolor": _rgba("#FFFFFF"),
                "appearance": 1,
                "bgcolor": _rgba("#282A30"),
                "bordercolor": _rgba("#3E424D"),
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.5,
                "id": "obj-ui-load",
                "maxclass": "live.text",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "parameter_enable": 1,
                "patching_rect": [30.0, 450.0, 66.0, 22.0],
                "presentation": 1,
                "presentation_rect": [8.0, 30.0, 66.0, 22.0],
                "rounded": 3.0,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_enum": ["val1", "val2"],
                        "parameter_invisible": 2,
                        "parameter_longname": "Load Plugin",
                        "parameter_mmax": 1,
                        "parameter_shortname": "Load",
                        "parameter_type": 2,
                    }
                },
                "text": "Load",
                "texton": "Load",
                "varname": "load_btn",
            }
        }
    )
    parameters_map["obj-ui-load"] = ["Load Plugin", "Load", 0]

    # [Open UI] Button (live.text, mode 0): [82, 30, 66, 22]
    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#2D2F36"),
                "activebgoncolor": _rgba("#3F4450"),
                "activetextcolor": _rgba("#FFFFFF"),
                "activetextoncolor": _rgba("#FFFFFF"),
                "appearance": 1,
                "bgcolor": _rgba("#282A30"),
                "bordercolor": _rgba("#3E424D"),
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.5,
                "id": "obj-ui-open",
                "maxclass": "live.text",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "parameter_enable": 1,
                "patching_rect": [104.0, 450.0, 66.0, 22.0],
                "presentation": 1,
                "presentation_rect": [82.0, 30.0, 66.0, 22.0],
                "rounded": 3.0,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_enum": ["val1", "val2"],
                        "parameter_invisible": 2,
                        "parameter_longname": "Open Plugin UI",
                        "parameter_mmax": 1,
                        "parameter_shortname": "Open UI",
                        "parameter_type": 2,
                    }
                },
                "text": "Open UI",
                "texton": "Open UI",
                "varname": "open_ui_btn",
            }
        }
    )
    parameters_map["obj-ui-open"] = ["Open Plugin UI", "Open UI", 0]

    # PDC Status Readout (live.comment, green #4ADE80): [12, 64, 132, 16]
    boxes.append(
        {
            "box": {
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.5,
                "id": "obj-ui-pdc-label",
                "maxclass": "live.comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 484.0, 132.0, 16.0],
                "presentation": 1,
                "presentation_rect": [12.0, 64.0, 132.0, 16.0],
                "text": "\u25CF PDC: -0.0 ms",
                "textcolor": _rgba("#4ADE80"),
                "textjustification": 0,
                "varname": "pdc_status_label",
            }
        }
    )

    # PDC Status Background (panel, #141414, rounded 3): [8, 60, 140, 24]
    boxes.append(
        {
            "box": {
                "angle": 270.0,
                "bgcolor": _rgba("#141414"),
                "border": 1,
                "bordercolor": _rgba("#2A2A2A"),
                "fontsize": 9.5,
                "id": "obj-ui-pdc-bg",
                "maxclass": "panel",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 506.0, 140.0, 24.0],
                "presentation": 1,
                "presentation_rect": [8.0, 60.0, 140.0, 24.0],
                "proportion": 0.5,
                "rounded": 3,
                "varname": "pdc_status_bg",
            }
        }
    )

    # [Map] Toggle (live.text, mode 1, active bg amber #F59E0B): [8, 92, 88, 24]
    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#282A30"),
                "activebgoncolor": _rgba("#F59E0B"),
                "activetextcolor": _rgba("#E5E7EB"),
                "activetextoncolor": _rgba("#141414"),
                "appearance": 1,
                "bgcolor": _rgba("#282A30"),
                "bgoncolor": _rgba("#F59E0B"),
                "bordercolor": _rgba("#3E424D"),
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.5,
                "id": "obj-ui-map",
                "maxclass": "live.text",
                "mode": 1,
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "parameter_enable": 1,
                "patching_rect": [30.0, 540.0, 88.0, 24.0],
                "presentation": 1,
                "presentation_rect": [8.0, 92.0, 88.0, 24.0],
                "rounded": 3.0,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_enum": ["Map", "Mapping"],
                        "parameter_invisible": 2,
                        "parameter_longname": "Map Mode",
                        "parameter_mmax": 1,
                        "parameter_shortname": "Map",
                        "parameter_type": 2,
                    }
                },
                "text": "Map",
                "texton": "Mapping",
                "varname": "map_toggle_btn",
            }
        }
    )
    parameters_map["obj-ui-map"] = ["Map Mode", "Map", 0]

    # [Clear] Button (live.text, mode 0): [102, 92, 46, 24]
    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#2D2F36"),
                "activebgoncolor": _rgba("#EF4444"),
                "activetextcolor": _rgba("#E5E7EB"),
                "activetextoncolor": _rgba("#FFFFFF"),
                "appearance": 1,
                "bgcolor": _rgba("#282A30"),
                "bordercolor": _rgba("#3E424D"),
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.5,
                "id": "obj-ui-clear",
                "maxclass": "live.text",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "parameter_enable": 1,
                "patching_rect": [126.0, 540.0, 46.0, 24.0],
                "presentation": 1,
                "presentation_rect": [102.0, 92.0, 46.0, 24.0],
                "rounded": 3.0,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_enum": ["val1", "val2"],
                        "parameter_invisible": 2,
                        "parameter_longname": "Clear Maps",
                        "parameter_mmax": 1,
                        "parameter_shortname": "Clear",
                        "parameter_type": 2,
                    }
                },
                "text": "Clear",
                "texton": "Clear",
                "varname": "clear_maps_btn",
            }
        }
    )
    parameters_map["obj-ui-clear"] = ["Clear Maps", "Clear", 0]

    # Status Hint (live.comment, muted grey #888888): [8, 124, 140, 18]
    boxes.append(
        {
            "box": {
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.5,
                "id": "obj-ui-hint",
                "maxclass": "live.comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 574.0, 140.0, 18.0],
                "presentation": 1,
                "presentation_rect": [8.0, 124.0, 140.0, 18.0],
                "text": "Ready",
                "textcolor": _rgba("#888888"),
                "textjustification": 0,
                "varname": "status_hint",
            }
        }
    )

    # Vertical Divider Line (panel, #333333): [156, 8, 1, 153]
    boxes.append(
        {
            "box": {
                "angle": 270.0,
                "bgcolor": _rgba("#333333"),
                "border": 0,
                "fontsize": 9.5,
                "id": "obj-ui-divider",
                "maxclass": "panel",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [190.0, 420.0, 1.0, 153.0],
                "presentation": 1,
                "presentation_rect": [156.0, 8.0, 1.0, 153.0],
                "proportion": 0.5,
                "rounded": 0,
                "varname": "vertical_divider",
            }
        }
    )

    # Right Section Header Label ("MAPPED PARAMETERS"): [166, 6, 186, 14]
    boxes.append(
        {
            "box": {
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.5,
                "id": "obj-ui-mapped-header",
                "maxclass": "live.comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [210.0, 420.0, 186.0, 14.0],
                "presentation": 1,
                "presentation_rect": [166.0, 6.0, 186.0, 14.0],
                "text": "MAPPED PARAMETERS",
                "textcolor": _rgba("#888888"),
                "textjustification": 0,
                "varname": "mapped_header_label",
            }
        }
    )

    # 8x live.dial (Map 1 .. Map 8), 44 x 48 px each
    for idx, rect in enumerate(DIAL_RECTS):
        slot_num = idx + 1
        dial_id = f"obj-ui-dial-{slot_num}"
        label = f"Map {slot_num}"
        boxes.append(
            {
                "box": {
                    "appearance": 0,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": dial_id,
                    "maxclass": "live.dial",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": ["", "float"],
                    "parameter_enable": 1,
                    "patching_rect": [210.0 + idx * 54.0, 450.0, 44.0, 48.0],
                    "presentation": 1,
                    "presentation_rect": rect,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [0.0],
                            "parameter_initial_enable": 1,
                            "parameter_longname": label,
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": label,
                            "parameter_type": 0,
                            "parameter_unitstyle": 1,
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "varname": f"map_dial_{slot_num}",
                }
            }
        )
        parameters_map[dial_id] = [label, label, 0]

    # Background Panel (placed last with background: 1): [0, 0, 360, 169]
    boxes.append(
        {
            "box": {
                "angle": 270.0,
                "background": 1,
                "bgcolor": _rgba("#1E1E1E"),
                "border": 1,
                "bordercolor": _rgba("#333333"),
                "fontsize": 9.5,
                "id": "obj-ui-bg",
                "maxclass": "panel",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [15.0, 410.0, 360.0, 169.0],
                "presentation": 1,
                "presentation_rect": [0.0, 0.0, DEVICE_WIDTH, DEVICE_HEIGHT],
                "proportion": 0.5,
                "rounded": 0,
                "varname": "bg_panel",
            }
        }
    )

    # =========================================================================
    # 2. Non-UI Audio, Transport, Hosting, and JS Engine Objects (presentation: 0)
    # =========================================================================

    # Audio I/O + Hosted Plugin (vst~)
    boxes.append(_newobj("obj-audio-in", "plugin~", 2, 2, ["signal", "signal"], [30.0, 20.0, 55.0, 22.0], "audio_in"))
    boxes.append(
        _newobj(
            "obj-vst",
            "vst~ 2 2 @autosave 1 @transport #0_pdc_transport",
            2,
            8,
            ["signal", "signal", "", "", "", "", "", ""],
            [30.0, 170.0, 275.0, 22.0],
            "vst_host",
        )
    )
    boxes.append(_newobj("obj-audio-out", "plugout~", 2, 2, ["signal", "signal"], [30.0, 230.0, 55.0, 22.0], "audio_out"))

    # Live lifecycle & dynamic latency reporting
    boxes.append(_newobj("obj-thisdevice", "live.thisdevice", 1, 2, ["bang", "bang"], [150.0, 20.0, 90.0, 22.0], "live_thisdevice"))
    boxes.append(_message("obj-msg-init", "init", [150.0, 55.0, 35.0, 22.0], "msg_init"))
    boxes.append(_newobj("obj-defer-lat", "deferlow", 1, 1, [""], [150.0, 280.0, 60.0, 22.0], "defer_latency"))

    # Host Transport (plugsync~) + Local Named Shifted Transport
    boxes.append(
        _newobj(
            "obj-plugsync",
            "plugsync~",
            1,
            9,
            ["int", "int", "int", "float", "list", "float", "float", "int", "int"],
            [360.0, 20.0, 120.0, 22.0],
            "host_plugsync",
        )
    )
    boxes.append(_newobj("obj-prep-state", "prepend host_state", 1, 1, [""], [360.0, 60.0, 110.0, 22.0], "prep_host_state"))
    boxes.append(_newobj("obj-prep-timesig", "prepend host_timesig", 1, 1, [""], [480.0, 60.0, 120.0, 22.0], "prep_host_timesig"))
    boxes.append(_newobj("obj-prep-ticks", "prepend host_ticks", 1, 1, [""], [610.0, 60.0, 108.0, 22.0], "prep_host_ticks"))
    boxes.append(
        _newobj(
            "obj-transport",
            "transport @name #0_pdc_transport",
            2,
            9,
            ["int", "int", "float", "float", "float", "", "int", "int", ""],
            [360.0, 230.0, 195.0, 22.0],
            "local_pdc_transport",
        )
    )

    # Decoupled JS Engine #1: LOM Latency Scanner & Shifted Transport Controller
    boxes.append(
        _newobj(
            "obj-js-scanner",
            "js pdc_scanner.js",
            1,
            4,
            ["", "", "", ""],
            [360.0, 130.0, 125.0, 22.0],
            "pdc_scanner_js",
            extra={
                "saved_object_attributes": {
                    "filename": "pdc_scanner.js",
                    "parameter_enable": 0,
                }
            },
        )
    )

    # Decoupled JS Engine #2: 8-Slot Configure-Style Parameter Mapper
    boxes.append(
        _newobj(
            "obj-js-mapper",
            "js pdc_mapper.js",
            1,
            4,
            ["", "", "", ""],
            [620.0, 260.0, 125.0, 22.0],
            "pdc_mapper_js",
            extra={
                "saved_object_attributes": {
                    "filename": "pdc_mapper.js",
                    "parameter_enable": 0,
                }
            },
        )
    )

    # Persistent pattr binding for 8 slot mappings across Live Set & .adv saves
    boxes.append(
        _newobj(
            "obj-pattr-map",
            "pattr map_state @bindto pdc_mapper_js",
            1,
            3,
            ["", "", ""],
            [770.0, 260.0, 200.0, 22.0],
            "pattr_map_state",
        )
    )

    # UI Action Messages & Routing Helpers
    boxes.append(_message("obj-msg-plug", "plug", [30.0, 110.0, 38.0, 22.0], "msg_plug"))
    boxes.append(_message("obj-msg-toggle-ui", "toggle_ui", [530.0, 180.0, 62.0, 22.0], "msg_toggle_ui"))
    boxes.append(_newobj("obj-prep-map-mode", "prepend set_map_mode", 1, 1, [""], [600.0, 180.0, 125.0, 22.0], "prep_map_mode"))
    boxes.append(_message("obj-msg-clear", "clear_maps", [735.0, 180.0, 74.0, 22.0], "msg_clear_maps"))

    # vst~ Outlet Routing (params, latency -10, param changes, plug loaded)
    boxes.append(_newobj("obj-prep-pname", "prepend param_name", 1, 1, [""], [220.0, 230.0, 120.0, 22.0], "prep_param_name"))
    boxes.append(_newobj("obj-route-lat", "route -10", 1, 2, ["", ""], [220.0, 270.0, 65.0, 22.0], "route_latency"))
    boxes.append(_newobj("obj-prep-hlat", "prepend hosted_latency", 1, 1, [""], [220.0, 310.0, 132.0, 22.0], "prep_hosted_latency"))
    boxes.append(_newobj("obj-prep-vparam", "prepend vst_param", 1, 1, [""], [365.0, 310.0, 112.0, 22.0], "prep_vst_param"))
    boxes.append(_newobj("obj-route-plug", "route plug", 1, 2, ["", ""], [490.0, 270.0, 68.0, 22.0], "route_plug_dump"))
    boxes.append(_newobj("obj-prep-plugged", "prepend plug_loaded", 1, 1, [""], [490.0, 310.0, 118.0, 22.0], "prep_plug_loaded"))

    # 8x Dial Prepend Routers (dial 0 .. dial 7 -> pdc_mapper.js)
    for idx in range(8):
        slot_num = idx + 1
        prep_id = f"obj-prep-dial-{slot_num}"
        boxes.append(
            _newobj(
                prep_id,
                f"prepend dial {idx}",
                1,
                1,
                [""],
                [210.0 + idx * 92.0, 360.0, 86.0, 22.0],
                f"prep_dial_{slot_num}",
            )
        )

    # =========================================================================
    # 3. Patchlines
    # =========================================================================

    # Stereo audio flow: plugin~ -> vst~ -> plugout~
    lines.append(_line("obj-audio-in", 0, "obj-vst", 0))
    lines.append(_line("obj-audio-in", 1, "obj-vst", 1))
    lines.append(_line("obj-vst", 0, "obj-audio-out", 0))
    lines.append(_line("obj-vst", 1, "obj-audio-out", 1))

    # live.thisdevice init -> both JS scripts
    lines.append(_line("obj-thisdevice", 0, "obj-msg-init", 0))
    lines.append(_line("obj-msg-init", 0, "obj-js-scanner", 0))
    lines.append(_line("obj-msg-init", 0, "obj-js-mapper", 0))

    # plugsync~ -> pdc_scanner.js
    lines.append(_line("obj-plugsync", 0, "obj-prep-state", 0))
    lines.append(_line("obj-plugsync", 4, "obj-prep-timesig", 0))
    lines.append(_line("obj-plugsync", 6, "obj-prep-ticks", 0))
    lines.append(_line("obj-prep-state", 0, "obj-js-scanner", 0))
    lines.append(_line("obj-prep-timesig", 0, "obj-js-scanner", 0))
    lines.append(_line("obj-prep-ticks", 0, "obj-js-scanner", 0))

    # pdc_scanner.js -> local #0_pdc_transport, PDC UI label, and live.thisdevice latency
    lines.append(_line("obj-js-scanner", 0, "obj-transport", 0))
    lines.append(_line("obj-js-scanner", 1, "obj-transport", 1))
    lines.append(_line("obj-js-scanner", 2, "obj-ui-pdc-label", 0))
    lines.append(_line("obj-js-scanner", 3, "obj-defer-lat", 0))
    lines.append(_line("obj-defer-lat", 0, "obj-thisdevice", 0))

    # UI Buttons -> vst~ & pdc_mapper.js
    lines.append(_line("obj-ui-load", 0, "obj-msg-plug", 0))
    lines.append(_line("obj-msg-plug", 0, "obj-vst", 0))
    lines.append(_line("obj-ui-open", 0, "obj-msg-toggle-ui", 0))
    lines.append(_line("obj-msg-toggle-ui", 0, "obj-js-mapper", 0))
    lines.append(_line("obj-ui-map", 0, "obj-prep-map-mode", 0))
    lines.append(_line("obj-prep-map-mode", 0, "obj-js-mapper", 0))
    lines.append(_line("obj-ui-clear", 0, "obj-msg-clear", 0))
    lines.append(_line("obj-msg-clear", 0, "obj-js-mapper", 0))

    # vst~ outlets -> pdc_mapper.js & pdc_scanner.js
    lines.append(_line("obj-vst", 2, "obj-prep-pname", 0))
    lines.append(_line("obj-prep-pname", 0, "obj-js-mapper", 0))

    lines.append(_line("obj-vst", 3, "obj-route-lat", 0))
    lines.append(_line("obj-route-lat", 0, "obj-prep-hlat", 0))
    lines.append(_line("obj-prep-hlat", 0, "obj-js-scanner", 0))
    lines.append(_line("obj-route-lat", 1, "obj-prep-vparam", 0))
    lines.append(_line("obj-prep-vparam", 0, "obj-js-mapper", 0))

    lines.append(_line("obj-vst", 7, "obj-route-plug", 0))
    lines.append(_line("obj-route-plug", 0, "obj-prep-plugged", 0))
    lines.append(_line("obj-prep-plugged", 0, "obj-js-mapper", 0))

    # pdc_mapper.js -> vst~ & UI labels
    lines.append(_line("obj-js-mapper", 0, "obj-vst", 0))
    lines.append(_line("obj-js-mapper", 1, "obj-ui-hint", 0))
    lines.append(_line("obj-js-mapper", 2, "obj-ui-plugin-name", 0))
    lines.append(_line("obj-js-mapper", 3, "obj-vst", 0))

    # 8x live.dial -> prepend dial <0..7> -> pdc_mapper.js
    for idx in range(8):
        slot_num = idx + 1
        lines.append(_line(f"obj-ui-dial-{slot_num}", 0, f"obj-prep-dial-{slot_num}", 0))
        lines.append(_line(f"obj-prep-dial-{slot_num}", 0, "obj-js-mapper", 0))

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
            "rect": [0, 0, int(DEVICE_WIDTH), int(DEVICE_HEIGHT)],
            "bglocked": 0,
            "openinpresentation": 1,
            "default_fontsize": 9.5,
            "default_fontface": 0,
            "default_fontname": "Ableton Sans Medium",
            "gridonopen": 1,
            "gridsize": [8.0, 8.0],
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
            "description": "Standalone Max for Live PDC Wrapper with self-contained LOM latency scanning, shifted transport, and 8-slot parameter mapping.",
            "digest": "Standalone Ableton PDC Wrapper",
            "tags": "pdc latency wrapper vst3 au ableton",
            "style": "",
            "subpatcher_template": "",
            "assistshowspatchername": 0,
            "boxes": boxes,
            "lines": lines,
            "parameters": parameters_map,
            "dependency_cache": [
                {
                    "name": "pdc_scanner.js",
                    "bootpath": ".",
                    "type": "TEXT",
                    "implicit": 1,
                },
                {
                    "name": "pdc_mapper.js",
                    "bootpath": ".",
                    "type": "TEXT",
                    "implicit": 1,
                },
            ],
            "autosave": 0,
        }
    }


def write_maxpat(output_path: Path) -> dict[str, Any]:
    patch_dict = build_standalone_maxpat()
    output_path.write_text(json.dumps(patch_dict, indent=4) + "\n", encoding="utf-8")
    return patch_dict


if __name__ == "__main__":
    out = Path(__file__).resolve().parent / "PDC_Wrapper.maxpat"
    write_maxpat(out)
    print(f"[generate_patch] Wrote {out}")
