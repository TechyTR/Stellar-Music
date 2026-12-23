# Visualizer Packs

Visualizer packs extend the player with selectable audio visualizations.

## Initial renderer targets

- Spectrum bars
- Circular spectrum
- Waveform
- Minimal pulse

The first implementation should use a small, fixed set of built-in renderers. Pack manifests may configure colors, bar count, spacing, sensitivity and animation style, but must not provide executable QML, JavaScript, native libraries or shaders.

## Audio data requirement

A visualization is only genuinely audio-reactive when it receives measured playback data. The current player does not yet expose an audio spectrum or waveform stream to QML. Until an audio-analysis backend is implemented and tested, preview animations must be labelled as previews and must not be presented as live audio analysis.

## Compatibility

- Package type: `visualizer`
- Manifest format: `1`
- Minimum app version: `1.1.0`
