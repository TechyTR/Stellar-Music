import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        spacing: 22

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            ColumnLayout {
                spacing: 5
                Text {
                    text: "Dinleme alanın"
                    color: "#F1F7F3"
                    font.pixelSize: 29
                    font.weight: Font.DemiBold
                    letterSpacing: -0.5
                }
                Text {
                    text: "Yeni sesler keşfet. Sevdiğin tarzları çevrimdışı hazırla."
                    color: "#8FA69B"
                    font.pixelSize: 13
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                Layout.preferredWidth: 116
                Layout.preferredHeight: 34
                radius: 17
                color: "#1D293029"
                border.color: "#293F5147"
                Text {
                    anchors.centerIn: parent
                    text: "AURORA  /  02"
                    color: "#9EC8B1"
                    font.pixelSize: 9
                    font.letterSpacing: 1.4
                    font.weight: Font.DemiBold
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 276
            radius: 28
            clip: true
            border.width: 1
            border.color: "#3B8AB49A"
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#173D332C" }
                GradientStop { position: 0.48; color: "#10251F24" }
                GradientStop { position: 1.0; color: "#0C141A20" }
            }

            Rectangle {
                width: 430
                height: 430
                radius: 215
                x: parent.width - 500
                y: -116
                color: "#173E9C70"
                opacity: 0.62
            }

            Rectangle {
                width: 290
                height: 290
                radius: 145
                x: parent.width - 410
                y: -45
                color: "#1C63BFA0"
                opacity: 0.22
                border.color: "#3F9CD1A6"
            }

            Rectangle {
                width: 206
                height: 242
                radius: 22
                x: parent.width - 318
                y: 16
                rotation: 8
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#75BFA08A" }
                    GradientStop { position: 0.45; color: "#174D7660" }
                    GradientStop { position: 1.0; color: "#10201E34" }
                }
                border.color: "#72D3E5D2"

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 12
                    radius: 15
                    color: "transparent"
                    border.color: "#5AE3F2E4"
                }

                Text {
                    anchors.centerIn: parent
                    text: "✳"
                    color: "#DBF8E9"
                    font.pixelSize: 76
                    font.weight: Font.Light
                }

                Text {
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.margins: 18
                    text: "A U R O R A"
                    color: "#D3EEE0"
                    font.pixelSize: 9
                    font.letterSpacing: 2.8
                }
            }

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 38
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * 0.56
                spacing: 13

                Text {
                    text: "STELLAR ORIGINALS"
                    color: "#A5D5B7"
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                    font.letterSpacing: 2.5
                }

                Text {
                    text: "Gecenin sana ait\nbir tonu var."
                    color: "#F2F8F3"
                    font.pixelSize: 34
                    font.weight: Font.DemiBold
                    lineHeight: 1.08
                }

                Text {
                    text: "Açık lisanslı bağımsız müzikleri keşfet ve kendi arşivini oluştur."
                    color: "#B0C5B9"
                    font.pixelSize: 13
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Tarzına göre keşfet"
                color: "#EDF5EF"
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "JAMENDO  /  OPEN CATALOG"
                color: "#71897D"
                font.pixelSize: 9
                font.letterSpacing: 1.4
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 3
            rowSpacing: 12
            columnSpacing: 12

            Repeater {
                model: [
                    { title: "Electronic", detail: "Elektronik ve synth", tag: "electronic", symbol: "⌁", a: "#17483D", b: "#10221E" },
                    { title: "Ambient", detail: "Sakin ve atmosferik", tag: "ambient", symbol: "◉", a: "#20384A", b: "#111C2A" },
                    { title: "Rock", detail: "Gitar ve enerji", tag: "rock", symbol: "ϟ", a: "#4A3925", b: "#241D18" },
                    { title: "Jazz", detail: "Ritim ve doğaçlama", tag: "jazz", symbol: "♬", a: "#38412A", b: "#1B2418" },
                    { title: "Classical", detail: "Klasik ve orkestral", tag: "classical", symbol: "𝄞", a: "#3D3044", b: "#211A2A" },
                    { title: "Hip hop", detail: "Beat ve groove", tag: "hiphop", symbol: "◍", a: "#344252", b: "#18212D" }
                ]

                delegate: Rectangle {
                    id: card
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 18
                    clip: true
                    color: "#A5111A1A"
                    border.color: "#263D4940"

                    Rectangle {
                        width: 150
                        height: 150
                        radius: 75
                        x: parent.width - 105
                        y: -70
                        opacity: 0.58
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: card.modelData.a }
                            GradientStop { position: 1.0; color: card.modelData.b }
                        }
                    }

                    Column {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.margins: 18
                        spacing: 6

                        Text {
                            text: card.modelData.symbol
                            color: "#C7E7D4"
                            font.pixelSize: 23
                        }
                        Text {
                            text: card.modelData.title
                            color: "#EDF6EF"
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                        }
                        Text {
                            text: card.modelData.detail
                            color: "#8EA69A"
                            font.pixelSize: 10
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: musicService.search("", [card.modelData.tag])
                    }
                }
            }
        }
    }
}
