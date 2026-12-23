import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Window
import StellarMusic 1.0

Item {
    id: root

    Rectangle {
        anchors.fill: parent
        color: settingsPage.themeName === "Basic" ? "#0B1015"
         : settingsPage.themeName === "Frosted Glass (Beta)" ? "#10161B"
         : settingsPage.themeName === "Liquid Glass (Beta)" ? "#0B1118"
         : "#070C0D"
    }

    property bool pausedForBackground: false


    Component.onCompleted: {
        if (musicService.clientId.trim().length === 0
            && musicService.offlineTracks.length === 0)
            dock.currentIndex = 2;
    }

    TouchlightField {
        anchors.fill: parent
        z: 0
        effectsEnabled: settingsPage.ambientLight && !settingsPage.optimizationMode
    }

    Rectangle {
        anchors.fill: parent
        z: 1
        color: "transparent"
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#10060A0A" }
            GradientStop { position: 0.52; color: "#00070C0D" }
            GradientStop { position: 1.0; color: "#5A030708" }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 62
        anchors.rightMargin: 62
        anchors.topMargin: 38
        anchors.bottomMargin: 152
        spacing: 26
        z: 2

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            spacing: 14

            Rectangle {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38
                radius: 13
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#70C99B" }
                    GradientStop { position: 1.0; color: "#164B3A" }
                }
                Text {
                    anchors.centerIn: parent
                    text: settingsPage.iconStyle === "Orbit" ? "◉" : settingsPage.iconStyle === "Comet" ? "☄" : settingsPage.iconStyle === "Wave" ? "≋" : "✳"
                    color: "#F0FFF5"
                    font.pixelSize: 22
                }
            }

            ColumnLayout {
                spacing: 1
                Text {
                    text: "STELLAR"
                    color: "#EAF5EE"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    font.letterSpacing: 3.0
                }
                Text {
                    text: "M U S I C"
                    color: "#769487"
                    font.pixelSize: 8
                    font.letterSpacing: 2.2
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: "A U R O R A   G L A S S"
                color: "#688176"
                font.pixelSize: 9
                font.letterSpacing: 2.0
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 20
                color: "#344A403C"
            }

            Text {
                text: "1.0  /  MUSIC CORE"
                color: "#70867B"
                font.pixelSize: 9
                font.letterSpacing: 1.1
            }
        }

        StackLayout {
            id: pages
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: dock.currentIndex

            MenuPage {}
            LibraryPage {}
            SettingsPage { id: settingsPage }
        }
    }

    Rectangle {
        id: miniPlayer
        z: 4
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 62
        anchors.rightMargin: 62
        anchors.bottomMargin: 22
        height: 64
        radius: 20
        color: "#B70C1515"
        border.color: settingsPage.themeName === "Basic" ? settingsPage.accentColor : "#315E8270"

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            spacing: 14

            Rectangle {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38
                radius: 10
                color: "#254A3D"
                Text {
                    anchors.centerIn: parent
                    text: "♫"
                    color: "#DDF5E5"
                    font.pixelSize: 19
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3
                Text {
                    text: musicService.currentTitle.length > 0 ? musicService.currentTitle : "Henüz bir parça çalmıyor"
                    color: "#EBF6EE"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                Text {
                    text: musicService.currentArtist.length > 0 ? musicService.currentArtist : "Kütüphanenden bir parça seç"
                    color: "#81998D"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }

            Button {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38
                text: musicService.shuffleEnabled ? "⤨" : "⇄"
                onClicked: musicService.toggleShuffle()
                background: Rectangle {
                    radius: 19
                    color: musicService.shuffleEnabled ? "#315B48" : "#172923"
                    border.color: musicService.shuffleEnabled ? "#719D83" : "#35544740"
                }
                contentItem: Text {
                    text: parent.text
                    color: musicService.shuffleEnabled ? "#F1FFF5" : "#9AB1A3"
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Button {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                text: musicService.playing ? "Ⅱ" : "▶"
                onClicked: musicService.togglePlayback()
                background: Rectangle {
                    radius: 21
                    color: settingsPage.themeName === "Basic" ? settingsPage.accentColor : "#315B48"
                    border.color: settingsPage.themeName === "Basic" ? settingsPage.accentColor : "#719D83"
                }
                contentItem: Text {
                    text: parent.text
                    color: "#F1FFF5"
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Text {
                text: "♪"
                color: "#9AB1A3"
                font.pixelSize: 16
                verticalAlignment: Text.AlignVCenter
            }

            Slider {
                Layout.preferredWidth: 112
                Layout.preferredHeight: 34
                from: 0
                to: 1
                value: musicService.volume
                onMoved: musicService.setVolume(value)
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 28
                color: "#28463A35"
            }

            Text {
                Layout.preferredWidth: 210
                text: musicService.status
                color: "#8EAA9B"
                font.pixelSize: 10
                elide: Text.ElideRight
            }
        }
    }

    Text {
        id: customSticker
        z: 6
        visible: settingsPage.sticker !== "Yok"
        text: settingsPage.sticker
        color: settingsPage.accentColor
        font.pixelSize: 30 * settingsPage.stickerScale
        x: Math.max(0, Math.min(root.width - width, root.width * settingsPage.stickerX))
        y: Math.max(0, Math.min(root.height - height, root.height * settingsPage.stickerY))
        opacity: 0.9
        property real dragStartX: 0
        property real dragStartY: 0
        DragHandler {
            target: null
            onActiveChanged: {
                if (active) {
                    customSticker.dragStartX = customSticker.x;
                    customSticker.dragStartY = customSticker.y;
                }
            }
            onTranslationChanged: {
                settingsPage.stickerX = Math.max(0.0, Math.min(1.0, (customSticker.dragStartX + translation.x) / Math.max(1, root.width)));
                settingsPage.stickerY = Math.max(0.0, Math.min(1.0, (customSticker.dragStartY + translation.y) / Math.max(1, root.height)));
            }
        }
    }

    GlassDock {
        id: dock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 104
        z: 5
        reducedMotion: settingsPage.reducedMotion || settingsPage.optimizationMode
    }

    Window {
        id: nowBar
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        modality: Qt.NonModal
        transientParent: null
        width: settingsPage.nowBarStyle === "Dynamic Island" ? 360 : settingsPage.nowBarStyle === "Xiaomi Island" ? 390 : 430
        height: settingsPage.nowBarStyle === "Kompakt" ? 58 : expanded ? 142 : 70
        x: Screen.width / 2 - width / 2
        y: 14
        color: "transparent"
        visible: root.Window.window
                 && root.Window.window.visibility === Window.Minimized
                 && musicService.currentTitle.length > 0
        property bool expanded: false

        Rectangle {
            anchors.fill: parent
            color: settingsPage.nowBarStyle === "Samsung Now Bar" ? "#F015201C" : settingsPage.nowBarStyle === "Xiaomi Island" ? "#F0101014" : settingsPage.nowBarStyle === "Dynamic Island" ? "#F008080A" : "#F0182425"
            border.color: settingsPage.nowBarStyle === "Dynamic Island" ? "#554A4A4A" : settingsPage.nowBarStyle === "Xiaomi Island" ? "#667D8BFF" : "#527A8C78"
            border.width: 1
            radius: settingsPage.nowBarStyle === "Dynamic Island" ? 34 : settingsPage.nowBarStyle === "Samsung Now Bar" ? 18 : settingsPage.nowBarStyle === "Kompakt" ? 16 : 22

            Column {
                anchors.fill: parent
                anchors.leftMargin: 15
                anchors.rightMargin: 15
                anchors.topMargin: 10
                anchors.bottomMargin: 9
                spacing: 5

                Row {
                    width: parent.width
                    height: 44
                    spacing: 10

                    Rectangle {
                        width: 40
                        height: 40
                        radius: 12
                        color: "#285542"
                        Text {
                            anchors.centerIn: parent
                            text: "♫"
                            color: "#E7FFF0"
                            font.pixelSize: 22
                        }
                    }

                    Column {
                        width: parent.width - 174
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        TapHandler {
                            onTapped: nowBar.expanded = !nowBar.expanded
                        }
                        Text {
                            width: parent.width
                            text: musicService.currentTitle
                            color: "#F2FFF6"
                            font.pixelSize: 12
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: musicService.currentArtist
                            color: "#9CB7A8"
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }

                    Button {
                        width: 34
                        height: 38
                        text: musicService.playing ? "Ⅱ" : "▶"
                        onClicked: musicService.togglePlayback()
                    }
                    Button {
                        width: 34
                        height: 38
                        text: expanded ? "⌃" : "⌄"
                        onClicked: nowBar.expanded = !nowBar.expanded
                    }
                }

                Row {
                    visible: nowBar.expanded
                    width: parent.width
                    height: 28
                    spacing: 8

                    Button { width: 34; height: 27; text: "↶"; onClicked: musicService.toggleLoop() }
                    Button { width: 34; height: 27; text: "⏮"; onClicked: musicService.previousTrack() }
                    Slider {
                        width: parent.width - 150
                        height: 27
                        from: 0
                        to: Math.max(1, musicService.duration)
                        value: musicService.position
                        onMoved: musicService.seekTo(value)
                    }
                    Button { width: 34; height: 27; text: "⏭"; onClicked: musicService.nextTrack() }
                }
            }

        }

        onVisibleChanged: {
            if (!visible)
                expanded = false;
        }
    }

}
