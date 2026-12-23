import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import StellarMusic 1.0

Window {
    id: root

    visible: true
    width: 1440
    height: 920
    minimumWidth: 1040
    minimumHeight: 720
    color: settingsPage.themeName === "Basic" ? "#0B1015"
         : settingsPage.themeName === "Frosted Glass (Beta)" ? "#10161B"
         : settingsPage.themeName === "Liquid Glass (Beta)" ? "#0B1118"
         : "#070C0D"
    property bool pausedForBackground: false

    onActiveChanged: {
        if (!active && !settingsPage.backgroundPlayback && musicService.playing) {
            musicService.togglePlayback();
            pausedForBackground = true;
        } else if (active && pausedForBackground) {
            musicService.togglePlayback();
            pausedForBackground = false;
        }
    }
    title: "Stellar Music — Aurora"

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
                    text: "✳"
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
                text: "0.2  /  MUSIC CORE"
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

    GlassDock {
        id: dock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 104
        z: 5
        reducedMotion: settingsPage.reducedMotion || settingsPage.optimizationMode
    }
}
