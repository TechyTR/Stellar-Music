# Stellar Packages

Stellar Packages are optional, versioned extensions for Stellar Music.

Packages are declarative and must not execute arbitrary scripts. The application will validate each manifest, supported package type, compatibility range and asset paths before enabling a package.

## Package types

- `visualizer`: audio-reactive visualizer presets and their visual assets.
- Future types may include themes, Now Bar layouts and interface effects.

## Install model

A package is a directory containing a `manifest.json` and only the assets permitted by its package type. The app will eventually support importing a package archive, previewing it, enabling/disabling it and removing it.

Do not treat a manifest in this repository as proof that the current app already has an installer. Runtime loading and the in-app package manager are separate implementation stages.
