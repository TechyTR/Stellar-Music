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
- Keep artist, source, track URL, licence URL and concise licence label beside each local audio file.
- Balance the starter selection across each chosen genre and avoid repeatedly selecting the same artist where the catalogue supports it.
- Cache album artwork locally so saved tracks retain their covers offline.
- Play saved files without an internet connection.
- Automatically continue to the next track when a playlist track ends.
- Shuffle the active playback queue without immediately repeating the current track.
- Adjust playback volume from the mini player; the selected level persists between launches.
- Search the offline archive by track, artist or album, and sort it by artist or title.
- Save the catalogue manifest and media files to the guest user's persistent application-data directory.
- Persist the preferred genres between application launches.
- Limit a starter-pack operation to 512 MB and each individual audio file to 80 MB.

Jamendo is an independent-music catalogue, not a mirror of Spotify or YouTube Music. It does not promise that mainstream commercial releases will be available. Creative Commons conditions differ by track; Stellar Music keeps the licence URL and attribution information with every saved item. Only artist-authorized downloads with a Creative Commons licence URL are accepted by the offline downloader.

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
      qml6-module-qtquick-window \
      qml6-module-qtquick-layouts \
      qml6-module-qtquick-controls qml6-module-qt-labs-settings \
      qml6-module-qtmultimedia \
      qml6-module-qtqml-workerscript

Configure and compile:

    cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
    cmake --build build --parallel

Launch:

    ./build/stellar-music

## Installing on Pardus ETAP 23

The recommended installer is the Debian package:

    Stellar-Music-1.2.1-amd64.deb

Download the `.deb` from the GitHub Actions artifact or GitHub Release, then open it on the ETAP desktop and choose **Install** in the package installer. The package registers Stellar Music in the application menu and installs its icon. Its Debian dependencies are declared in the package metadata so the package manager can resolve them.

Terminal installation is also available if permitted by the school's device policy:

    sudo apt install ./Stellar-Music-1.2.1-amd64.deb

The package targets 64-bit Debian-compatible systems (amd64). The CI build does not replace a real ETAP 23 device test; audio output, touch input, Qt runtime availability and menu integration must still be verified on the target board. The portable tar.gz archive remains available as an alternative, but is not the recommended school installation method.

## First-time music setup

1. Connect to the internet.
2. Create a Jamendo developer application and obtain its Client ID from the [Jamendo Developer Portal](https://devportal.jamendo.com/).
3. Open Ayarlar, paste the Client ID and choose the music styles you want.
4. Press **Tercihlerini kaydet ve otomatik indir**. The default is 24 tracks; the selector can be adjusted before starting.
5. Open Kütüphane to search, preview and play saved music.

The Client ID is saved in the local application settings and is not committed to this repository. Every Jamendo API call requires a Client ID. Stellar Music also checks Jamendo's per-track download permission and the Creative Commons licence URL before downloading a track.

The download flow is intentionally opt-in: you choose the genres and pack size before the first download. Each selected genre is queried separately so one genre does not dominate the entire starter pack.

## Preparing a virtual machine for offline use

The local music directory is stored under Qt's AppLocalDataLocation, in a subfolder named OfflineLibrary. On a typical Linux guest this is inside the guest user's local share data directory. The manifest stores relative media filenames, so the folder can be copied to another guest installation without depending on the old absolute path.

For school use:

1. Complete the first-time setup while the VM has internet access.
2. Wait until the offline tracks and their covers appear in Kütüphane.
3. Close Stellar Music and shut down the guest cleanly.
4. Export or copy the entire virtual machine, including its virtual disk. The downloaded music, covers and settings live inside the guest disk; copying only the executable will not include them.
5. Start that same VM at school. Local tracks and cached covers are read from disk, so playback does not need internet.

Keep a backup of the VM before making major changes. To move just the music archive to another installation, copy the entire OfflineLibrary folder, including its library.json manifest.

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

- Jamendo is the first catalogue adapter. Additional openly licensed catalogues can be added behind a provider interface in a later milestone.
- Recommendations currently use selected genres and Jamendo's search relevance. Personalised ranking based on listening history is a later milestone.
- The offline manifest is JSON-based. A dedicated library database and a one-click export/import archive are planned.
- The glass dock uses a custom shader and an animated connector. Stronger background refraction will require a captured scene texture and a later shader pass.
- CI compiles the application. Interactive GUI, touch-device and real audio-device tests are not yet part of the workflow.

## Licence

The application source is licensed under GNU GPL v3. See LICENSE.

Music files remain under the licences selected by their respective artists and are not part of the application's source licence.
