#!/usr/bin/env python3
"""
generate_patch.py

Programmatically generates m4l-standalone-wrapper/PDC_Wrapper.maxpat using:
  - Solid Ableton Live buttons (`live.text` with `appearance: 0`)
  - Plugin dropdown (`umenu` + rescan button) & dedicated `dropfile` zone
  - 24 true horizontal `live.slider` faders (`orientation: 1`, `110 x 27 px`,
    5 rows per column across up to 5 dynamic columns: 156/298/430/562/694/826px)
  - Direct `Open UI` -> `open` -> `deferlow` -> `vst~` for instant window opening
  - `change` / `zl.change` / `speedlim` throttling on `plugsync~` & `vst~` feedback
    so Max's main UI thread stays completely free and responsive for hosted plugin GUIs.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

INITIAL_DEVICE_WIDTH = 156.0
MAX_DEVICE_WIDTH = 826.0
DEVICE_HEIGHT = 169.0

NUM_SLOTS = 24
ROWS_PER_COL = 5
ROW_Y_POSITIONS: list[float] = [8.0, 39.0, 70.0, 101.0, 132.0]
COL_SLIDER_X: list[float] = [164.0, 296.0, 428.0, 560.0, 692.0]
COL_DEL_X: list[float] = [276.0, 408.0, 540.0, 672.0, 804.0]

SLIDER_W = 110.0
SLIDER_H = 27.0
DEL_W = 14.0
DEL_H = 16.0
DEL_Y_OFFSET = 6.0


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
    # 1. Left Column UI Controls (x = 8 to 148, exact 156x169 dark Ableton look)
    # =========================================================================

    # Row 1 (y=4..19): Plugin Name Label [8, 4, 120, 15] + ★ Favorite Toggle [132, 4, 16, 15]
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
                "patching_rect": [30.0, 420.0, 120.0, 15.0],
                "presentation": 1,
                "presentation_rect": [8.0, 4.0, 120.0, 15.0],
                "text": "No Plugin Loaded",
                "textcolor": _rgba("#FFFFFF"),
                "textjustification": 0,
                "varname": "plugin_name_label",
            }
        }
    )

    # ★ Favorite Toggle (live.text, mode 1, appearance 0 = solid button): [132, 4, 16, 15]
    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#282A30"),
                "activebgoncolor": _rgba("#F59E0B"),
                "activetextcolor": _rgba("#9CA3AF"),
                "activetextoncolor": _rgba("#141414"),
                "appearance": 0,
                "bgcolor": _rgba("#282A30"),
                "bgoncolor": _rgba("#F59E0B"),
                "bordercolor": _rgba("#3E424D"),
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.0,
                "id": "obj-ui-fav",
                "maxclass": "live.text",
                "mode": 1,
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "parameter_enable": 1,
                "patching_rect": [156.0, 420.0, 16.0, 15.0],
                "presentation": 1,
                "presentation_rect": [132.0, 4.0, 16.0, 15.0],
                "rounded": 2.0,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_enum": ["Off", "Fav"],
                        "parameter_invisible": 2,
                        "parameter_longname": "Favorite Plugin",
                        "parameter_mmax": 1,
                        "parameter_shortname": "Fav",
                        "parameter_type": 2,
                    }
                },
                "text": "\u2605",
                "texton": "\u2605",
                "varname": "fav_btn",
            }
        }
    )
    parameters_map["obj-ui-fav"] = ["Favorite Plugin", "Fav", 0]

    # Row 2 (y=22..38): Live Search [8, 22, 90, 16] + Format Filter [100, 22, 32, 16] + Clear Search × [134, 22, 14, 16]
    # Placeholder sits visually on top of textedit and is click-through (ignoreclick: 1)
    boxes.append(
        {
            "box": {
                "fontname": "Ableton Sans Medium",
                "fontsize": 8.5,
                "id": "obj-ui-search-ph",
                "ignoreclick": 1,
                "maxclass": "live.comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 440.0, 84.0, 14.0],
                "presentation": 1,
                "presentation_rect": [11.0, 23.0, 84.0, 14.0],
                "text": "Search...",
                "textcolor": _rgba("#6B7280"),
                "textjustification": 0,
                "varname": "search_placeholder",
            }
        }
    )
    boxes.append(
        {
            "box": {
                "autoscroll": 1,
                "bangmode": 0,
                "bgcolor": _rgba("#141414"),
                "border": 1.0,
                "bordercolor": _rgba("#333640"),
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.0,
                "id": "obj-ui-search",
                "keymode": 1,
                "lines": 1,
                "maxclass": "textedit",
                "nosymquotes": 1,
                "numinlets": 1,
                "numoutlets": 4,
                "outlettype": ["", "int", "", ""],
                "outputmode": 1,
                "parameter_enable": 0,
                "patching_rect": [30.0, 456.0, 90.0, 16.0],
                "presentation": 1,
                "presentation_rect": [8.0, 22.0, 90.0, 16.0],
                "rounded": 3.0,
                "tabmode": 0,
                "textcolor": _rgba("#E5E7EB"),
                "varname": "plugin_search",
                "wordwrap": 0,
            }
        }
    )

    # Format Filter Cycle Button (All / VST3 / AU / VST): [100, 22, 32, 16]
    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#2D2F36"),
                "activebgoncolor": _rgba("#3F4450"),
                "activetextcolor": _rgba("#E5E7EB"),
                "activetextoncolor": _rgba("#F59E0B"),
                "appearance": 0,
                "bgcolor": _rgba("#282A30"),
                "bordercolor": _rgba("#3E424D"),
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 8.5,
                "id": "obj-ui-format",
                "maxclass": "live.text",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "parameter_enable": 1,
                "patching_rect": [126.0, 456.0, 32.0, 16.0],
                "presentation": 1,
                "presentation_rect": [100.0, 22.0, 32.0, 16.0],
                "rounded": 2.0,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_enum": ["val1", "val2"],
                        "parameter_invisible": 2,
                        "parameter_longname": "Format Filter",
                        "parameter_mmax": 1,
                        "parameter_shortname": "Fmt",
                        "parameter_type": 2,
                    }
                },
                "text": "All",
                "texton": "All",
                "varname": "format_filter_btn",
            }
        }
    )
    parameters_map["obj-ui-format"] = ["Format Filter", "Fmt", 0]

    # Clear Search Button (×): [134, 22, 14, 16]
    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#2D2F36"),
                "activebgoncolor": _rgba("#3F4450"),
                "activetextcolor": _rgba("#9CA3AF"),
                "activetextoncolor": _rgba("#FFFFFF"),
                "appearance": 0,
                "bgcolor": _rgba("#282A30"),
                "bordercolor": _rgba("#3E424D"),
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.0,
                "id": "obj-ui-search-clear",
                "maxclass": "live.text",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "parameter_enable": 1,
                "patching_rect": [162.0, 456.0, 14.0, 16.0],
                "presentation": 1,
                "presentation_rect": [134.0, 22.0, 14.0, 16.0],
                "rounded": 2.0,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_enum": ["val1", "val2"],
                        "parameter_invisible": 2,
                        "parameter_longname": "Clear Search",
                        "parameter_mmax": 1,
                        "parameter_shortname": "ClrS",
                        "parameter_type": 2,
                    }
                },
                "text": "\u00d7",
                "texton": "\u00d7",
                "varname": "clear_search_btn",
            }
        }
    )
    parameters_map["obj-ui-search-clear"] = ["Clear Search", "ClrS", 0]

    # Row 3 (y=41..59): Plugin Dropdown [8, 41, 118, 18] + Rescan ↻ [128, 41, 20, 18]
    boxes.append(
        {
            "box": {
                "applycolors": 1,
                "arrow": 1,
                "bgfillcolor": {
                    "angle": 270.0,
                    "color": _rgba("#141414"),
                    "color1": _rgba("#141414"),
                    "color2": _rgba("#141414"),
                    "proportion": 0.5,
                    "type": "color",
                },
                "color": _rgba("#F59E0B"),
                "elementcolor": _rgba("#2A2C33"),
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.0,
                "id": "obj-ui-dropdown",
                "items": ["Select Plugin..."],
                "maxclass": "umenu",
                "numinlets": 1,
                "numoutlets": 3,
                "outlettype": ["int", "", ""],
                "parameter_enable": 0,
                "patching_rect": [30.0, 478.0, 118.0, 18.0],
                "presentation": 1,
                "presentation_rect": [8.0, 41.0, 118.0, 18.0],
                "textcolor": _rgba("#E5E7EB"),
                "varname": "plugin_dropdown",
            }
        }
    )

    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#2D2F36"),
                "activebgoncolor": _rgba("#F59E0B"),
                "activetextcolor": _rgba("#E5E7EB"),
                "activetextoncolor": _rgba("#141414"),
                "appearance": 0,
                "bgcolor": _rgba("#282A30"),
                "bordercolor": _rgba("#3E424D"),
                "fontface": 1,
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.5,
                "id": "obj-ui-scan",
                "maxclass": "live.text",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "parameter_enable": 1,
                "patching_rect": [154.0, 478.0, 20.0, 18.0],
                "presentation": 1,
                "presentation_rect": [128.0, 41.0, 20.0, 18.0],
                "rounded": 3.0,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_enum": ["val1", "val2"],
                        "parameter_invisible": 2,
                        "parameter_longname": "Rescan Plugins",
                        "parameter_mmax": 1,
                        "parameter_shortname": "Scan",
                        "parameter_type": 2,
                    }
                },
                "text": "\u21bb",
                "texton": "\u21bb",
                "varname": "scan_plugins_btn",
            }
        }
    )
    parameters_map["obj-ui-scan"] = ["Rescan Plugins", "Scan", 0]

    # Row 4 (y=62..80): [Load] [8, 62, 66, 18] + [Open UI] [82, 62, 66, 18]
    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#2D2F36"),
                "activebgoncolor": _rgba("#3F4450"),
                "activetextcolor": _rgba("#FFFFFF"),
                "activetextoncolor": _rgba("#FFFFFF"),
                "appearance": 0,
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
                "patching_rect": [30.0, 502.0, 66.0, 18.0],
                "presentation": 1,
                "presentation_rect": [8.0, 62.0, 66.0, 18.0],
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

    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#2D2F36"),
                "activebgoncolor": _rgba("#3F4450"),
                "activetextcolor": _rgba("#FFFFFF"),
                "activetextoncolor": _rgba("#FFFFFF"),
                "appearance": 0,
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
                "patching_rect": [104.0, 502.0, 66.0, 18.0],
                "presentation": 1,
                "presentation_rect": [82.0, 62.0, 66.0, 18.0],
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

    # Row 5 (y=83..102): PDC Status Readout [12, 85, 132, 15] on Dark Panel [8, 83, 140, 19]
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
                "patching_rect": [30.0, 526.0, 132.0, 15.0],
                "presentation": 1,
                "presentation_rect": [12.0, 85.0, 132.0, 15.0],
                "text": "\u25CF PDC: -0.0 ms",
                "textcolor": _rgba("#4ADE80"),
                "textjustification": 0,
                "varname": "pdc_status_label",
            }
        }
    )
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
                "patching_rect": [30.0, 546.0, 140.0, 19.0],
                "presentation": 1,
                "presentation_rect": [8.0, 83.0, 140.0, 19.0],
                "proportion": 0.5,
                "rounded": 3,
                "varname": "pdc_status_bg",
            }
        }
    )

    # Row 6 (y=105..124): [Map] Toggle [8, 105, 88, 19] + [Clear] [102, 105, 46, 19]
    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#282A30"),
                "activebgoncolor": _rgba("#F59E0B"),
                "activetextcolor": _rgba("#E5E7EB"),
                "activetextoncolor": _rgba("#141414"),
                "appearance": 0,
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
                "patching_rect": [30.0, 570.0, 88.0, 19.0],
                "presentation": 1,
                "presentation_rect": [8.0, 105.0, 88.0, 19.0],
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

    boxes.append(
        {
            "box": {
                "activebgcolor": _rgba("#2D2F36"),
                "activebgoncolor": _rgba("#EF4444"),
                "activetextcolor": _rgba("#E5E7EB"),
                "activetextoncolor": _rgba("#FFFFFF"),
                "appearance": 0,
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
                "patching_rect": [126.0, 570.0, 46.0, 19.0],
                "presentation": 1,
                "presentation_rect": [102.0, 105.0, 46.0, 19.0],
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

    # Row 7 (y=127..146): Dedicated Drag-and-Drop Zone [8, 127, 140, 19]
    boxes.append(
        {
            "box": {
                "border": 1.0,
                "bordercolor": _rgba("#F59E0B", 0.55),
                "folderslash": 0,
                "fontsize": 9.0,
                "id": "obj-ui-dropzone",
                "maxclass": "dropfile",
                "numinlets": 1,
                "numoutlets": 2,
                "outlettype": ["", ""],
                "patching_rect": [30.0, 594.0, 140.0, 19.0],
                "presentation": 1,
                "presentation_rect": [8.0, 127.0, 140.0, 19.0],
                "rounded": 3.0,
                "types": [],
                "varname": "plugin_dropzone",
            }
        }
    )
    boxes.append(
        {
            "box": {
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.0,
                "id": "obj-ui-drop-label",
                "ignoreclick": 1,
                "maxclass": "live.comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 616.0, 132.0, 15.0],
                "presentation": 1,
                "presentation_rect": [12.0, 129.0, 132.0, 15.0],
                "text": "Drop .vst3 / .component",
                "textcolor": _rgba("#9CA3AF"),
                "textjustification": 1,
                "varname": "dropzone_label",
            }
        }
    )
    boxes.append(
        {
            "box": {
                "angle": 270.0,
                "bgcolor": _rgba("#141414"),
                "border": 1,
                "bordercolor": _rgba("#333640"),
                "fontsize": 9.0,
                "id": "obj-ui-drop-bg",
                "ignoreclick": 1,
                "maxclass": "panel",
                "mode": 0,
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 634.0, 140.0, 19.0],
                "presentation": 1,
                "presentation_rect": [8.0, 127.0, 140.0, 19.0],
                "proportion": 0.5,
                "rounded": 3,
                "varname": "dropzone_bg",
            }
        }
    )

    # Row 8 (y=149..163): Status Hint [8, 149, 140, 14]
    boxes.append(
        {
            "box": {
                "fontname": "Ableton Sans Medium",
                "fontsize": 9.0,
                "id": "obj-ui-hint",
                "maxclass": "live.comment",
                "numinlets": 1,
                "numoutlets": 0,
                "patching_rect": [30.0, 656.0, 140.0, 14.0],
                "presentation": 1,
                "presentation_rect": [8.0, 149.0, 140.0, 14.0],
                "text": "Ready",
                "textcolor": _rgba("#888888"),
                "textjustification": 0,
                "varname": "status_hint",
            }
        }
    )

    # Vertical Divider Line (panel, #333333, starts hidden): [156, 8, 1, 153]
    boxes.append(
        {
            "box": {
                "angle": 270.0,
                "bgcolor": _rgba("#333333"),
                "border": 0,
                "fontsize": 9.5,
                "hidden": 1,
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

    # =========================================================================
    # 2. 24 TRUE Horizontal live.slider Faders (`orientation: 1`, 110 x 27 px)
    #    + 24 Matching Solid `×` Delete Buttons (`appearance: 0`, 14 x 16 px)
    #    (5 rows per column across up to 5 columns; all start hidden: 1)
    # =========================================================================

    for idx in range(NUM_SLOTS):
        slot_num = idx + 1
        col = idx // ROWS_PER_COL
        row = idx % ROWS_PER_COL
        y = ROW_Y_POSITIONS[row]
        slider_x = COL_SLIDER_X[col]
        del_x = COL_DEL_X[col]

        slider_id = f"obj-ui-slider-{slot_num}"
        del_id = f"obj-ui-del-{slot_num}"
        label = f"Map {slot_num}"

        boxes.append(
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": slider_id,
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,  # 1 = Horizontal in Max for Live!
                    "outlettype": ["", "float"],
                    "parameter_enable": 1,
                    "patching_rect": [210.0 + col * 200.0, 420.0 + row * 34.0, SLIDER_W, SLIDER_H],
                    "presentation": 1,
                    "presentation_rect": [slider_x, y, SLIDER_W, SLIDER_H],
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
                    "slidercolor": _rgba("#F59E0B"),
                    "textcolor": _rgba("#E5E7EB"),
                    "trioncolor": _rgba("#F59E0B"),
                    "varname": f"map_slider_{slot_num}",
                }
            }
        )
        parameters_map[slider_id] = [label, label, 0]

        boxes.append(
            {
                "box": {
                    "activebgcolor": _rgba("#2A2C33"),
                    "activebgoncolor": _rgba("#EF4444"),
                    "activetextcolor": _rgba("#D1D5DB"),
                    "activetextoncolor": _rgba("#FFFFFF"),
                    "appearance": 0,  # 0 = Solid Button
                    "bgcolor": _rgba("#26282E"),
                    "bordercolor": _rgba("#3A3D47"),
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": del_id,
                    "maxclass": "live.text",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": ["", ""],
                    "parameter_enable": 1,
                    "patching_rect": [326.0 + col * 200.0, 420.0 + row * 34.0, DEL_W, DEL_H],
                    "presentation": 1,
                    "presentation_rect": [del_x, y + DEL_Y_OFFSET, DEL_W, DEL_H],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": ["val1", "val2"],
                            "parameter_invisible": 2,
                            "parameter_longname": f"Delete Map {slot_num}",
                            "parameter_mmax": 1,
                            "parameter_shortname": f"Del {slot_num}",
                            "parameter_type": 2,
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": f"map_del_{slot_num}",
                }
            }
        )
        parameters_map[del_id] = [f"Delete Map {slot_num}", f"Del {slot_num}", 0]

    # Background Panel (initial width 156px; resized dynamically by pdc_mapper.js)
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
                "patching_rect": [15.0, 410.0, INITIAL_DEVICE_WIDTH, DEVICE_HEIGHT],
                "presentation": 1,
                "presentation_rect": [0.0, 0.0, INITIAL_DEVICE_WIDTH, DEVICE_HEIGHT],
                "proportion": 0.5,
                "rounded": 0,
                "varname": "bg_panel",
            }
        }
    )

    # =========================================================================
    # 3. Non-UI Audio, Transport, Hosting, Throttling, & JS Engines (presentation: 0)
    # =========================================================================

    boxes.append(_newobj("obj-audio-in", "plugin~", 2, 2, ["signal", "signal"], [30.0, 20.0, 55.0, 22.0], "audio_in"))
    boxes.append(
        _newobj(
            "obj-vst",
            "vst~ 2 2 @autosave 1 @floateditorwindow 1 @transport ---pdc_transport",
            2,
            8,
            ["signal", "signal", "", "", "", "", "", ""],
            [30.0, 170.0, 395.0, 22.0],
            "vst_host",
            extra={
                "parameter_enable": 1,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_invisible": 1,
                        "parameter_longname": "Hosted Plugin",
                        "parameter_shortname": "Hosted Plugin",
                        "parameter_type": 3,
                    }
                },
            },
        )
    )
    parameters_map["obj-vst"] = ["Hosted Plugin", "Hosted Plugin", 0]
    boxes.append(_newobj("obj-audio-out", "plugout~", 2, 2, ["signal", "signal"], [30.0, 230.0, 55.0, 22.0], "audio_out"))

    boxes.append(_newobj("obj-thisdevice", "live.thisdevice", 1, 2, ["bang", "bang"], [150.0, 20.0, 90.0, 22.0], "live_thisdevice"))
    boxes.append(_message("obj-msg-init", "init", [150.0, 55.0, 35.0, 22.0], "msg_init"))
    boxes.append(_newobj("obj-defer-lat", "deferlow", 1, 1, [""], [150.0, 280.0, 60.0, 22.0], "defer_latency"))
    boxes.append(_newobj("obj-defer-width", "deferlow", 1, 1, [""], [620.0, 310.0, 60.0, 22.0], "defer_width"))

    # Direct Open UI path (bypasses JS queue for immediate hosted window open/focus)
    boxes.append(_message("obj-msg-open-ui", "open", [80.0, 110.0, 40.0, 22.0], "msg_open_ui"))
    boxes.append(_newobj("obj-defer-open", "deferlow", 1, 1, [""], [80.0, 140.0, 60.0, 22.0], "defer_open_ui"))

    # Spacebar Play/Stop forwarding when floating vst~ editor window has keyboard focus
    boxes.append(_newobj("obj-key", "key", 0, 4, ["int", "int", "int", "int"], [250.0, 20.0, 55.0, 22.0], "key_capture"))
    boxes.append(_newobj("obj-sel-space", "select 32", 2, 2, ["bang", ""], [250.0, 52.0, 62.0, 22.0], "select_spacebar"))
    boxes.append(_message("obj-msg-space-play", "toggle_live_play", [250.0, 84.0, 102.0, 22.0], "msg_toggle_live_play"))

    # High-priority Max [delay] for sub-millisecond Bar 1.1.1 pre-roll release
    boxes.append(_newobj("obj-delay-preroll", "delay", 2, 1, ["bang"], [500.0, 130.0, 46.0, 22.0], "delay_preroll"))
    boxes.append(_message("obj-msg-preroll", "preroll_release", [555.0, 130.0, 94.0, 22.0], "msg_preroll_release"))

    # Throttled plugsync~ -> pdc_scanner.js (~33Hz ticks, zero UI thread flooding)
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
    boxes.append(_newobj("obj-chg-state", "change", 1, 3, ["", "int", "int"], [360.0, 50.0, 50.0, 22.0], "change_host_state"))
    boxes.append(_newobj("obj-chg-tsig", "zl.change", 2, 2, ["", ""], [480.0, 50.0, 62.0, 22.0], "change_host_tsig"))
    boxes.append(_newobj("obj-slim-ticks", "speedlim 50", 2, 1, [""], [610.0, 50.0, 82.0, 22.0], "speedlim_host_ticks"))

    boxes.append(_newobj("obj-prep-state", "prepend host_state", 1, 1, [""], [360.0, 82.0, 110.0, 22.0], "prep_host_state"))
    boxes.append(_newobj("obj-prep-timesig", "prepend host_timesig", 1, 1, [""], [480.0, 82.0, 120.0, 22.0], "prep_host_timesig"))
    boxes.append(_newobj("obj-prep-ticks", "prepend host_ticks", 1, 1, [""], [610.0, 82.0, 108.0, 22.0], "prep_host_ticks"))
    boxes.append(_newobj("obj-prep-local-ticks", "prepend local_ticks", 1, 1, [""], [500.0, 170.0, 114.0, 22.0], "prep_local_ticks"))
    boxes.append(
        _newobj(
            "obj-transport",
            "transport @name ---pdc_transport @clocksource internal",
            2,
            9,
            ["int", "int", "float", "float", "float", "", "int", "int", ""],
            [360.0, 230.0, 305.0, 22.0],
            "local_pdc_transport",
        )
    )

    # Decoupled JS Engine #1: Fast-path LOM Latency Scanner & Shifted Transport
    boxes.append(
        _newobj(
            "obj-js-scanner",
            "js pdc_scanner.js",
            1,
            5,
            ["", "", "", "", ""],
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

    # Decoupled JS Engine #2: 24-Slot Mapper + Plugin Dropdown Scanner + Dropfile Loader
    boxes.append(
        _newobj(
            "obj-js-mapper",
            "js pdc_mapper.js",
            1,
            5,
            ["", "", "", "", ""],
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

    boxes.append(
        _newobj(
            "obj-pattr-map",
            "pattr map_state @bindto pdc_mapper_js",
            1,
            3,
            ["", "", ""],
            [770.0, 260.0, 200.0, 22.0],
            "pattr_map_state",
            extra={
                "parameter_enable": 1,
                "saved_attribute_attributes": {
                    "valueof": {
                        "parameter_invisible": 1,
                        "parameter_longname": "Map State",
                        "parameter_shortname": "Map State",
                        "parameter_type": 3,
                    }
                },
            },
        )
    )
    parameters_map["obj-pattr-map"] = ["Map State", "Map State", 0]

    # UI Action Messages & Routing Helpers
    boxes.append(_message("obj-msg-plug", "plug", [30.0, 110.0, 38.0, 22.0], "msg_plug"))
    boxes.append(_newobj("obj-prep-map-mode", "prepend set_map_mode", 1, 1, [""], [600.0, 180.0, 125.0, 22.0], "prep_map_mode"))
    boxes.append(_message("obj-msg-clear", "clear_maps", [735.0, 180.0, 74.0, 22.0], "msg_clear_maps"))

    boxes.append(_newobj("obj-prep-select", "prepend select_plugin", 1, 1, [""], [750.0, 130.0, 122.0, 22.0], "prep_select_plugin"))
    boxes.append(_message("obj-msg-scan", "scan_plugins", [880.0, 130.0, 82.0, 22.0], "msg_scan_plugins"))
    boxes.append(_newobj("obj-prep-drop", "prepend drop_plugin", 1, 1, [""], [820.0, 180.0, 114.0, 22.0], "prep_drop_plugin"))

    # Smart Plugin Browser routers (Search text/key, Clear Search, Format Filter, ★ Favorite)
    boxes.append(_newobj("obj-route-search", "route text", 1, 2, ["", ""], [750.0, 50.0, 62.0, 22.0], "route_search_text"))
    boxes.append(_newobj("obj-prep-search-text", "prepend search_text", 1, 1, [""], [750.0, 82.0, 118.0, 22.0], "prep_search_text"))
    boxes.append(_newobj("obj-prep-search-key", "prepend search_key", 1, 1, [""], [880.0, 82.0, 114.0, 22.0], "prep_search_key"))
    boxes.append(_message("obj-msg-clear-search", "clear_search", [975.0, 130.0, 78.0, 22.0], "msg_clear_search"))
    boxes.append(_message("obj-msg-cycle-fmt", "cycle_format", [945.0, 180.0, 80.0, 22.0], "msg_cycle_format"))
    boxes.append(_newobj("obj-prep-fav", "prepend toggle_favorite", 1, 1, [""], [880.0, 50.0, 134.0, 22.0], "prep_toggle_favorite"))

    # vst~ Outlet Routing (with speedlim 30 on incoming param feedback so heavy UIs stay smooth)
    boxes.append(_newobj("obj-prep-pname", "prepend param_name", 1, 1, [""], [220.0, 230.0, 120.0, 22.0], "prep_param_name"))
    boxes.append(_newobj("obj-route-lat", "route -10", 1, 2, ["", ""], [220.0, 270.0, 65.0, 22.0], "route_latency"))
    boxes.append(_newobj("obj-prep-hlat", "prepend hosted_latency", 1, 1, [""], [220.0, 310.0, 132.0, 22.0], "prep_hosted_latency"))
    boxes.append(_newobj("obj-slim-vparam", "speedlim 30", 2, 1, [""], [365.0, 270.0, 76.0, 22.0], "speedlim_vst_param"))
    boxes.append(_newobj("obj-prep-vparam", "prepend vst_param", 1, 1, [""], [365.0, 310.0, 112.0, 22.0], "prep_vst_param"))
    boxes.append(_newobj("obj-route-plug", "route plug", 1, 2, ["", ""], [490.0, 270.0, 68.0, 22.0], "route_plug_dump"))
    boxes.append(_newobj("obj-prep-plugged", "prepend plug_loaded", 1, 1, [""], [490.0, 310.0, 118.0, 22.0], "prep_plug_loaded"))

    # 24x Slider Prepend Routers + 24x Delete Slot Message Boxes
    for idx in range(NUM_SLOTS):
        slot_num = idx + 1
        col = idx // ROWS_PER_COL
        row = idx % ROWS_PER_COL
        boxes.append(
            _newobj(
                f"obj-prep-slider-{slot_num}",
                f"prepend slider {idx}",
                1,
                1,
                [""],
                [210.0 + col * 200.0, 680.0 + row * 24.0, 100.0, 22.0],
                f"prep_slider_{slot_num}",
            )
        )
        boxes.append(
            _message(
                f"obj-msg-del-{slot_num}",
                f"delete_slot {idx}",
                [315.0 + col * 200.0, 680.0 + row * 24.0, 88.0, 22.0],
                f"msg_del_{slot_num}",
            )
        )

    # =========================================================================
    # 4. Patchlines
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

    # Spacebar Play/Stop forwarding from floating vst~ window -> Live transport
    lines.append(_line("obj-key", 0, "obj-sel-space", 0))
    lines.append(_line("obj-sel-space", 0, "obj-msg-space-play", 0))
    lines.append(_line("obj-msg-space-play", 0, "obj-js-scanner", 0))

    # Throttled plugsync~ -> pdc_scanner.js
    lines.append(_line("obj-plugsync", 0, "obj-chg-state", 0))
    lines.append(_line("obj-chg-state", 0, "obj-prep-state", 0))
    lines.append(_line("obj-prep-state", 0, "obj-js-scanner", 0))

    lines.append(_line("obj-plugsync", 4, "obj-chg-tsig", 0))
    lines.append(_line("obj-chg-tsig", 0, "obj-prep-timesig", 0))
    lines.append(_line("obj-prep-timesig", 0, "obj-js-scanner", 0))

    lines.append(_line("obj-plugsync", 6, "obj-slim-ticks", 0))
    lines.append(_line("obj-slim-ticks", 0, "obj-prep-ticks", 0))
    lines.append(_line("obj-prep-ticks", 0, "obj-js-scanner", 0))

    # pdc_scanner.js -> local ---pdc_transport (+ closed-loop ticks), high-priority pre-roll delay, UI label, latency
    lines.append(_line("obj-js-scanner", 0, "obj-transport", 0))
    lines.append(_line("obj-js-scanner", 1, "obj-transport", 1))
    lines.append(_line("obj-transport", 7, "obj-prep-local-ticks", 0))
    lines.append(_line("obj-prep-local-ticks", 0, "obj-js-scanner", 0))
    lines.append(_line("obj-js-scanner", 2, "obj-ui-pdc-label", 0))
    lines.append(_line("obj-js-scanner", 3, "obj-defer-lat", 0))
    lines.append(_line("obj-defer-lat", 0, "obj-thisdevice", 0))
    lines.append(_line("obj-js-scanner", 4, "obj-delay-preroll", 0))
    lines.append(_line("obj-delay-preroll", 0, "obj-msg-preroll", 0))
    lines.append(_line("obj-msg-preroll", 0, "obj-js-scanner", 0))

    # Smart Plugin Browser controls -> pdc_mapper.js
    lines.append(_line("obj-ui-search", 0, "obj-route-search", 0))
    lines.append(_line("obj-route-search", 0, "obj-prep-search-text", 0))
    lines.append(_line("obj-prep-search-text", 0, "obj-js-mapper", 0))
    lines.append(_line("obj-ui-search", 1, "obj-prep-search-key", 0))
    lines.append(_line("obj-prep-search-key", 0, "obj-js-mapper", 0))
    lines.append(_line("obj-ui-search-clear", 0, "obj-msg-clear-search", 0))
    lines.append(_line("obj-msg-clear-search", 0, "obj-js-mapper", 0))
    lines.append(_line("obj-ui-format", 0, "obj-msg-cycle-fmt", 0))
    lines.append(_line("obj-msg-cycle-fmt", 0, "obj-js-mapper", 0))
    lines.append(_line("obj-ui-fav", 0, "obj-prep-fav", 0))
    lines.append(_line("obj-prep-fav", 0, "obj-js-mapper", 0))

    # UI Buttons, Dropdown, & Dropfile -> vst~ & pdc_mapper.js
    lines.append(_line("obj-ui-dropdown", 0, "obj-prep-select", 0))
    lines.append(_line("obj-prep-select", 0, "obj-js-mapper", 0))
    lines.append(_line("obj-ui-scan", 0, "obj-msg-scan", 0))
    lines.append(_line("obj-msg-scan", 0, "obj-js-mapper", 0))
    lines.append(_line("obj-ui-dropzone", 0, "obj-prep-drop", 0))
    lines.append(_line("obj-prep-drop", 0, "obj-js-mapper", 0))

    lines.append(_line("obj-ui-load", 0, "obj-msg-plug", 0))
    lines.append(_line("obj-msg-plug", 0, "obj-vst", 0))

    # Direct Open UI -> open -> deferlow -> vst~
    lines.append(_line("obj-ui-open", 0, "obj-msg-open-ui", 0))
    lines.append(_line("obj-msg-open-ui", 0, "obj-defer-open", 0))
    lines.append(_line("obj-defer-open", 0, "obj-vst", 0))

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
    lines.append(_line("obj-route-lat", 1, "obj-slim-vparam", 0))
    lines.append(_line("obj-slim-vparam", 0, "obj-prep-vparam", 0))
    lines.append(_line("obj-prep-vparam", 0, "obj-js-mapper", 0))

    lines.append(_line("obj-vst", 7, "obj-route-plug", 0))
    lines.append(_line("obj-route-plug", 0, "obj-prep-plugged", 0))
    lines.append(_line("obj-prep-plugged", 0, "obj-js-mapper", 0))
    lines.append(_line("obj-prep-plugged", 0, "obj-js-scanner", 0))

    # pdc_mapper.js -> vst~, UI labels, and dynamic setwidth via deferlow -> live.thisdevice
    lines.append(_line("obj-js-mapper", 0, "obj-vst", 0))
    lines.append(_line("obj-js-mapper", 1, "obj-ui-hint", 0))
    lines.append(_line("obj-js-mapper", 2, "obj-ui-plugin-name", 0))
    lines.append(_line("obj-js-mapper", 3, "obj-vst", 0))
    lines.append(_line("obj-js-mapper", 4, "obj-defer-width", 0))
    lines.append(_line("obj-defer-width", 0, "obj-thisdevice", 0))

    # 24x live.slider + 24x `×` delete buttons -> pdc_mapper.js
    for idx in range(NUM_SLOTS):
        slot_num = idx + 1
        lines.append(_line(f"obj-ui-slider-{slot_num}", 0, f"obj-prep-slider-{slot_num}", 0))
        lines.append(_line(f"obj-prep-slider-{slot_num}", 0, "obj-js-mapper", 0))
        lines.append(_line(f"obj-ui-del-{slot_num}", 0, f"obj-msg-del-{slot_num}", 0))
        lines.append(_line(f"obj-msg-del-{slot_num}", 0, "obj-js-mapper", 0))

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
            "rect": [0, 0, int(INITIAL_DEVICE_WIDTH), int(DEVICE_HEIGHT)],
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
            "devicewidth": INITIAL_DEVICE_WIDTH,
            "description": "Standalone Max for Live PDC Wrapper with fast-path LOM latency scanning, shifted transport, plugin dropdown & dropfile loader, and 24 horizontal Configure-style faders.",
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
