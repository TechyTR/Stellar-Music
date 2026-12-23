import QtQuick
import Qt.labs.settings

QtObject {
    id: root

    property Settings stored: Settings {
        category: "StellarMusic"
        property string themeName: "Stellar Aurora"
        property string accentColor: "#70C99B"
        property bool optimizationMode: true
        property bool backgroundPlayback: true
        property string nowBarStyle: "Stellar Island"
        property string iconStyle: "Stellar Star"
        property string sticker: "Yok"
        property real stickerScale: 1.0
        property real stickerX: 0.84
        property real stickerY: 0.12
        property string language: "tr"
        property bool ambientLight: false
        property bool reducedMotion: false
    }

    property string themeName: stored.themeName
    property string accentColor: stored.accentColor
    property bool optimizationMode: stored.optimizationMode
    property bool backgroundPlayback: stored.backgroundPlayback
    property string nowBarStyle: stored.nowBarStyle
    property string iconStyle: stored.iconStyle
    property string sticker: stored.sticker
    property real stickerScale: stored.stickerScale
    property real stickerX: stored.stickerX
    property real stickerY: stored.stickerY
    property string language: stored.language
    property bool ambientLight: stored.ambientLight
    property bool reducedMotion: stored.reducedMotion

    onThemeNameChanged: stored.themeName = themeName
    onAccentColorChanged: stored.accentColor = accentColor
    onOptimizationModeChanged: stored.optimizationMode = optimizationMode
    onBackgroundPlaybackChanged: stored.backgroundPlayback = backgroundPlayback
    onNowBarStyleChanged: stored.nowBarStyle = nowBarStyle
    onIconStyleChanged: stored.iconStyle = iconStyle
    onStickerChanged: stored.sticker = sticker
    onStickerScaleChanged: stored.stickerScale = stickerScale
    onStickerXChanged: stored.stickerX = stickerX
    onStickerYChanged: stored.stickerY = stickerY
    onLanguageChanged: stored.language = language
    onAmbientLightChanged: stored.ambientLight = ambientLight
    onReducedMotionChanged: stored.reducedMotion = reducedMotion
}
