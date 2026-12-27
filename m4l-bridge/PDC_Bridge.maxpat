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
            100.0,
            100.0,
            640.0,
            480.0
        ],
        "bglocked": 0,
        "openinpresentation": 1,
        "default_fontsize": 11.0,
        "default_fontface": 0,
        "default_fontname": "Ableton Sans Medium",
        "gridonopen": 1,
        "gridsize": [
            15.0,
            15.0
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
        "devicewidth": 168.0,
        "description": "Scans Ableton Live Object Model PDC latencies and broadcasts /pdc <Bridge_ID> <latency_ms> over UDP.",
        "digest": "Universal Ableton PDC Bridge",
        "tags": "pdc latency bridge ableton",
        "style": "",
        "subpatcher_template": "",
        "assistshowspatchername": 0,
        "boxes": [
            {
                "box": {
                    "id": "obj-1",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "outlettype": [
                        "signal",
                        "signal"
                    ],
                    "patching_rect": [
                        30.0,
                        30.0,
                        55.0,
                        22.0
                    ],
                    "text": "plugin~",
                    "varname": "audio_in"
                }
            },
            {
                "box": {
                    "id": "obj-2",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "outlettype": [
                        "signal",
                        "signal"
                    ],
                    "patching_rect": [
                        30.0,
                        90.0,
                        55.0,
                        22.0
                    ],
                    "text": "plugout~",
                    "varname": "audio_out"
                }
            },
            {
                "box": {
                    "id": "obj-3",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "bang",
                        "bang"
                    ],
                    "patching_rect": [
                        140.0,
                        30.0,
                        88.0,
                        22.0
                    ],
                    "text": "live.thisdevice",
                    "varname": "live_thisdevice"
                }
            },
            {
                "box": {
                    "id": "obj-4",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        140.0,
                        70.0,
                        35.0,
                        22.0
                    ],
                    "text": "init",
                    "varname": "msg_init"
                }
            },
            {
                "box": {
                    "activebgcolor": [
                        0.18,
                        0.2,
                        0.25,
                        1.0
                    ],
                    "activebgoncolor": [
                        0.96,
                        0.62,
                        0.04,
                        1.0
                    ],
                    "activetextcolor": [
                        0.95,
                        0.96,
                        0.98,
                        1.0
                    ],
                    "activetextoncolor": [
                        0.09,
                        0.09,
                        0.11,
                        1.0
                    ],
                    "appearance": 1,
                    "bgcolor": [
                        0.16,
                        0.17,
                        0.21,
                        1.0
                    ],
                    "bordercolor": [
                        0.28,
                        0.3,
                        0.36,
                        1.0
                    ],
                    "fontface": 1,
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 10.5,
                    "id": "obj-5",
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
                        250.0,
                        30.0,
                        76.0,
                        24.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        14.0,
                        102.0,
                        140.0,
                        24.0
                    ],
                    "rounded": 4.0,
                    "saved_attribute_attributes": {
                        "valueof": {
                            "parameter_enum": [
                                "val1",
                                "val2"
                            ],
                            "parameter_invisible": 2,
                            "parameter_longname": "Rescan",
                            "parameter_mmax": 1,
                            "parameter_shortname": "Rescan",
                            "parameter_type": 2
                        }
                    },
                    "text": "Rescan",
                    "texton": "Rescanning",
                    "varname": "rescan_btn"
                }
            },
            {
                "box": {
                    "id": "obj-6",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        250.0,
                        70.0,
                        48.0,
                        22.0
                    ],
                    "text": "rescan",
                    "varname": "msg_rescan"
                }
            },
            {
                "box": {
                    "id": "obj-7",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        ""
                    ],
                    "patching_rect": [
                        140.0,
                        120.0,
                        130.0,
                        22.0
                    ],
                    "saved_object_attributes": {
                        "filename": "pdc_scanner.js",
                        "parameter_enable": 0
                    },
                    "text": "js pdc_scanner.js",
                    "varname": "pdc_scanner_js"
                }
            },
            {
                "box": {
                    "id": "obj-8",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        140.0,
                        180.0,
                        155.0,
                        22.0
                    ],
                    "text": "udpsend 127.0.0.1 47110",
                    "varname": "udp_sender"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.12,
                        0.13,
                        0.16,
                        1.0
                    ],
                    "id": "obj-9",
                    "ignoreclick": 1,
                    "maxclass": "led",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offcolor": [
                        0.96,
                        0.62,
                        0.04,
                        1.0
                    ],
                    "oncolor": [
                        0.13,
                        0.77,
                        0.37,
                        1.0
                    ],
                    "outlettype": [
                        "int"
                    ],
                    "parameter_enable": 0,
                    "patching_rect": [
                        320.0,
                        180.0,
                        24.0,
                        24.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        14.0,
                        44.0,
                        16.0,
                        16.0
                    ],
                    "varname": "status_led"
                }
            },
            {
                "box": {
                    "id": "obj-10",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "bang",
                        "bang",
                        ""
                    ],
                    "patching_rect": [
                        365.0,
                        180.0,
                        65.0,
                        22.0
                    ],
                    "text": "select 1 0",
                    "varname": "status_select"
                }
            },
            {
                "box": {
                    "id": "obj-11",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        365.0,
                        220.0,
                        68.0,
                        22.0
                    ],
                    "text": "set Active",
                    "varname": "msg_status_active"
                }
            },
            {
                "box": {
                    "id": "obj-12",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        445.0,
                        220.0,
                        88.0,
                        22.0
                    ],
                    "text": "set Scanning...",
                    "varname": "msg_status_scanning"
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
                    "patching_rect": [
                        365.0,
                        265.0,
                        110.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        36.0,
                        42.0,
                        118.0,
                        20.0
                    ],
                    "text": "Scanning...",
                    "textcolor": [
                        0.9,
                        0.91,
                        0.94,
                        1.0
                    ],
                    "varname": "status_label"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Medium",
                    "fontsize": 10.5,
                    "id": "obj-14",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        250.0,
                        265.0,
                        100.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        14.0,
                        70.0,
                        140.0,
                        20.0
                    ],
                    "text": "0 wrappers",
                    "textcolor": [
                        0.64,
                        0.67,
                        0.74,
                        1.0
                    ],
                    "varname": "wrapper_count_label"
                }
            },
            {
                "box": {
                    "fontface": 1,
                    "fontname": "Ableton Sans Bold",
                    "fontsize": 11.0,
                    "id": "obj-16",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        265.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        14.0,
                        10.0,
                        140.0,
                        20.0
                    ],
                    "text": "PDC BRIDGE",
                    "textcolor": [
                        0.96,
                        0.97,
                        0.99,
                        1.0
                    ],
                    "varname": "title_label"
                }
            },
            {
                "box": {
                    "angle": 270.0,
                    "bgcolor": [
                        0.22,
                        0.24,
                        0.29,
                        1.0
                    ],
                    "border": 0,
                    "id": "obj-17",
                    "maxclass": "panel",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        30.0,
                        295.0,
                        140.0,
                        2.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        14.0,
                        32.0,
                        140.0,
                        1.0
                    ],
                    "proportion": 0.5,
                    "rounded": 0,
                    "varname": "header_divider"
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
                    "patching_rect": [
                        30.0,
                        310.0,
                        140.0,
                        18.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        14.0,
                        140.0,
                        140.0,
                        18.0
                    ],
                    "text": "UDP 127.0.0.1:47110",
                    "textcolor": [
                        0.46,
                        0.49,
                        0.56,
                        1.0
                    ],
                    "varname": "udp_info_label"
                }
            },
            {
                "box": {
                    "angle": 270.0,
                    "background": 1,
                    "bgcolor": [
                        0.11,
                        0.12,
                        0.15,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.22,
                        0.24,
                        0.29,
                        1.0
                    ],
                    "id": "obj-15",
                    "maxclass": "panel",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        15.0,
                        250.0,
                        168.0,
                        169.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        0.0,
                        0.0,
                        168.0,
                        169.0
                    ],
                    "proportion": 0.5,
                    "rounded": 6,
                    "varname": "bg_panel"
                }
            }
        ],
        "lines": [
            {
                "patchline": {
                    "source": [
                        "obj-1",
                        0
                    ],
                    "destination": [
                        "obj-2",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-1",
                        1
                    ],
                    "destination": [
                        "obj-2",
                        1
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-3",
                        0
                    ],
                    "destination": [
                        "obj-4",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-4",
                        0
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-5",
                        0
                    ],
                    "destination": [
                        "obj-6",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-6",
                        0
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-7",
                        0
                    ],
                    "destination": [
                        "obj-8",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-7",
                        1
                    ],
                    "destination": [
                        "obj-9",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-7",
                        1
                    ],
                    "destination": [
                        "obj-10",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-10",
                        0
                    ],
                    "destination": [
                        "obj-11",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-10",
                        1
                    ],
                    "destination": [
                        "obj-12",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-11",
                        0
                    ],
                    "destination": [
                        "obj-13",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-12",
                        0
                    ],
                    "destination": [
                        "obj-13",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-7",
                        2
                    ],
                    "destination": [
                        "obj-14",
                        0
                    ]
                }
            }
        ],
        "parameters": {
            "obj-5": [
                "Rescan",
                "Rescan",
                0
            ]
        },
        "dependency_cache": [
            {
                "name": "pdc_scanner.js",
                "bootpath": ".",
                "type": "TEXT",
                "implicit": 1
            }
        ],
        "autosave": 0
    }
}
