cmake_minimum_required(VERSION 3.22)

project(AbletonPDCWrapper
    VERSION 1.0.0
    DESCRIPTION "Universal Ableton PDC Wrapper & Max for Live Bridge"
    LANGUAGES C CXX
)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Export compile commands for tooling/IDE support
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Options
option(PDC_WRAPPER_BUILD_TESTS "Build C++ unit tests for PDC_Wrapper core modules" ON)

# Fetch JUCE 8 automatically (no manual SDK download required)
include(FetchContent)
FetchContent_Declare(
    JUCE
    GIT_REPOSITORY https://github.com/juce-framework/JUCE.git
    GIT_TAG        8.0.15
    GIT_SHALLOW    TRUE
)
FetchContent_MakeAvailable(JUCE)

if(PDC_WRAPPER_BUILD_TESTS)
    enable_testing()
endif()

add_subdirectory(vst3-wrapper)
