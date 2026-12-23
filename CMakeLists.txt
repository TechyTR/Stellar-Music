cmake_minimum_required(VERSION 3.21)

project(StellarMusic
    VERSION 0.1.0
    DESCRIPTION "Stellar Music — Aurora Glass desktop music player"
    LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.6 REQUIRED COMPONENTS
    Quick
    QuickControls2
    ShaderTools
)

qt_standard_project_setup(REQUIRES 6.6)

qt_add_executable(stellar-music
    src/main.cpp
)

qt_add_qml_module(stellar-music
    URI StellarMusic
    VERSION 1.0
    QML_FILES
        Main.qml
        components/TouchlightField.qml
        components/GlassDock.qml
        pages/DiscoverPage.qml
        pages/LibraryPage.qml
        pages/SettingsPage.qml
)

qt_add_shaders(stellar-music "stellar_shaders"
    PREFIX "/qt/qml/StellarMusic/shaders"
    FILES
        shaders/touchlight.frag
        shaders/liquid.frag
)

target_link_libraries(stellar-music PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
)

if(UNIX AND NOT APPLE)
    install(TARGETS stellar-music
        RUNTIME DESTINATION bin
    )
endif()
