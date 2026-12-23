cmake_minimum_required(VERSION 3.21)

project(StellarMusic
    VERSION 1.1.0
    DESCRIPTION "Stellar Music — Aurora Glass desktop music player"
    LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.4 REQUIRED COMPONENTS
    Quick
    QuickControls2
    ShaderTools
    Network
    Multimedia
)

qt_standard_project_setup(REQUIRES 6.4)

set_source_files_properties(components/TouchlightField.qml PROPERTIES
    QT_RESOURCE_ALIAS TouchlightField.qml
)
set_source_files_properties(components/GlassDock.qml PROPERTIES
    QT_RESOURCE_ALIAS GlassDock.qml
)
set_source_files_properties(pages/MenuPage.qml PROPERTIES
    QT_RESOURCE_ALIAS MenuPage.qml
)
set_source_files_properties(pages/LibraryPage.qml PROPERTIES
    QT_RESOURCE_ALIAS LibraryPage.qml
)
set_source_files_properties(pages/SettingsPage.qml PROPERTIES
    QT_RESOURCE_ALIAS SettingsPage.qml
)

qt_add_executable(stellar-music
    src/main.cpp
    src/MusicLibraryService.h
    src/MusicLibraryService.cpp
)

qt_add_qml_module(stellar-music
    URI StellarMusic
    VERSION 1.0
    RESOURCE_PREFIX "/qt/qml"
    QML_FILES
        Main.qml
        Player.qml
        AppState.qml
        i18n.js
        components/TouchlightField.qml
        components/GlassDock.qml
        pages/MenuPage.qml
        pages/LibraryPage.qml
        pages/SettingsPage.qml
    RESOURCES
        Assets/Icon.png
        Assets/boot.mp4
)

qt_add_shaders(stellar-music "stellar_shaders"
    PREFIX "/qt/qml/StellarMusic"
    FILES
        shaders/touchlight.frag
        shaders/liquid.frag
)

target_link_libraries(stellar-music PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Network
    Qt6::Multimedia
)

if(UNIX AND NOT APPLE)
    install(TARGETS stellar-music
        RUNTIME DESTINATION bin
    )
endif()
