import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property bool ambientLight: true
    property bool reducedMotion: false
    property bool rememberPosition: true

    ColumnLayout {
        anchors.fill: parent
        spacing: 22

        ColumnLayout {
            spacing: 5
            Text { text: "Ayarlar"; color: "#F1F7F3"; font.pixelSize: 29; font.weight: Font.DemiBold }
            Text { text: "Stellar deneyimini kendi ritmine göre düzenle."; color: "#8FA69B"; font.pixelSize: 13 }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 18

            Rectangle {
                Layout.preferredWidth: 230
                Layout.fillHeight: true
                radius: 20
                color: "#74131C1A"
                border.color: "#263E4A41"

                Column {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 7

                    Repeater {
                        model: [
                            { name: "Görünüm", icon: "◈" },
                            { name: "Oynatma", icon: "♫" },
                            { name: "Ses", icon: "◖" },
                            { name: "Kısayollar", icon: "⌘" },
                            { name: "Hakkında", icon: "ⓘ" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 42
                            radius: 11
                            color: modelData.name === "Görünüm" ? "#274A3D" : "transparent"
                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                spacing: 12
                                Text { anchors.verticalCenter: parent.verticalCenter; text: modelData.icon; color: "#A8D4B9"; font.pixelSize: 15 }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: modelData.name; color: modelData.name === "Görünüm" ? "#ECF8F0" : "#91A69A"; font.pixelSize: 11 }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 20
                color: "#74131C1A"
                border.color: "#263E4A41"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 18

                    Text { text: "Görünüm ve hareket"; color: "#EAF5EE"; font.pixelSize: 17; font.weight: Font.DemiBold }
                    Text { text: "Aurora Glass"; color: "#A8D5B9"; font.pixelSize: 12; font.weight: Font.Medium }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 82
                        radius: 14
                        color: "#182D2522"
                        border.color: "#31534840"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5
                                Text { text: "Ortam ışığı"; color: "#E4EFE8"; font.pixelSize: 12 }
                                Text { text: "İmleç hareketini takip eden arka plan parlaması"; color: "#819A8D"; font.pixelSize: 10 }
                            }
                            Switch {
                                checked: root.ambientLight
                                onToggled: root.ambientLight = checked
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 82
                        radius: 14
                        color: "#182D2522"
                        border.color: "#31534840"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5
                                Text { text: "Azaltılmış hareket"; color: "#E4EFE8"; font.pixelSize: 12 }
                                Text { text: "Animasyonların yoğunluğunu düşür"; color: "#819A8D"; font.pixelSize: 10 }
                            }
                            Switch {
                                checked: root.reducedMotion
                                onToggled: root.reducedMotion = checked
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 82
                        radius: 14
                        color: "#182D2522"
                        border.color: "#31534840"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5
                                Text { text: "Çalma konumunu hatırla"; color: "#E4EFE8"; font.pixelSize: 12 }
                                Text { text: "Bir parçaya geri döndüğünde kaldığın yeri koru"; color: "#819A8D"; font.pixelSize: 10 }
                            }
                            Switch {
                                checked: root.rememberPosition
                                onToggled: root.rememberPosition = checked
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                    Text {
                        text: "Daha fazla kişiselleştirme seçeneği ilerleyen sürümlerde eklenecek."
                        color: "#62796D"
                        font.pixelSize: 10
                    }
                }
            }
        }
    }
}
