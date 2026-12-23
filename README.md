# Stellar Music — Aurora Glass

Stellar Music is a standalone desktop music player with a custom visual language called **Aurora Glass**.

This repository is intentionally separate from the previous Stellar Center music page. The application is built with Qt Quick/QML, C++20, GLSL shaders and CMake.

## What's implemented

### Aurora Glass interface
- Three destinations: Menü, Kütüphane and Ayarlar.
- A liquid-style navigation capsule with long-press dragging, a stretched connector and spring settling.
- A shader-rendered background glow that follows the pointer.
- A separate tap ripple that blooms at the click position and fades away.
- A reduced-motion switch for the dock animation.

### Music discovery and offline library
- Search the Jamendo catalogue by track, album, artist or tags.
- Preview catalogue tracks while online.
- Download only tracks for which the provider explicitly enables downloads and returns a Creative Commons licence URL.
- Keep the artist, source, track URL and licence URL beside each local audio file.
- Play saved files without an internet connection.
- Save the catalogue manifest and music files to the guest user's persistent application-data directory.
- Limit a starter-pack operation to 512 MB and each individual file to 80 MB.

The catalogue screen is not a substitute for licensed commercial streaming services. Tracks are independent releases, and their Creative Commons conditions vary. Stellar Music preserves the licence URL and attribution metadata so those conditions remain visible in the local archive.

## Technology

- Qt 6.4+
- C++20
- Qt Quick / QML
- GLSL 4.40, compiled to Qt Shader Packs
- Qt Network
- Qt Multimedia
- CMake 3.21+

## Linux build

On Ubuntu 24.04, install the build dependencies:

    sudo apt update
    sudo apt install -y \
      build-essential cmake ninja-build \
      qt6-base-dev qt6-declarative-dev \
      qt6-shadertools-dev qt6-multimedia-dev \
      qt6-tools-dev qt6-tools-dev-tools \
      qml6-module-qtquick \
      qml6-module-qtquick-layouts \
      qml6-module-qtquick-controls

Configure and compile:

    cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
    cmake --build build --parallel

Launch:

    ./build/stellar-music

## First-time music setup

1. Connect to the internet.
2. Create a Jamendo developer application and obtain its Client ID from the [Jamendo Developer Portal](https://devportal.jamendo.com/).
3. Open Ayarlar, paste the Client ID and choose the music styles you want.
4. Start the offline starter-pack preparation. The default is 24 tracks; the selector can be adjusted before starting.
5. Open Kütüphane to search, preview and play your saved music.

The Client ID is saved in the local application settings and is not committed to this repository. A production build must use its own registered Client ID. Jamendo's API requires a Client ID for requests; the API response also exposes a per-track download permission field. Stellar Music checks that permission and the Creative Commons licence URL before allowing a download.

The download flow is intentionally opt-in: the app first asks for your preferred styles and pack size rather than downloading a large, unwanted collection in the background.

## Preparing a virtual machine for offline use

The local music directory is stored under Qt's AppLocalDataLocation, in a subfolder named OfflineLibrary. On a typical Linux guest this is inside the guest user's local share data directory.

For school use:
1. Complete the first-time setup while the VM has internet access.
2. Wait until the offline tracks appear in Kütüphane.
3. Close Stellar Music and shut down the guest cleanly.
4. Export or copy the entire virtual machine, including its virtual disk. The downloaded music and settings live inside the guest disk; copying only the executable will not include them.
5. Start that same VM at school. Local tracks are read from disk, so playback does not need internet.

Keep a backup of the VM before making major changes. If you move the offline library to a different guest installation, copy the OfflineLibrary folder and its library.json manifest together.

## Project layout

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
        ├── main.cpp
        ├── MusicLibraryService.cpp
        └── MusicLibraryService.h

## Current limitations

- Jamendo is the first catalogue adapter. Additional openly licensed catalogues can be added behind the same provider interface.
- Recommendations currently use selected tags and the provider's search relevance. Personalised ranking based on listening history is a later milestone.
- Downloaded files are stored locally with a JSON manifest; a dedicated library database, artwork cache and export/import package are planned.
- The glass dock uses a custom shader and an animated connector. Stronger background refraction will require a captured scene texture and a later shader pass.
- The first Linux CI workflow compiles the application. It does not yet perform interactive GUI or audio-device tests.

## Licence

The application source is licensed under GNU GPL v3. See LICENSE.

Music files remain under the licences selected by their respective artists and are not part of the application's source licence.
