{
    "patcher": {
        "fileversion": 1,
        "appversion": {
            "major": 8,
            "minor": 6,
            "revision": 4,
            "architecture": "x64",
            "modernui": 1
        },
        "classnamespace": "box",
        "rect": [
            0,
            0,
            360,
            169
        ],
        "bglocked": 0,
        "openinpresentation": 1,
        "default_fontsize": 9.5,
        "default_fontface": 0,
        "default_fontname": "Ableton Sans Medium",
        "gridonopen": 1,
        "gridsize": [
            8.0,
            8.0
        ],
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
        "devicewidth": 360.0,
        "description": "Standalone Max for Live PDC Wrapper with self-contained LOM latency scanning, shifted transport, and 8-slot parameter mapping.",
        "digest": "Standalone Ableton PDC Wrapper",
        "tags": "pdc latency wrapper vst3 au ableton",
        "style": "",
        "subpatcher_template": "",
        "assistshowspatchername": 0,
        "boxes": [
            {
                "box": {
                    "fontface": 1,
                    "fontname": "Ableton Sans Bold",
                    "fontsize": 9.5,
                    "id": "obj-ui-plugin-name",
                    "maxclass": "live.comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        420.0,
                        140.0,
                        18.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        8.0,
                        140.0,
                        18.0
                    ],
                    "text": "No Plugin Loaded",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "varname": "plugin_name_label"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1765,
                        0.1843,
                        0.2118,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.2471,
                        0.2667,
                        0.3137,
                        1.0
                    ],
                    "activetextcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 1,
                    "bgcolor": [
                        0.1569,
                        0.1647,
                        0.1882,
                        1.0
                    ],
                    "bordercolor": [
                        0.2431,
                        0.2588,
                        0.302,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-load",
                    "maxclass": "live.text",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        ""
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        30.0,
                        450.0,
                        66.0,
                        22.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        30.0,
                        66.0,
                        22.0
                    ],
                    "rounded": 3.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Load Plugin",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Load",
                            "parameter_type": 2
                        }
                    },
                    "text": "Load",
                    "texton": "Load",
                    "varname": "load_btn"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1765,
                        0.1843,
                        0.2118,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.2471,
                        0.2667,
                        0.3137,
                        1.0
                    ],
                    "activetextcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 1,
                    "bgcolor": [
                        0.1569,
                        0.1647,
                        0.1882,
                        1.0
                    ],
                    "bordercolor": [
                        0.2431,
                        0.2588,
                        0.302,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-open",
                    "maxclass": "live.text",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        ""
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        104.0,
                        450.0,
                        66.0,
                        22.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        82.0,
                        30.0,
                        66.0,
                        22.0
                    ],
                    "rounded": 3.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Open Plugin UI",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Open UI",
                            "parameter_type": 2
                        }
                    },
                    "text": "Open UI",
                    "texton": "Open UI",
                    "varname": "open_ui_btn"
                }
            },
            {
                "box": {
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-pdc-label",
                    "maxclass": "live.comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        484.0,
                        132.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        12.0,
                        64.0,
                        132.0,
                        16.0
                    ],
                    "text": "\u25cf PDC: -0.0 ms",
                    "textcolor": [
                        0.2902,
                        0.8706,
                        0.502,
                        1.0
                    ],
                    "textjustification": 0,
                    "varname": "pdc_status_label"
                }
            },
            {
                "box": {
                    "angle": 270.0,
                    "bgcolor": [
                        0.0784,
                        0.0784,
                        0.0784,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.1647,
                        0.1647,
                        0.1647,
                        1.0
                    ],
                    "fontsize": 9.5,
                    "id": "obj-ui-pdc-bg",
                    "maxclass": "panel",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        506.0,
                        140.0,
                        24.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        60.0,
                        140.0,
                        24.0
                    ],
                    "proportion": 0.5,
                    "rounded": 3,
                    "varname": "pdc_status_bg"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1569,
                        0.1647,
                        0.1882,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "activetextcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "activetextoncolor": [
                        0.0784,
                        0.0784,
                        0.0784,
                        1.0
                    ],
                    "appearance": 1,
                    "bgcolor": [
                        0.1569,
                        0.1647,
                        0.1882,
                        1.0
                    ],
                    "bgoncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "bordercolor": [
                        0.2431,
                        0.2588,
                        0.302,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-map",
                    "maxclass": "live.text",
                    "mode": 1,
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        ""
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        30.0,
                        540.0,
                        88.0,
                        24.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        92.0,
                        88.0,
                        24.0
                    ],
                    "rounded": 3.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "Map",
                                "Mapping"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Map Mode",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Map",
                            "parameter_type": 2
                        }
                    },
                    "text": "Map",
                    "texton": "Mapping",
                    "varname": "map_toggle_btn"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1765,
                        0.1843,
                        0.2118,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 1,
                    "bgcolor": [
                        0.1569,
                        0.1647,
                        0.1882,
                        1.0
                    ],
                    "bordercolor": [
                        0.2431,
                        0.2588,
                        0.302,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-clear",
                    "maxclass": "live.text",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        ""
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        126.0,
                        540.0,
                        46.0,
                        24.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        102.0,
                        92.0,
                        46.0,
                        24.0
                    ],
                    "rounded": 3.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Clear Maps",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Clear",
                            "parameter_type": 2
                        }
                    },
                    "text": "Clear",
                    "texton": "Clear",
                    "varname": "clear_maps_btn"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-hint",
                    "maxclass": "live.comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        574.0,
                        140.0,
                        18.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        124.0,
                        140.0,
                        18.0
                    ],
                    "text": "Ready",
                    "textcolor": [
                        0.5333,
                        0.5333,
                        0.5333,
                        1.0
                    ],
                    "textjustification": 0,
                    "varname": "status_hint"
                }
            },
            {
                "box": {
                    "angle": 270.0,
                    "bgcolor": [
                        0.2,
                        0.2,
                        0.2,
                        1.0
                    ],
                    "border": 0,
                    "fontsize": 9.5,
                    "id": "obj-ui-divider",
                    "maxclass": "panel",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        190.0,
                        420.0,
                        1.0,
                        153.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        156.0,
                        8.0,
                        1.0,
                        153.0
                    ],
                    "proportion": 0.5,
                    "rounded": 0,
                    "varname": "vertical_divider"
                }
            },
            {
                "box": {
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-mapped-header",
                    "maxclass": "live.comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        210.0,
                        420.0,
                        186.0,
                        14.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        166.0,
                        6.0,
                        186.0,
                        14.0
                    ],
                    "text": "MAPPED PARAMETERS",
                    "textcolor": [
                        0.5333,
                        0.5333,
                        0.5333,
                        1.0
                    ],
                    "textjustification": 0,
                    "varname": "mapped_header_label"
                }
            },
            {
                "box": {
                    "appearance": 0,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-dial-1",
                    "maxclass": "live.dial",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        210.0,
                        450.0,
                        44.0,
                        48.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        166.0,
                        24.0,
                        44.0,
                        48.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 1",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 1",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "varname": "map_dial_1"
                }
            },
            {
                "box": {
                    "appearance": 0,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-dial-2",
                    "maxclass": "live.dial",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        264.0,
                        450.0,
                        44.0,
                        48.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        214.0,
                        24.0,
                        44.0,
                        48.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 2",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 2",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "varname": "map_dial_2"
                }
            },
            {
                "box": {
                    "appearance": 0,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-dial-3",
                    "maxclass": "live.dial",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        318.0,
                        450.0,
                        44.0,
                        48.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        262.0,
                        24.0,
                        44.0,
                        48.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 3",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 3",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "varname": "map_dial_3"
                }
            },
            {
                "box": {
                    "appearance": 0,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-dial-4",
                    "maxclass": "live.dial",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        372.0,
                        450.0,
                        44.0,
                        48.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        310.0,
                        24.0,
                        44.0,
                        48.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 4",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 4",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "varname": "map_dial_4"
                }
            },
            {
                "box": {
                    "appearance": 0,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-dial-5",
                    "maxclass": "live.dial",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        426.0,
                        450.0,
                        44.0,
                        48.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        166.0,
                        88.0,
                        44.0,
                        48.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 5",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 5",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "varname": "map_dial_5"
                }
            },
            {
                "box": {
                    "appearance": 0,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-dial-6",
                    "maxclass": "live.dial",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        480.0,
                        450.0,
                        44.0,
                        48.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        214.0,
                        88.0,
                        44.0,
                        48.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 6",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 6",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "varname": "map_dial_6"
                }
            },
            {
                "box": {
                    "appearance": 0,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-dial-7",
                    "maxclass": "live.dial",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        534.0,
                        450.0,
                        44.0,
                        48.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        262.0,
                        88.0,
                        44.0,
                        48.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 7",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 7",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "varname": "map_dial_7"
                }
            },
            {
                "box": {
                    "appearance": 0,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.5,
                    "id": "obj-ui-dial-8",
                    "maxclass": "live.dial",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        588.0,
                        450.0,
                        44.0,
                        48.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        310.0,
                        88.0,
                        44.0,
                        48.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 8",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 8",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "varname": "map_dial_8"
                }
            },
            {
                "box": {
                    "angle": 270.0,
                    "background": 1,
                    "bgcolor": [
                        0.1176,
                        0.1176,
                        0.1176,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.2,
                        0.2,
                        1.0
                    ],
                    "fontsize": 9.5,
                    "id": "obj-ui-bg",
                    "maxclass": "panel",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        15.0,
                        410.0,
                        360.0,
                        169.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        0.0,
                        0.0,
                        360.0,
                        169.0
                    ],
                    "proportion": 0.5,
                    "rounded": 0,
                    "varname": "bg_panel"
                }
            },
            {
                "box": {
                    "id": "obj-audio-in",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "outlettype": [
                        "signal",
                        "signal"
                    ],
                    "patching_rect": [
                        30.0,
                        20.0,
                        55.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "plugin~",
                    "varname": "audio_in"
                }
            },
            {
                "box": {
                    "id": "obj-vst",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 8,
                    "outlettype": [
                        "signal",
                        "signal",
                        "",
                        "",
                        "",
                        "",
                        "",
                        ""
                    ],
                    "patching_rect": [
                        30.0,
                        170.0,
                        275.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "vst~ 2 2 @autosave 1 @transport #0_pdc_transport",
                    "varname": "vst_host"
                }
            },
            {
                "box": {
                    "id": "obj-audio-out",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "outlettype": [
                        "signal",
                        "signal"
                    ],
                    "patching_rect": [
                        30.0,
                        230.0,
                        55.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "plugout~",
                    "varname": "audio_out"
                }
            },
            {
                "box": {
                    "id": "obj-thisdevice",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "bang",
                        "bang"
                    ],
                    "patching_rect": [
                        150.0,
                        20.0,
                        90.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "live.thisdevice",
                    "varname": "live_thisdevice"
                }
            },
            {
                "box": {
                    "id": "obj-msg-init",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        150.0,
                        55.0,
                        35.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "init",
                    "varname": "msg_init"
                }
            },
            {
                "box": {
                    "id": "obj-defer-lat",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        150.0,
                        280.0,
                        60.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "deferlow",
                    "varname": "defer_latency"
                }
            },
            {
                "box": {
                    "id": "obj-plugsync",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 9,
                    "outlettype": [
                        "int",
                        "int",
                        "int",
                        "float",
                        "list",
                        "float",
                        "float",
                        "int",
                        "int"
                    ],
                    "patching_rect": [
                        360.0,
                        20.0,
                        120.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "plugsync~",
                    "varname": "host_plugsync"
                }
            },
            {
                "box": {
                    "id": "obj-prep-state",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        360.0,
                        60.0,
                        110.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend host_state",
                    "varname": "prep_host_state"
                }
            },
            {
                "box": {
                    "id": "obj-prep-timesig",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        480.0,
                        60.0,
                        120.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend host_timesig",
                    "varname": "prep_host_timesig"
                }
            },
            {
                "box": {
                    "id": "obj-prep-ticks",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        610.0,
                        60.0,
                        108.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend host_ticks",
                    "varname": "prep_host_ticks"
                }
            },
            {
                "box": {
                    "id": "obj-transport",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 9,
                    "outlettype": [
                        "int",
                        "int",
                        "float",
                        "float",
                        "float",
                        "",
                        "int",
                        "int",
                        ""
                    ],
                    "patching_rect": [
                        360.0,
                        230.0,
                        195.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "transport @name #0_pdc_transport",
                    "varname": "local_pdc_transport"
                }
            },
            {
                "box": {
                    "id": "obj-js-scanner",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 4,
                    "outlettype": [
                        "",
                        "",
                        "",
                        ""
                    ],
                    "patching_rect": [
                        360.0,
                        130.0,
                        125.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "js pdc_scanner.js",
                    "varname": "pdc_scanner_js",
                    "saved_object_attributes": {
                        "filename": "pdc_scanner.js",
                        "parameter_enable": 0
                    }
                }
            },
            {
                "box": {
                    "id": "obj-js-mapper",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 4,
                    "outlettype": [
                        "",
                        "",
                        "",
                        ""
                    ],
                    "patching_rect": [
                        620.0,
                        260.0,
                        125.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "js pdc_mapper.js",
                    "varname": "pdc_mapper_js",
                    "saved_object_attributes": {
                        "filename": "pdc_mapper.js",
                        "parameter_enable": 0
                    }
                }
            },
            {
                "box": {
                    "id": "obj-pattr-map",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        ""
                    ],
                    "patching_rect": [
                        770.0,
                        260.0,
                        200.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "pattr map_state @bindto pdc_mapper_js",
                    "varname": "pattr_map_state"
                }
            },
            {
                "box": {
                    "id": "obj-msg-plug",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        30.0,
                        110.0,
                        38.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "plug",
                    "varname": "msg_plug"
                }
            },
            {
                "box": {
                    "id": "obj-msg-toggle-ui",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        530.0,
                        180.0,
                        62.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "toggle_ui",
                    "varname": "msg_toggle_ui"
                }
            },
            {
                "box": {
                    "id": "obj-prep-map-mode",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        600.0,
                        180.0,
                        125.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend set_map_mode",
                    "varname": "prep_map_mode"
                }
            },
            {
                "box": {
                    "id": "obj-msg-clear",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        735.0,
                        180.0,
                        74.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "clear_maps",
                    "varname": "msg_clear_maps"
                }
            },
            {
                "box": {
                    "id": "obj-prep-pname",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        220.0,
                        230.0,
                        120.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend param_name",
                    "varname": "prep_param_name"
                }
            },
            {
                "box": {
                    "id": "obj-route-lat",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        ""
                    ],
                    "patching_rect": [
                        220.0,
                        270.0,
                        65.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "route -10",
                    "varname": "route_latency"
                }
            },
            {
                "box": {
                    "id": "obj-prep-hlat",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        220.0,
                        310.0,
                        132.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend hosted_latency",
                    "varname": "prep_hosted_latency"
                }
            },
            {
                "box": {
                    "id": "obj-prep-vparam",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        365.0,
                        310.0,
                        112.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend vst_param",
                    "varname": "prep_vst_param"
                }
            },
            {
                "box": {
                    "id": "obj-route-plug",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        ""
                    ],
                    "patching_rect": [
                        490.0,
                        270.0,
                        68.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "route plug",
                    "varname": "route_plug_dump"
                }
            },
            {
                "box": {
                    "id": "obj-prep-plugged",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        490.0,
                        310.0,
                        118.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend plug_loaded",
                    "varname": "prep_plug_loaded"
                }
            },
            {
                "box": {
                    "id": "obj-prep-dial-1",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        210.0,
                        360.0,
                        86.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend dial 0",
                    "varname": "prep_dial_1"
                }
            },
            {
                "box": {
                    "id": "obj-prep-dial-2",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        302.0,
                        360.0,
                        86.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend dial 1",
                    "varname": "prep_dial_2"
                }
            },
            {
                "box": {
                    "id": "obj-prep-dial-3",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        394.0,
                        360.0,
                        86.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend dial 2",
                    "varname": "prep_dial_3"
                }
            },
            {
                "box": {
                    "id": "obj-prep-dial-4",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        486.0,
                        360.0,
                        86.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend dial 3",
                    "varname": "prep_dial_4"
                }
            },
            {
                "box": {
                    "id": "obj-prep-dial-5",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        578.0,
                        360.0,
                        86.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend dial 4",
                    "varname": "prep_dial_5"
                }
            },
            {
                "box": {
                    "id": "obj-prep-dial-6",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        670.0,
                        360.0,
                        86.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend dial 5",
                    "varname": "prep_dial_6"
                }
            },
            {
                "box": {
                    "id": "obj-prep-dial-7",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        762.0,
                        360.0,
                        86.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend dial 6",
                    "varname": "prep_dial_7"
                }
            },
            {
                "box": {
                    "id": "obj-prep-dial-8",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        854.0,
                        360.0,
                        86.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend dial 7",
                    "varname": "prep_dial_8"
                }
            }
        ],
        "lines": [
            {
                "patchline": {
                    "source": [
                        "obj-audio-in",
                        0
                    ],
                    "destination": [
                        "obj-vst",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-audio-in",
                        1
                    ],
                    "destination": [
                        "obj-vst",
                        1
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-vst",
                        0
                    ],
                    "destination": [
                        "obj-audio-out",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-vst",
                        1
                    ],
                    "destination": [
                        "obj-audio-out",
                        1
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-thisdevice",
                        0
                    ],
                    "destination": [
                        "obj-msg-init",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-init",
                        0
                    ],
                    "destination": [
                        "obj-js-scanner",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-init",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-plugsync",
                        0
                    ],
                    "destination": [
                        "obj-prep-state",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-plugsync",
                        4
                    ],
                    "destination": [
                        "obj-prep-timesig",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-plugsync",
                        6
                    ],
                    "destination": [
                        "obj-prep-ticks",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-state",
                        0
                    ],
                    "destination": [
                        "obj-js-scanner",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-timesig",
                        0
                    ],
                    "destination": [
                        "obj-js-scanner",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-ticks",
                        0
                    ],
                    "destination": [
                        "obj-js-scanner",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-js-scanner",
                        0
                    ],
                    "destination": [
                        "obj-transport",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-js-scanner",
                        1
                    ],
                    "destination": [
                        "obj-transport",
                        1
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-js-scanner",
                        2
                    ],
                    "destination": [
                        "obj-ui-pdc-label",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-js-scanner",
                        3
                    ],
                    "destination": [
                        "obj-defer-lat",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-defer-lat",
                        0
                    ],
                    "destination": [
                        "obj-thisdevice",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-load",
                        0
                    ],
                    "destination": [
                        "obj-msg-plug",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-plug",
                        0
                    ],
                    "destination": [
                        "obj-vst",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-open",
                        0
                    ],
                    "destination": [
                        "obj-msg-toggle-ui",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-toggle-ui",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-map",
                        0
                    ],
                    "destination": [
                        "obj-prep-map-mode",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-map-mode",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-clear",
                        0
                    ],
                    "destination": [
                        "obj-msg-clear",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-clear",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-vst",
                        2
                    ],
                    "destination": [
                        "obj-prep-pname",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-pname",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-vst",
                        3
                    ],
                    "destination": [
                        "obj-route-lat",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-route-lat",
                        0
                    ],
                    "destination": [
                        "obj-prep-hlat",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-hlat",
                        0
                    ],
                    "destination": [
                        "obj-js-scanner",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-route-lat",
                        1
                    ],
                    "destination": [
                        "obj-prep-vparam",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-vparam",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-vst",
                        7
                    ],
                    "destination": [
                        "obj-route-plug",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-route-plug",
                        0
                    ],
                    "destination": [
                        "obj-prep-plugged",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-plugged",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-js-mapper",
                        0
                    ],
                    "destination": [
                        "obj-vst",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-js-mapper",
                        1
                    ],
                    "destination": [
                        "obj-ui-hint",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-js-mapper",
                        2
                    ],
                    "destination": [
                        "obj-ui-plugin-name",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-js-mapper",
                        3
                    ],
                    "destination": [
                        "obj-vst",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-dial-1",
                        0
                    ],
                    "destination": [
                        "obj-prep-dial-1",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-dial-1",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-dial-2",
                        0
                    ],
                    "destination": [
                        "obj-prep-dial-2",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-dial-2",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-dial-3",
                        0
                    ],
                    "destination": [
                        "obj-prep-dial-3",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-dial-3",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-dial-4",
                        0
                    ],
                    "destination": [
                        "obj-prep-dial-4",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-dial-4",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-dial-5",
                        0
                    ],
                    "destination": [
                        "obj-prep-dial-5",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-dial-5",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-dial-6",
                        0
                    ],
                    "destination": [
                        "obj-prep-dial-6",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-dial-6",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-dial-7",
                        0
                    ],
                    "destination": [
                        "obj-prep-dial-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-dial-7",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-ui-dial-8",
                        0
                    ],
                    "destination": [
                        "obj-prep-dial-8",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-dial-8",
                        0
                    ],
                    "destination": [
                        "obj-js-mapper",
                        0
                    ]
                }
            }
        ],
        "parameters": {
            "obj-ui-load": [
                "Load Plugin",
                "Load",
                0
            ],
            "obj-ui-open": [
                "Open Plugin UI",
                "Open UI",
                0
            ],
            "obj-ui-map": [
                "Map Mode",
                "Map",
                0
            ],
            "obj-ui-clear": [
                "Clear Maps",
                "Clear",
                0
            ],
            "obj-ui-dial-1": [
                "Map 1",
                "Map 1",
                0
            ],
            "obj-ui-dial-2": [
                "Map 2",
                "Map 2",
                0
            ],
            "obj-ui-dial-3": [
                "Map 3",
                "Map 3",
                0
            ],
            "obj-ui-dial-4": [
                "Map 4",
                "Map 4",
                0
            ],
            "obj-ui-dial-5": [
                "Map 5",
                "Map 5",
                0
            ],
            "obj-ui-dial-6": [
                "Map 6",
                "Map 6",
                0
            ],
            "obj-ui-dial-7": [
                "Map 7",
                "Map 7",
                0
            ],
            "obj-ui-dial-8": [
                "Map 8",
                "Map 8",
                0
            ]
        },
        "dependency_cache": [
            {
                "name": "pdc_scanner.js",
                "bootpath": ".",
                "type": "TEXT",
                "implicit": 1
            },
            {
                "name": "pdc_mapper.js",
                "bootpath": ".",
                "type": "TEXT",
                "implicit": 1
            }
        ],
        "autosave": 0
    }
}
