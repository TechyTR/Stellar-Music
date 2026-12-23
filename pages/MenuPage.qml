import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../i18n.js" as I18n

Item {
    id: root
    property string language: "tr"

    function uniqueValues(field) {
        var seen = ({});
        var values = [];
        var tracks = musicService.offlineTracks;
        for (var i = 0; i < tracks.length; ++i) {
            var value = String(tracks[i][field] || "").trim();
            if (value.length > 0 && !seen[value]) {
                seen[value] = true;
                values.push(value);
            }
        }
        return values;
    }

    ScrollView {
        anchors.fill: parent
        clip: true
        contentWidth: availableWidth

        ColumnLayout {
            width: parent.width
            spacing: 20

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5
                Text {
                    text: I18n.t(root.language, "homeTitle")
                    color: "#F1F7F3"
                    font.pixelSize: 29
                    font.weight: Font.DemiBold
                }
                Text {
                    text: I18n.t(root.language, "homeSubtitle")
                    color: "#8FA69B"
                    font.pixelSize: 13
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 176
                radius: 24
                clip: true
                gradient: Gradient {
                    GradientStop { position: 0; color: "#1B4A3B" }
                    GradientStop { position: 0.55; color: "#172D35" }
                    GradientStop { position: 1; color: "#171D2C" }
                }
                Rectangle {
                    width: 220; height: 220; radius: 110
                    x: parent.width - 150; y: -95
                    color: "#526FBD91"; opacity: 0.36
                }
                Column {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 28
                    spacing: 8
                    Text {
                        text: "STELLAR COLLECTION"
                        color: "#B8E5C8"
                        font.pixelSize: 9
                        font.letterSpacing: 2
                    }
                    Text {
                        text: "Seslerin arasında\nkendi yolunu bul."
                        color: "#F3FAF5"
                        font.pixelSize: 26
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: musicService.offlineTracks.length + " parça · çevrimdışı arşiv"
                        color: "#A4BDB0"
                        font.pixelSize: 11
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Koleksiyonlar"; color: "#EDF5EF"; font.pixelSize: 18; font.weight: Font.DemiBold }
                Item { Layout.fillWidth: true }
                Text { text: "AŞAĞI KAYDIR"; color: "#71897D"; font.pixelSize: 9; font.letterSpacing: 1.2 }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 12
                rowSpacing: 12
                Repeater {
                    model: [
                        { title: "Sanatçılar", subtitle: "Sanatçı arşivin", glyph: "♫", color: "#24483D" },
                        { title: "Müzik türleri", subtitle: "Tarzına göre dinle", glyph: "◈", color: "#293D55" },
                        { title: "Albümler", subtitle: "Albüm koleksiyonun", glyph: "▣", color: "#4A382E" },
                        { title: "Oluşturduğum albümler", subtitle: "Kendi seçkilerin", glyph: "✚", color: "#3D3450" },
                        { title: "Favoriler", subtitle: "Daha sonra dinle", glyph: "♡", color: "#4A3040" },
                        { title: "Son eklenenler", subtitle: "Yeni parçaların", glyph: "↗", color: "#354638" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 104
                        radius: 16
                        color: "#80151D1D"
                        border.color: "#304A5A4C"
                        Rectangle {
                            width: 54; height: 54; radius: 16
                            anchors.right: parent.right; anchors.top: parent.top
                            anchors.margins: 12
                            color: modelData.color
                            Text {
                                anchors.centerIn: parent
                                text: modelData.glyph
                                color: "#E6F4EA"
                                font.pixelSize: 24
                            }
                        }
                        Column {
                            anchors.left: parent.left; anchors.bottom: parent.bottom
                            anchors.margins: 14; spacing: 4
                            Text { text: modelData.title; color: "#EAF4ED"; font.pixelSize: 12; font.weight: Font.DemiBold }
                            Text { text: modelData.subtitle; color: "#819A8D"; font.pixelSize: 9 }
                        }
                    }
                }
            }

            Text {
                text: "Sanatçılar"
                color: "#EDF5EF"
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
            Flow {
                Layout.fillWidth: true
                spacing: 9
                Repeater {
                    model: root.uniqueValues("artist")
                    delegate: Rectangle {
                        required property string modelData
                        width: artistLabel.implicitWidth + 28
                        height: 34
                        radius: 17
                        color: "#8A192421"
                        border.color: "#31534840"
                        Text {
                            id: artistLabel
                            anchors.centerIn: parent
                            text: modelData
                            color: "#C9E7D3"
                            font.pixelSize: 10
                        }
                    }
                }
            }

            Text {
                text: "Albümler"
                color: "#EDF5EF"
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
            GridLayout {
                Layout.fillWidth: true
                columns: 4
                columnSpacing: 12
                rowSpacing: 12
                Repeater {
                    model: root.uniqueValues("album")
                    delegate: Rectangle {
                        required property string modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 112
                        radius: 13
                        color: "#80151D1D"
                        border.color: "#304A5A4C"
                        Column {
                            anchors.centerIn: parent
                            spacing: 7
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "▣"; color: "#A8D5B9"; font.pixelSize: 25 }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 130
                                text: modelData
                                color: "#DCEAE0"
                                font.pixelSize: 10
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 15
                color: "#70151D1D"
                border.color: "#304A5A4C"
                Column {
                    anchors.centerIn: parent
                    spacing: 5
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Özel albüm oluşturma"; color: "#EAF4ED"; font.pixelSize: 12; font.weight: Font.DemiBold }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Parça seçimi ve kapak yükleme arayüzü sonraki geliştirme adımı."; color: "#819A8D"; font.pixelSize: 9 }
                }
            }
        }
    }
}
