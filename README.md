# Stellar Music — Aurora Glass

Stellar Music is a standalone desktop music player being built around a custom visual language: **Aurora Glass**.

The first implementation milestone establishes the Qt Quick interface and its two signature interaction systems:

- A shader-rendered background light that follows the pointer and fades smoothly when it leaves.
- A separate tap ripple that blooms at the exact click position, then dissolves.
- A three-destination liquid navigation dock: Menü, Kütüphane, Ayarlar.
- Long-press dragging that stretches the selected glass capsule, draws a fluid connector, tracks the pointer, and elastically settles on release.

This repository is a fresh application, not a copy of the previous Stellar Center page.

## Technology

- Qt 6.6+
- C++20
- Qt Quick / QML
- GLSL 4.40 shaders compiled to Qt Shader Packs
- CMake 3.21+

## Build on Linux

Install the Qt development packages for your distribution. On Ubuntu 24.04, the package set is:

```bash
sudo apt update
sudo apt install -y \
  build-essential cmake ninja-build \
  qt6-base-dev qt6-declarative-dev \
  qt6-shadertools-dev qt6-tools-dev qt6-tools-dev-tools \
  qml6-module-qtquick \
  qml6-module-qtquick-layouts \
  qml6-module-qtquick-controls
```

Configure and build:

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

Run:

```bash
./build/stellar-music
```

## Project layout

```text
.
├── CMakeLists.txt
├── Main.qml
├── components/
│   ├── GlassDock.qml
│   └── TouchlightField.qml
├── pages/
│   ├── DiscoverPage.qml
│   ├── LibraryPage.qml
│   └── SettingsPage.qml
├── shaders/
│   ├── liquid.frag
│   └── touchlight.frag
└── src/
    └── main.cpp
```

## Current milestone

The current branch is an interactive visual foundation. The library entries are presentation placeholders; audio scanning, metadata indexing, playback, queue management, playlists, persistence, and a full-screen player are not implemented yet.

The glass treatment currently uses custom procedural shaders and layered translucent surfaces. A later rendering pass can add captured-background sampling for stronger refraction and distortion without pretending that a translucent blur alone is physical glass.

## License

GNU General Public License v3.0. See [LICENSE](LICENSE).
