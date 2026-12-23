import QtQuick
import QtQuick.Layouts

Window {
    id: root

    visible: true
    width: 1440
    height: 920
    minimumWidth: 1040
    minimumHeight: 720
    color: "#070C0D"
    title: "Stellar Music — Aurora"

    TouchlightField {
        anchors.fill: parent
        z: 0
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
        anchors.bottomMargin: 142
        spacing: 28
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
                text: "0.1  /  PREVIEW"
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

            DiscoverPage {}
            LibraryPage {}
            SettingsPage {}
        }
    }

    GlassDock {
        id: dock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 34
        z: 5
        onPageChanged: function(index) {
            pages.currentIndex = index;
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: "#0CFFFFFF"
        z: 4
    }
}
