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
            156,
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
        "devicewidth": 156.0,
        "description": "Standalone Max for Live PDC Wrapper with fast-path LOM latency scanning, shifted transport, plugin dropdown & dropfile loader, and 24 horizontal Configure-style faders.",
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
                        120.0,
                        15.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        4.0,
                        120.0,
                        15.0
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
                        0.6118,
                        0.6392,
                        0.6863,
                        1.0
                    ],
                    "activetextoncolor": [
                        0.0784,
                        0.0784,
                        0.0784,
                        1.0
                    ],
                    "appearance": 0,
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
                    "fontsize": 9.0,
                    "id": "obj-ui-fav",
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
                        156.0,
                        420.0,
                        16.0,
                        15.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        132.0,
                        4.0,
                        16.0,
                        15.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "Off",
                                "Fav"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Favorite Plugin",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Fav",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u2605",
                    "texton": "\u2605",
                    "varname": "fav_btn"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 8.5,
                    "id": "obj-ui-search-ph",
                    "ignoreclick": 1,
                    "maxclass": "live.comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        440.0,
                        84.0,
                        14.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        11.0,
                        23.0,
                        84.0,
                        14.0
                    ],
                    "text": "Search...",
                    "textcolor": [
                        0.4196,
                        0.4471,
                        0.502,
                        1.0
                    ],
                    "textjustification": 0,
                    "varname": "search_placeholder"
                }
            },
            {
                "box": {
                    "autoscroll": 1,
                    "bangmode": 0,
                    "bgcolor": [
                        0.0784,
                        0.0784,
                        0.0784,
                        1.0
                    ],
                    "border": 1.0,
                    "bordercolor": [
                        0.2,
                        0.2118,
                        0.251,
                        1.0
                    ],
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "id": "obj-ui-search",
                    "keymode": 1,
                    "lines": 1,
                    "maxclass": "textedit",
                    "nosymquotes": 1,
                    "numinlets": 1,
                    "numoutlets": 4,
                    "outlettype": [
                        "",
                        "int",
                        "",
                        ""
                    ],
                    "outputmode": 1,
                    "parameter_enable": 0,
                    "patching_rect": [
                        30.0,
                        456.0,
                        90.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        22.0,
                        90.0,
                        16.0
                    ],
                    "rounded": 3.0,
                    "tabmode": 0,
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "varname": "plugin_search",
                    "wordwrap": 0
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
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "activetextoncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "appearance": 0,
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
                    "fontsize": 8.5,
                    "id": "obj-ui-format",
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
                        456.0,
                        32.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        100.0,
                        22.0,
                        32.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Format Filter",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Fmt",
                            "parameter_type": 2
                        }
                    },
                    "text": "All",
                    "texton": "All",
                    "varname": "format_filter_btn"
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
                        0.6118,
                        0.6392,
                        0.6863,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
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
                    "fontsize": 9.0,
                    "id": "obj-ui-search-clear",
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
                        162.0,
                        456.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        134.0,
                        22.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Clear Search",
                            "parameter_mmax": 1,
                            "parameter_shortname": "ClrS",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "clear_search_btn"
                }
            },
            {
                "box": {
                    "applycolors": 1,
                    "arrow": 1,
                    "bgfillcolor": {
                        "angle": 270.0,
                        "color": [
                            0.0784,
                            0.0784,
                            0.0784,
                            1.0
                        ],
                        "color1": [
                            0.0784,
                            0.0784,
                            0.0784,
                            1.0
                        ],
                        "color2": [
                            0.0784,
                            0.0784,
                            0.0784,
                            1.0
                        ],
                        "proportion": 0.5,
                        "type": "color"
                    },
                    "color": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "elementcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "id": "obj-ui-dropdown",
                    "items": [
                        "Select Plugin..."
                    ],
                    "maxclass": "umenu",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "int",
                        "",
                        ""
                    ],
                    "parameter_enable": 0,
                    "patching_rect": [
                        30.0,
                        478.0,
                        118.0,
                        18.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        41.0,
                        118.0,
                        18.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "varname": "plugin_dropdown"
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
                    "appearance": 0,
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
                    "id": "obj-ui-scan",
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
                        154.0,
                        478.0,
                        20.0,
                        18.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        128.0,
                        41.0,
                        20.0,
                        18.0
                    ],
                    "rounded": 3.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Rescan Plugins",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Scan",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u21bb",
                    "texton": "\u21bb",
                    "varname": "scan_plugins_btn"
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
                    "appearance": 0,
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
                        502.0,
                        66.0,
                        18.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        62.0,
                        66.0,
                        18.0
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
                    "appearance": 0,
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
                        502.0,
                        66.0,
                        18.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        82.0,
                        62.0,
                        66.0,
                        18.0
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
                        526.0,
                        132.0,
                        15.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        12.0,
                        85.0,
                        132.0,
                        15.0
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
                        546.0,
                        140.0,
                        19.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        83.0,
                        140.0,
                        19.0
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
                    "appearance": 0,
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
                        570.0,
                        88.0,
                        19.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        105.0,
                        88.0,
                        19.0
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
                    "appearance": 0,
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
                        570.0,
                        46.0,
                        19.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        102.0,
                        105.0,
                        46.0,
                        19.0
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
                    "border": 1.0,
                    "bordercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        0.55
                    ],
                    "folderslash": 0,
                    "fontsize": 9.0,
                    "id": "obj-ui-dropzone",
                    "maxclass": "dropfile",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        ""
                    ],
                    "patching_rect": [
                        30.0,
                        594.0,
                        140.0,
                        19.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        127.0,
                        140.0,
                        19.0
                    ],
                    "rounded": 3.0,
                    "types": [],
                    "varname": "plugin_dropzone"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "id": "obj-ui-drop-label",
                    "ignoreclick": 1,
                    "maxclass": "live.comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        616.0,
                        132.0,
                        15.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        12.0,
                        129.0,
                        132.0,
                        15.0
                    ],
                    "text": "Drop .vst3 / .component",
                    "textcolor": [
                        0.6118,
                        0.6392,
                        0.6863,
                        1.0
                    ],
                    "textjustification": 1,
                    "varname": "dropzone_label"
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
                        0.2,
                        0.2118,
                        0.251,
                        1.0
                    ],
                    "fontsize": 9.0,
                    "id": "obj-ui-drop-bg",
                    "ignoreclick": 1,
                    "maxclass": "panel",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        634.0,
                        140.0,
                        19.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        127.0,
                        140.0,
                        19.0
                    ],
                    "proportion": 0.5,
                    "rounded": 3,
                    "varname": "dropzone_bg"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "id": "obj-ui-hint",
                    "maxclass": "live.comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        656.0,
                        140.0,
                        14.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        8.0,
                        149.0,
                        140.0,
                        14.0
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
                    "hidden": 1,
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
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-1",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        210.0,
                        420.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        164.0,
                        8.0,
                        110.0,
                        27.0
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
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_1"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-1",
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
                        326.0,
                        420.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        276.0,
                        14.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 1",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 1",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_1"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-2",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        210.0,
                        454.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        164.0,
                        39.0,
                        110.0,
                        27.0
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
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_2"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-2",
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
                        326.0,
                        454.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        276.0,
                        45.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 2",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 2",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_2"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-3",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        210.0,
                        488.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        164.0,
                        70.0,
                        110.0,
                        27.0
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
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_3"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-3",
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
                        326.0,
                        488.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        276.0,
                        76.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 3",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 3",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_3"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-4",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        210.0,
                        522.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        164.0,
                        101.0,
                        110.0,
                        27.0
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
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_4"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-4",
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
                        326.0,
                        522.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        276.0,
                        107.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 4",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 4",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_4"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-5",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        210.0,
                        556.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        164.0,
                        132.0,
                        110.0,
                        27.0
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
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_5"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-5",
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
                        326.0,
                        556.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        276.0,
                        138.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 5",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 5",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_5"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-6",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        410.0,
                        420.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        296.0,
                        8.0,
                        110.0,
                        27.0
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
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_6"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-6",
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
                        526.0,
                        420.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        408.0,
                        14.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 6",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 6",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_6"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-7",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        410.0,
                        454.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        296.0,
                        39.0,
                        110.0,
                        27.0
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
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_7"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-7",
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
                        526.0,
                        454.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        408.0,
                        45.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 7",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 7",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_7"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-8",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        410.0,
                        488.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        296.0,
                        70.0,
                        110.0,
                        27.0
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
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_8"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-8",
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
                        526.0,
                        488.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        408.0,
                        76.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 8",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 8",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_8"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-9",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        410.0,
                        522.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        296.0,
                        101.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 9",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 9",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_9"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-9",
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
                        526.0,
                        522.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        408.0,
                        107.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 9",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 9",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_9"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-10",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        410.0,
                        556.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        296.0,
                        132.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 10",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 10",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_10"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-10",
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
                        526.0,
                        556.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        408.0,
                        138.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 10",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 10",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_10"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-11",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        610.0,
                        420.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        428.0,
                        8.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 11",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 11",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_11"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-11",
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
                        726.0,
                        420.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        540.0,
                        14.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 11",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 11",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_11"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-12",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        610.0,
                        454.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        428.0,
                        39.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 12",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 12",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_12"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-12",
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
                        726.0,
                        454.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        540.0,
                        45.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 12",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 12",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_12"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-13",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        610.0,
                        488.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        428.0,
                        70.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 13",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 13",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_13"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-13",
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
                        726.0,
                        488.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        540.0,
                        76.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 13",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 13",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_13"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-14",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        610.0,
                        522.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        428.0,
                        101.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 14",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 14",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_14"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-14",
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
                        726.0,
                        522.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        540.0,
                        107.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 14",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 14",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_14"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-15",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        610.0,
                        556.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        428.0,
                        132.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 15",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 15",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_15"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-15",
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
                        726.0,
                        556.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        540.0,
                        138.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 15",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 15",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_15"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-16",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        810.0,
                        420.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        560.0,
                        8.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 16",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 16",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_16"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-16",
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
                        926.0,
                        420.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        672.0,
                        14.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 16",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 16",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_16"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-17",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        810.0,
                        454.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        560.0,
                        39.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 17",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 17",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_17"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-17",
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
                        926.0,
                        454.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        672.0,
                        45.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 17",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 17",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_17"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-18",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        810.0,
                        488.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        560.0,
                        70.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 18",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 18",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_18"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-18",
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
                        926.0,
                        488.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        672.0,
                        76.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 18",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 18",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_18"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-19",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        810.0,
                        522.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        560.0,
                        101.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 19",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 19",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_19"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-19",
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
                        926.0,
                        522.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        672.0,
                        107.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 19",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 19",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_19"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-20",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        810.0,
                        556.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        560.0,
                        132.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 20",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 20",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_20"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-20",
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
                        926.0,
                        556.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        672.0,
                        138.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 20",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 20",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_20"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-21",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        1010.0,
                        420.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        692.0,
                        8.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 21",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 21",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_21"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-21",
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
                        1126.0,
                        420.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        804.0,
                        14.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 21",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 21",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_21"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-22",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        1010.0,
                        454.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        692.0,
                        39.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 22",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 22",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_22"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-22",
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
                        1126.0,
                        454.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        804.0,
                        45.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 22",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 22",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_22"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-23",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        1010.0,
                        488.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        692.0,
                        70.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 23",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 23",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_23"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-23",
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
                        1126.0,
                        488.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        804.0,
                        76.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 23",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 23",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_23"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-slider-24",
                    "maxclass": "live.slider",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "orientation": 1,
                    "outlettype": [
                        "",
                        "float"
                    ],
                    "parameter_enable": 1,
                    "patching_rect": [
                        1010.0,
                        522.0,
                        110.0,
                        27.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        692.0,
                        101.0,
                        110.0,
                        27.0
                    ],
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_initial": [
                                0.0
                            ],
                            "parameter_initial_enable": 1,
                            "parameter_longname": "Map 24",
                            "parameter_mmax": 1.0,
                            "parameter_mmin": 0.0,
                            "parameter_shortname": "Map 24",
                            "parameter_type": 0,
                            "parameter_unitstyle": 1
                        }
                    },
                    "showname": 1,
                    "shownumber": 1,
                    "slidercolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "textcolor": [
                        0.898,
                        0.9059,
                        0.9216,
                        1.0
                    ],
                    "trioncolor": [
                        0.9608,
                        0.6196,
                        0.0431,
                        1.0
                    ],
                    "varname": "map_slider_24"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.1647,
                        0.1725,
                        0.2,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.9373,
                        0.2667,
                        0.2667,
                        1.0
                    ],
                    "activetextcolor": [
                        0.8196,
                        0.8353,
                        0.8588,
                        1.0
                    ],
                    "activetextoncolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "appearance": 0,
                    "bgcolor": [
                        0.149,
                        0.1569,
                        0.1804,
                        1.0
                    ],
                    "bordercolor": [
                        0.2275,
                        0.2392,
                        0.2784,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 9.0,
                    "hidden": 1,
                    "id": "obj-ui-del-24",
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
                        1126.0,
                        522.0,
                        14.0,
                        16.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        804.0,
                        107.0,
                        14.0,
                        16.0
                    ],
                    "rounded": 2.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Delete Map 24",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Del 24",
                            "parameter_type": 2
                        }
                    },
                    "text": "\u00d7",
                    "texton": "\u00d7",
                    "varname": "map_del_24"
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
                        156.0,
                        169.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        0.0,
                        0.0,
                        156.0,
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
                        395.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "vst~ 2 2 @autosave 1 @floateditorwindow 1 @transport ---pdc_transport",
                    "varname": "vst_host",
                    "parameter_enable": 1,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_invisible": 1,
                            "parameter_longname": "Hosted Plugin",
                            "parameter_shortname": "Hosted Plugin",
                            "parameter_type": 3
                        }
                    }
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
                    "id": "obj-defer-width",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        620.0,
                        310.0,
                        60.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "deferlow",
                    "varname": "defer_width"
                }
            },
            {
                "box": {
                    "id": "obj-msg-open-ui",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        80.0,
                        110.0,
                        40.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "open",
                    "varname": "msg_open_ui"
                }
            },
            {
                "box": {
                    "id": "obj-defer-open",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        80.0,
                        140.0,
                        60.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "deferlow",
                    "varname": "defer_open_ui"
                }
            },
            {
                "box": {
                    "id": "obj-key",
                    "maxclass": "newobj",
                    "numinlets": 0,
                    "numoutlets": 4,
                    "outlettype": [
                        "int",
                        "int",
                        "int",
                        "int"
                    ],
                    "patching_rect": [
                        250.0,
                        20.0,
                        55.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "key",
                    "varname": "key_capture"
                }
            },
            {
                "box": {
                    "id": "obj-sel-space",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "outlettype": [
                        "bang",
                        ""
                    ],
                    "patching_rect": [
                        250.0,
                        52.0,
                        62.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "select 32",
                    "varname": "select_spacebar"
                }
            },
            {
                "box": {
                    "id": "obj-msg-space-play",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        250.0,
                        84.0,
                        102.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "toggle_live_play",
                    "varname": "msg_toggle_live_play"
                }
            },
            {
                "box": {
                    "id": "obj-delay-preroll",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        "bang"
                    ],
                    "patching_rect": [
                        500.0,
                        130.0,
                        46.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delay",
                    "varname": "delay_preroll"
                }
            },
            {
                "box": {
                    "id": "obj-msg-preroll",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        555.0,
                        130.0,
                        94.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "preroll_release",
                    "varname": "msg_preroll_release"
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
                    "id": "obj-chg-state",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "int",
                        "int"
                    ],
                    "patching_rect": [
                        360.0,
                        50.0,
                        50.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "change",
                    "varname": "change_host_state"
                }
            },
            {
                "box": {
                    "id": "obj-chg-tsig",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        ""
                    ],
                    "patching_rect": [
                        480.0,
                        50.0,
                        62.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "zl.change",
                    "varname": "change_host_tsig"
                }
            },
            {
                "box": {
                    "id": "obj-slim-ticks",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        610.0,
                        50.0,
                        82.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "speedlim 50",
                    "varname": "speedlim_host_ticks"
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
                        82.0,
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
                        82.0,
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
                        82.0,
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
                    "id": "obj-prep-local-ticks",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        500.0,
                        170.0,
                        114.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend local_ticks",
                    "varname": "prep_local_ticks"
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
                        305.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "transport @name ---pdc_transport @clocksource internal",
                    "varname": "local_pdc_transport"
                }
            },
            {
                "box": {
                    "id": "obj-js-scanner",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 5,
                    "outlettype": [
                        "",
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
                    "numoutlets": 5,
                    "outlettype": [
                        "",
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
                    "varname": "pattr_map_state",
                    "parameter_enable": 1,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_invisible": 1,
                            "parameter_longname": "Map State",
                            "parameter_shortname": "Map State",
                            "parameter_type": 3
                        }
                    }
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
                    "id": "obj-prep-select",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        750.0,
                        130.0,
                        122.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend select_plugin",
                    "varname": "prep_select_plugin"
                }
            },
            {
                "box": {
                    "id": "obj-msg-scan",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        880.0,
                        130.0,
                        82.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "scan_plugins",
                    "varname": "msg_scan_plugins"
                }
            },
            {
                "box": {
                    "id": "obj-prep-drop",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        820.0,
                        180.0,
                        114.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend drop_plugin",
                    "varname": "prep_drop_plugin"
                }
            },
            {
                "box": {
                    "id": "obj-route-search",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        ""
                    ],
                    "patching_rect": [
                        750.0,
                        50.0,
                        62.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "route text",
                    "varname": "route_search_text"
                }
            },
            {
                "box": {
                    "id": "obj-prep-search-text",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        750.0,
                        82.0,
                        118.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend search_text",
                    "varname": "prep_search_text"
                }
            },
            {
                "box": {
                    "id": "obj-prep-search-key",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        880.0,
                        82.0,
                        114.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend search_key",
                    "varname": "prep_search_key"
                }
            },
            {
                "box": {
                    "id": "obj-msg-clear-search",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        975.0,
                        130.0,
                        78.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "clear_search",
                    "varname": "msg_clear_search"
                }
            },
            {
                "box": {
                    "id": "obj-msg-cycle-fmt",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        945.0,
                        180.0,
                        80.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "cycle_format",
                    "varname": "msg_cycle_format"
                }
            },
            {
                "box": {
                    "id": "obj-prep-fav",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        880.0,
                        50.0,
                        134.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend toggle_favorite",
                    "varname": "prep_toggle_favorite"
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
                    "id": "obj-slim-vparam",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        365.0,
                        270.0,
                        76.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "speedlim 30",
                    "varname": "speedlim_vst_param"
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
                    "id": "obj-prep-slider-1",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        210.0,
                        680.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 0",
                    "varname": "prep_slider_1"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-1",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        315.0,
                        680.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 0",
                    "varname": "msg_del_1"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-2",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        210.0,
                        704.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 1",
                    "varname": "prep_slider_2"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-2",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        315.0,
                        704.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 1",
                    "varname": "msg_del_2"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-3",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        210.0,
                        728.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 2",
                    "varname": "prep_slider_3"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-3",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        315.0,
                        728.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 2",
                    "varname": "msg_del_3"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-4",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        210.0,
                        752.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 3",
                    "varname": "prep_slider_4"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-4",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        315.0,
                        752.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 3",
                    "varname": "msg_del_4"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-5",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        210.0,
                        776.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 4",
                    "varname": "prep_slider_5"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-5",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        315.0,
                        776.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 4",
                    "varname": "msg_del_5"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-6",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        410.0,
                        680.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 5",
                    "varname": "prep_slider_6"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-6",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        515.0,
                        680.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 5",
                    "varname": "msg_del_6"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-7",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        410.0,
                        704.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 6",
                    "varname": "prep_slider_7"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-7",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        515.0,
                        704.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 6",
                    "varname": "msg_del_7"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-8",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        410.0,
                        728.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 7",
                    "varname": "prep_slider_8"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-8",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        515.0,
                        728.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 7",
                    "varname": "msg_del_8"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-9",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        410.0,
                        752.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 8",
                    "varname": "prep_slider_9"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-9",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        515.0,
                        752.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 8",
                    "varname": "msg_del_9"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-10",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        410.0,
                        776.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 9",
                    "varname": "prep_slider_10"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-10",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        515.0,
                        776.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 9",
                    "varname": "msg_del_10"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-11",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        610.0,
                        680.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 10",
                    "varname": "prep_slider_11"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-11",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        715.0,
                        680.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 10",
                    "varname": "msg_del_11"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-12",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        610.0,
                        704.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 11",
                    "varname": "prep_slider_12"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-12",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        715.0,
                        704.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 11",
                    "varname": "msg_del_12"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-13",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        610.0,
                        728.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 12",
                    "varname": "prep_slider_13"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-13",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        715.0,
                        728.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 12",
                    "varname": "msg_del_13"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-14",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        610.0,
                        752.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 13",
                    "varname": "prep_slider_14"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-14",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        715.0,
                        752.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 13",
                    "varname": "msg_del_14"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-15",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        610.0,
                        776.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 14",
                    "varname": "prep_slider_15"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-15",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        715.0,
                        776.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 14",
                    "varname": "msg_del_15"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-16",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        810.0,
                        680.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 15",
                    "varname": "prep_slider_16"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-16",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        915.0,
                        680.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 15",
                    "varname": "msg_del_16"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-17",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        810.0,
                        704.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 16",
                    "varname": "prep_slider_17"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-17",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        915.0,
                        704.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 16",
                    "varname": "msg_del_17"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-18",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        810.0,
                        728.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 17",
                    "varname": "prep_slider_18"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-18",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        915.0,
                        728.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 17",
                    "varname": "msg_del_18"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-19",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        810.0,
                        752.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 18",
                    "varname": "prep_slider_19"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-19",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        915.0,
                        752.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 18",
                    "varname": "msg_del_19"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-20",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        810.0,
                        776.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 19",
                    "varname": "prep_slider_20"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-20",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        915.0,
                        776.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 19",
                    "varname": "msg_del_20"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-21",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        1010.0,
                        680.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 20",
                    "varname": "prep_slider_21"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-21",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        1115.0,
                        680.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 20",
                    "varname": "msg_del_21"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-22",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        1010.0,
                        704.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 21",
                    "varname": "prep_slider_22"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-22",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        1115.0,
                        704.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 21",
                    "varname": "msg_del_22"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-23",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        1010.0,
                        728.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 22",
                    "varname": "prep_slider_23"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-23",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        1115.0,
                        728.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 22",
                    "varname": "msg_del_23"
                }
            },
            {
                "box": {
                    "id": "obj-prep-slider-24",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        1010.0,
                        752.0,
                        100.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "prepend slider 23",
                    "varname": "prep_slider_24"
                }
            },
            {
                "box": {
                    "id": "obj-msg-del-24",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        1115.0,
                        752.0,
                        88.0,
                        22.0
                    ],
                    "presentation": 0,
                    "text": "delete_slot 23",
                    "varname": "msg_del_24"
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
                        "obj-key",
                        0
                    ],
                    "destination": [
                        "obj-sel-space",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-sel-space",
                        0
                    ],
                    "destination": [
                        "obj-msg-space-play",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-space-play",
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
                        "obj-plugsync",
                        0
                    ],
                    "destination": [
                        "obj-chg-state",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-chg-state",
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
                        "obj-plugsync",
                        4
                    ],
                    "destination": [
                        "obj-chg-tsig",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-chg-tsig",
                        0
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
                        "obj-plugsync",
                        6
                    ],
                    "destination": [
                        "obj-slim-ticks",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-slim-ticks",
                        0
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
                        "obj-transport",
                        7
                    ],
                    "destination": [
                        "obj-prep-local-ticks",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-local-ticks",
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
                        "obj-js-scanner",
                        4
                    ],
                    "destination": [
                        "obj-delay-preroll",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-delay-preroll",
                        0
                    ],
                    "destination": [
                        "obj-msg-preroll",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-preroll",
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
                        "obj-ui-search",
                        0
                    ],
                    "destination": [
                        "obj-route-search",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-route-search",
                        0
                    ],
                    "destination": [
                        "obj-prep-search-text",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-search-text",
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
                        "obj-ui-search",
                        1
                    ],
                    "destination": [
                        "obj-prep-search-key",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-search-key",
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
                        "obj-ui-search-clear",
                        0
                    ],
                    "destination": [
                        "obj-msg-clear-search",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-clear-search",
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
                        "obj-ui-format",
                        0
                    ],
                    "destination": [
                        "obj-msg-cycle-fmt",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-cycle-fmt",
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
                        "obj-ui-fav",
                        0
                    ],
                    "destination": [
                        "obj-prep-fav",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-fav",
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
                        "obj-ui-dropdown",
                        0
                    ],
                    "destination": [
                        "obj-prep-select",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-select",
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
                        "obj-ui-scan",
                        0
                    ],
                    "destination": [
                        "obj-msg-scan",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-scan",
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
                        "obj-ui-dropzone",
                        0
                    ],
                    "destination": [
                        "obj-prep-drop",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-drop",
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
                        "obj-msg-open-ui",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-open-ui",
                        0
                    ],
                    "destination": [
                        "obj-defer-open",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-defer-open",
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
                        "obj-slim-vparam",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-slim-vparam",
                        0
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
                        "obj-prep-plugged",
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
                        "obj-js-mapper",
                        4
                    ],
                    "destination": [
                        "obj-defer-width",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-defer-width",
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
                        "obj-ui-slider-1",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-1",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-1",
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
                        "obj-ui-del-1",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-1",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-1",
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
                        "obj-ui-slider-2",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-2",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-2",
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
                        "obj-ui-del-2",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-2",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-2",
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
                        "obj-ui-slider-3",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-3",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-3",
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
                        "obj-ui-del-3",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-3",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-3",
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
                        "obj-ui-slider-4",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-4",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-4",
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
                        "obj-ui-del-4",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-4",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-4",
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
                        "obj-ui-slider-5",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-5",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-5",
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
                        "obj-ui-del-5",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-5",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-5",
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
                        "obj-ui-slider-6",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-6",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-6",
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
                        "obj-ui-del-6",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-6",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-6",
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
                        "obj-ui-slider-7",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-7",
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
                        "obj-ui-del-7",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-7",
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
                        "obj-ui-slider-8",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-8",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-8",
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
                        "obj-ui-del-8",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-8",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-8",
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
                        "obj-ui-slider-9",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-9",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-9",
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
                        "obj-ui-del-9",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-9",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-9",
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
                        "obj-ui-slider-10",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-10",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-10",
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
                        "obj-ui-del-10",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-10",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-10",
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
                        "obj-ui-slider-11",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-11",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-11",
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
                        "obj-ui-del-11",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-11",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-11",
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
                        "obj-ui-slider-12",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-12",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-12",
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
                        "obj-ui-del-12",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-12",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-12",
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
                        "obj-ui-slider-13",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-13",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-13",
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
                        "obj-ui-del-13",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-13",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-13",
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
                        "obj-ui-slider-14",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-14",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-14",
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
                        "obj-ui-del-14",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-14",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-14",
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
                        "obj-ui-slider-15",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-15",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-15",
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
                        "obj-ui-del-15",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-15",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-15",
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
                        "obj-ui-slider-16",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-16",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-16",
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
                        "obj-ui-del-16",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-16",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-16",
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
                        "obj-ui-slider-17",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-17",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-17",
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
                        "obj-ui-del-17",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-17",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-17",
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
                        "obj-ui-slider-18",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-18",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-18",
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
                        "obj-ui-del-18",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-18",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-18",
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
                        "obj-ui-slider-19",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-19",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-19",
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
                        "obj-ui-del-19",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-19",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-19",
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
                        "obj-ui-slider-20",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-20",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-20",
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
                        "obj-ui-del-20",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-20",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-20",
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
                        "obj-ui-slider-21",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-21",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-21",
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
                        "obj-ui-del-21",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-21",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-21",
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
                        "obj-ui-slider-22",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-22",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-22",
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
                        "obj-ui-del-22",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-22",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-22",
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
                        "obj-ui-slider-23",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-23",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-23",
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
                        "obj-ui-del-23",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-23",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-23",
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
                        "obj-ui-slider-24",
                        0
                    ],
                    "destination": [
                        "obj-prep-slider-24",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-prep-slider-24",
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
                        "obj-ui-del-24",
                        0
                    ],
                    "destination": [
                        "obj-msg-del-24",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-msg-del-24",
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
            "obj-ui-fav": [
                "Favorite Plugin",
                "Fav",
                0
            ],
            "obj-ui-format": [
                "Format Filter",
                "Fmt",
                0
            ],
            "obj-ui-search-clear": [
                "Clear Search",
                "ClrS",
                0
            ],
            "obj-ui-scan": [
                "Rescan Plugins",
                "Scan",
                0
            ],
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
            "obj-ui-slider-1": [
                "Map 1",
                "Map 1",
                0
            ],
            "obj-ui-del-1": [
                "Delete Map 1",
                "Del 1",
                0
            ],
            "obj-ui-slider-2": [
                "Map 2",
                "Map 2",
                0
            ],
            "obj-ui-del-2": [
                "Delete Map 2",
                "Del 2",
                0
            ],
            "obj-ui-slider-3": [
                "Map 3",
                "Map 3",
                0
            ],
            "obj-ui-del-3": [
                "Delete Map 3",
                "Del 3",
                0
            ],
            "obj-ui-slider-4": [
                "Map 4",
                "Map 4",
                0
            ],
            "obj-ui-del-4": [
                "Delete Map 4",
                "Del 4",
                0
            ],
            "obj-ui-slider-5": [
                "Map 5",
                "Map 5",
                0
            ],
            "obj-ui-del-5": [
                "Delete Map 5",
                "Del 5",
                0
            ],
            "obj-ui-slider-6": [
                "Map 6",
                "Map 6",
                0
            ],
            "obj-ui-del-6": [
                "Delete Map 6",
                "Del 6",
                0
            ],
            "obj-ui-slider-7": [
                "Map 7",
                "Map 7",
                0
            ],
            "obj-ui-del-7": [
                "Delete Map 7",
                "Del 7",
                0
            ],
            "obj-ui-slider-8": [
                "Map 8",
                "Map 8",
                0
            ],
            "obj-ui-del-8": [
                "Delete Map 8",
                "Del 8",
                0
            ],
            "obj-ui-slider-9": [
                "Map 9",
                "Map 9",
                0
            ],
            "obj-ui-del-9": [
                "Delete Map 9",
                "Del 9",
                0
            ],
            "obj-ui-slider-10": [
                "Map 10",
                "Map 10",
                0
            ],
            "obj-ui-del-10": [
                "Delete Map 10",
                "Del 10",
                0
            ],
            "obj-ui-slider-11": [
                "Map 11",
                "Map 11",
                0
            ],
            "obj-ui-del-11": [
                "Delete Map 11",
                "Del 11",
                0
            ],
            "obj-ui-slider-12": [
                "Map 12",
                "Map 12",
                0
            ],
            "obj-ui-del-12": [
                "Delete Map 12",
                "Del 12",
                0
            ],
            "obj-ui-slider-13": [
                "Map 13",
                "Map 13",
                0
            ],
            "obj-ui-del-13": [
                "Delete Map 13",
                "Del 13",
                0
            ],
            "obj-ui-slider-14": [
                "Map 14",
                "Map 14",
                0
            ],
            "obj-ui-del-14": [
                "Delete Map 14",
                "Del 14",
                0
            ],
            "obj-ui-slider-15": [
                "Map 15",
                "Map 15",
                0
            ],
            "obj-ui-del-15": [
                "Delete Map 15",
                "Del 15",
                0
            ],
            "obj-ui-slider-16": [
                "Map 16",
                "Map 16",
                0
            ],
            "obj-ui-del-16": [
                "Delete Map 16",
                "Del 16",
                0
            ],
            "obj-ui-slider-17": [
                "Map 17",
                "Map 17",
                0
            ],
            "obj-ui-del-17": [
                "Delete Map 17",
                "Del 17",
                0
            ],
            "obj-ui-slider-18": [
                "Map 18",
                "Map 18",
                0
            ],
            "obj-ui-del-18": [
                "Delete Map 18",
                "Del 18",
                0
            ],
            "obj-ui-slider-19": [
                "Map 19",
                "Map 19",
                0
            ],
            "obj-ui-del-19": [
                "Delete Map 19",
                "Del 19",
                0
            ],
            "obj-ui-slider-20": [
                "Map 20",
                "Map 20",
                0
            ],
            "obj-ui-del-20": [
                "Delete Map 20",
                "Del 20",
                0
            ],
            "obj-ui-slider-21": [
                "Map 21",
                "Map 21",
                0
            ],
            "obj-ui-del-21": [
                "Delete Map 21",
                "Del 21",
                0
            ],
            "obj-ui-slider-22": [
                "Map 22",
                "Map 22",
                0
            ],
            "obj-ui-del-22": [
                "Delete Map 22",
                "Del 22",
                0
            ],
            "obj-ui-slider-23": [
                "Map 23",
                "Map 23",
                0
            ],
            "obj-ui-del-23": [
                "Delete Map 23",
                "Del 23",
                0
            ],
            "obj-ui-slider-24": [
                "Map 24",
                "Map 24",
                0
            ],
            "obj-ui-del-24": [
                "Delete Map 24",
                "Del 24",
                0
            ],
            "obj-vst": [
                "Hosted Plugin",
                "Hosted Plugin",
                0
            ],
            "obj-pattr-map": [
                "Map State",
                "Map State",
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
