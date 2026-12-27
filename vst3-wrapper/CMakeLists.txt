# ==============================================================================
# PDC_Wrapper VST3 Plugin Target
# ==============================================================================

set(PDC_WRAPPER_CORE_SOURCES
    Source/UdpLatencyReceiver.h
    Source/UdpLatencyReceiver.cpp
    Source/ShiftedPlayHead.h
    Source/ShiftedPlayHead.cpp
    Source/PluginHostManager.h
    Source/PluginHostManager.cpp
    Source/ParameterMapper.h
    Source/ParameterMapper.cpp
    Source/PluginProcessor.h
    Source/PluginProcessor.cpp
    Source/PluginEditor.h
    Source/PluginEditor.cpp
)

juce_add_plugin(PDC_Wrapper
    COMPANY_NAME                "PDCBridge"
    COMPANY_WEBSITE             "https://github.com/ableton-pdc-wrapper"
    PLUGIN_MANUFACTURER_CODE    PdcB
    PLUGIN_CODE                 PdcW
    FORMATS                     VST3
    PRODUCT_NAME                "PDC_Wrapper"
    IS_SYNTH                    FALSE
    NEEDS_MIDI_INPUT            TRUE
    NEEDS_MIDI_OUTPUT           TRUE
    IS_MIDI_EFFECT              FALSE
    EDITOR_WANTS_KEYBOARD_FOCUS TRUE
    COPY_PLUGIN_AFTER_BUILD     FALSE
    VST3_CATEGORIES             "Fx" "Tools"
)

target_sources(PDC_Wrapper PRIVATE ${PDC_WRAPPER_CORE_SOURCES})

target_include_directories(PDC_Wrapper PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/Source
)

# Enable VST3 hosting everywhere, plus AU hosting on macOS
if(APPLE)
    set(PDC_ENABLE_AU_HOST 1)
else()
    set(PDC_ENABLE_AU_HOST 0)
endif()

target_compile_definitions(PDC_Wrapper
    PUBLIC
        JUCE_WEB_BROWSER=0
        JUCE_USE_CURL=0
        JUCE_VST3_CAN_REPLACE_VST2=0
        JUCE_MODAL_LOOPS_PERMITTED=0
        JUCE_PLUGINHOST_VST3=1
        JUCE_PLUGINHOST_AU=${PDC_ENABLE_AU_HOST}
        JUCE_REPORT_APP_USAGE=0
)

target_link_libraries(PDC_Wrapper
    PRIVATE
        juce::juce_audio_utils
        juce::juce_audio_processors
        juce::juce_gui_extra
    PUBLIC
        juce::juce_recommended_config_flags
        juce::juce_recommended_lto_flags
        juce::juce_recommended_warning_flags
)

# Ensure Windows sockets library is linked explicitly for SO_REUSEADDR UDP socket
if(WIN32)
    target_compile_definitions(PDC_Wrapper PUBLIC NOMINMAX WIN32_LEAN_AND_MEAN)
    target_link_libraries(PDC_Wrapper PRIVATE ws2_32)
endif()

# ==============================================================================
# Core Unit Test Executable
# ==============================================================================
if(PDC_WRAPPER_BUILD_TESTS)
    juce_add_console_app(PDC_Wrapper_Tests
        PRODUCT_NAME "PDC_Wrapper_Tests"
    )

    target_sources(PDC_Wrapper_Tests PRIVATE
        Tests/WrapperCoreTests.cpp
        Source/UdpLatencyReceiver.cpp
        Source/ShiftedPlayHead.cpp
        Source/ParameterMapper.cpp
    )

    target_include_directories(PDC_Wrapper_Tests PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/Source
    )

    target_compile_definitions(PDC_Wrapper_Tests
        PRIVATE
            JUCE_WEB_BROWSER=0
            JUCE_USE_CURL=0
            JUCE_MODAL_LOOPS_PERMITTED=0
            JUCE_PLUGINHOST_VST3=1
            JUCE_PLUGINHOST_AU=${PDC_ENABLE_AU_HOST}
            JUCE_STANDALONE_APPLICATION=1
    )

    target_link_libraries(PDC_Wrapper_Tests
        PRIVATE
            juce::juce_audio_processors
            juce::juce_core
            juce::juce_events
            juce::juce_recommended_config_flags
            juce::juce_recommended_warning_flags
    )

    if(WIN32)
        target_compile_definitions(PDC_Wrapper_Tests PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
        target_link_libraries(PDC_Wrapper_Tests PRIVATE ws2_32)
    endif()

    add_test(NAME PDC_Wrapper_Core_Tests COMMAND PDC_Wrapper_Tests)
endif()
