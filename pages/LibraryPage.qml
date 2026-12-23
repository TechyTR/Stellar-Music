import QtQuick
import QtQuick.Layouts

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        spacing: 22

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 5
                Text {
                    text: "Kütüphanen"
                    color: "#F1F7F3"
                    font.pixelSize: 29
                    font.weight: Font.DemiBold
                }
                Text {
                    text: "Müziğin, düzenin ve keşiflerin tek yerde."
                    color: "#8FA69B"
                    font.pixelSize: 13
                }
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                Layout.preferredWidth: 134
                Layout.preferredHeight: 38
                radius: 19
                color: "#B0182821"
                border.color: "#477B9C83"
                Row {
                    anchors.centerIn: parent
                    spacing: 8
                    Text { text: "+"; color: "#CDECDD"; font.pixelSize: 17 }
                    Text { text: "Klasör ekle"; color: "#D8E9DE"; font.pixelSize: 11; font.weight: Font.Medium }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Repeater {
                model: ["Tümü", "Albümler", "Sanatçılar", "Çalma listeleri", "Favoriler"]
                delegate: Rectangle {
                    required property string modelData
                    Layout.preferredHeight: 34
                    Layout.preferredWidth: label.implicitWidth + 28
                    radius: 17
                    color: modelData === "Tümü" ? "#285746" : "#64141D1B"
                    border.color: modelData === "Tümü" ? "#5C9B7A" : "#223D4A40"
                    Text {
                        id: label
                        anchors.centerIn: parent
                        text: modelData
                        color: modelData === "Tümü" ? "#F0FFF5" : "#91A99D"
                        font.pixelSize: 11
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            radius: 16
            color: "#70121B1A"
            border.color: "#263F5047"
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                Text { text: "⌕"; color: "#A9C7B7"; font.pixelSize: 22 }
                Text {
                    Layout.fillWidth: true
                    text: "Parça, albüm veya sanatçı ara"
                    color: "#708A7D"
                    font.pixelSize: 12
                }
                Text { text: "CTRL  +  F"; color: "#60766B"; font.pixelSize: 9; font.letterSpacing: 1 }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Text { text: "Son eklenenler"; color: "#EAF4ED"; font.pixelSize: 18; font.weight: Font.DemiBold }
            Item { Layout.fillWidth: true }
            Text { text: "ÖRNEK GÖRÜNÜM"; color: "#667E72"; font.pixelSize: 9; font.letterSpacing: 1.5 }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 9

            Repeater {
                model: [
                    { name: "Midnight City", artist: "M83", length: "4:03", shade: "#315C70", symbol: "✧" },
                    { name: "Intro", artist: "The xx", length: "2:07", shade: "#465849", symbol: "◌" },
                    { name: "A Walk", artist: "Tycho", length: "5:16", shade: "#6A654B", symbol: "◒" },
                    { name: "Weightless", artist: "Marconi Union", length: "8:09", shade: "#405D52", symbol: "∿" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 66
                    radius: 14
                    color: "#72141D1B"
                    border.color: "#1D344037"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 16
                        spacing: 14

                        Rectangle {
                            Layout.preferredWidth: 46
                            Layout.preferredHeight: 46
                            radius: 10
                            color: modelData.shade
                            Text {
                                anchors.centerIn: parent
                                text: modelData.symbol
                                color: "#E1F0E6"
                                font.pixelSize: 19
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text { text: modelData.name; color: "#EAF3ED"; font.pixelSize: 12; font.weight: Font.Medium }
                            Text { text: modelData.artist; color: "#849B8F"; font.pixelSize: 10 }
                        }

                        Text { text: modelData.length; color: "#82998D"; font.pixelSize: 10 }
                        Text { text: "···"; color: "#A5BBAF"; font.pixelSize: 19 }
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
