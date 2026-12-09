cmake_minimum_required(VERSION 3.20)
project(PitikappWindowsControls LANGUAGES CXX)

find_package(Qt6 6.7.3 REQUIRED COMPONENTS Core Qml Widgets)

qt_standard_project_setup()
set(CMAKE_AUTORCC ON)

set(PITIKAPP_LIBRARY_DIR "${CMAKE_CURRENT_SOURCE_DIR}/vendor/PitikappPluginLibrary")

qt_add_library(PitikappWindowsControls SHARED
    src/WindowsControlsPlugin.cpp
    src/ControlModuleInstance.cpp
    src/ControlModuleInstanceData.cpp
    src/WirelessBatteryModuleInstance.cpp
    src/WirelessBatteryModuleInstanceData.cpp
    src/NowPlayingModuleInstance.cpp
    src/NowPlayingModuleInstanceData.cpp
    src/NowPlayingMediaWorker.cpp
    src/NowPlayingMediaWorker.h
    src/ClockModuleInstanceData.cpp
    src/ClockModuleInstance.cpp
    resources.qrc
)

set_target_properties(PitikappWindowsControls PROPERTIES
    OUTPUT_NAME "plugin"
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/pitikapp_windows_controls"
    RUNTIME_OUTPUT_DIRECTORY_DEBUG "${CMAKE_BINARY_DIR}/pitikapp_windows_controls"
    RUNTIME_OUTPUT_DIRECTORY_RELEASE "${CMAKE_BINARY_DIR}/pitikapp_windows_controls"
    RUNTIME_OUTPUT_DIRECTORY_RELWITHDEBINFO "${CMAKE_BINARY_DIR}/pitikapp_windows_controls"
    RUNTIME_OUTPUT_DIRECTORY_MINSIZEREL "${CMAKE_BINARY_DIR}/pitikapp_windows_controls"
)

target_include_directories(PitikappWindowsControls PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}/src"
    "${PITIKAPP_LIBRARY_DIR}"
)

target_link_directories(PitikappWindowsControls PRIVATE "${PITIKAPP_LIBRARY_DIR}")
target_compile_features(PitikappWindowsControls PRIVATE cxx_std_17)
target_compile_definitions(PitikappWindowsControls PRIVATE PITIKAPP_PLUGIN_LIB)

target_link_libraries(PitikappWindowsControls PRIVATE
    Qt::Core
    Qt::Qml
    Qt::Widgets
    pitikappPlugin
    User32
    ole32
    uuid
    dxva2
    WindowsApp
)
