import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../i18n.js" as I18n

Item {
    id: root
    property string language: "tr"

    function filteredOfflineTracks() {
        var query = archiveSearch.text.trim().toLowerCase();
        var tracks = musicService.offlineTracks.slice(0);
        if (query.length > 0) {
            tracks = tracks.filter(function(track) {
                var title = String(track.title || "").toLowerCase();
                var artist = String(track.artist || "").toLowerCase();
                var album = String(track.album || "").toLowerCase();
                return title.indexOf(query) >= 0
                    || artist.indexOf(query) >= 0
                    || album.indexOf(query) >= 0;
            });
        }
        if (archiveSort.currentIndex === 1) {
            tracks.sort(function(a, b) {
                return String(a.artist || "").localeCompare(String(b.artist || ""));
            });
        } else if (archiveSort.currentIndex === 2) {
            tracks.sort(function(a, b) {
                return String(a.title || "").localeCompare(String(b.title || ""));
            });
        }
        return tracks;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        RowLayout {
            Layout.fillWidth: true

            ColumnLayout {
                spacing: 5
                Text {
                    text: I18n.t(root.language, "libraryTitle")
                    color: "#F1F7F3"
                    font.pixelSize: 29
                    font.weight: Font.DemiBold
                }
                Text {
                    text: I18n.t(root.language, "librarySubtitle")
                    color: "#8FA69B"
                    font.pixelSize: 13
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: musicService.offlineTracks.length + " PARÇA KAYITLI"
                color: "#9BC9AE"
                font.pixelSize: 9
                font.letterSpacing: 1.4
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 20
                color: "#75121B1A"
                border.color: "#294A5A4C"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 17
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: I18n.t(root.language, "discoverMusic")
                            color: "#EAF4ED"
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: "ONLINE"
                            color: "#7FAF92"
                            font.pixelSize: 9
                            font.letterSpacing: 1.4
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        TextField {
                            id: searchField
                            Layout.fillWidth: true
                            placeholderText: "Parça, sanatçı veya tür ara…"
                            selectByMouse: true
                            onAccepted: musicService.search(text, [])
                            background: Rectangle {
                                radius: 11
                                color: "#A6101918"
                                border.color: "#3556473F"
                            }
                            color: "#E7F2EA"
                            placeholderTextColor: "#718A7D"
                        }

                        Button {
                            text: I18n.t(root.language, "searchButton")
                            onClicked: musicService.search(searchField.text, [])
                            background: Rectangle {
                                radius: 10
                                color: "#315B48"
                            }
                            contentItem: Text {
                                text: parent.text
                                color: "#F0FFF5"
                                font.pixelSize: 11
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: I18n.t(root.language, "previewHint")
                        color: "#7F978B"
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                    }

                    ListView {
                        id: searchList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 7
                        model: musicService.searchResults

                        delegate: Rectangle {
                            required property var modelData
                            width: searchList.width
                            height: 86
                            radius: 12
                            color: "#71192320"
                            border.color: "#203C483B"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 9

                                Rectangle {
                                    Layout.preferredWidth: 54
                                    Layout.preferredHeight: 54
                                    radius: 10
                                    clip: true
                                    color: "#315A4B"

                                    Image {
                                        id: searchCover
                                        anchors.fill: parent
                                        source: modelData.coverSource
                                        asynchronous: true
                                        cache: true
                                        fillMode: Image.PreserveAspectCrop
                                        visible: status === Image.Ready
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "♫"
                                        color: "#D6F0DE"
                                        font.pixelSize: 19
                                        visible: searchCover.status !== Image.Ready
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.title
                                        color: "#E8F2EB"
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.artist + "  ·  " + modelData.album
                                        color: "#82998D"
                                        font.pixelSize: 9
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.downloaded
                                              ? "Çevrimdışı hazır  ·  " + modelData.licenseLabel
                                              : modelData.downloadAllowed
                                                ? "İndirilebilir  ·  " + modelData.licenseLabel
                                                : "İndirme kapalı  ·  " + modelData.licenseLabel
                                        color: modelData.downloaded ? "#9BC9AE"
                                              : modelData.downloadAllowed ? "#8DC59F" : "#B59B77"
                                        font.pixelSize: 8
                                        elide: Text.ElideRight
                                    }
                                }

                                ColumnLayout {
                                    spacing: 4
                                    Button {
                                        text: "▶"
                                        Layout.preferredWidth: 36
                                        Layout.preferredHeight: 29
                                        onClicked: musicService.playTrackFromList(modelData, musicService.searchResults)
                                        background: Rectangle { radius: 8; color: "#263E36" }
                                        contentItem: Text {
                                            text: parent.text
                                            color: "#E6F5EA"
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                    }
                                    Button {
                                        text: "↓"
                                        Layout.preferredWidth: 36
                                        Layout.preferredHeight: 29
                                        enabled: modelData.downloadAllowed && !modelData.downloaded && !musicService.busy
                                        onClicked: musicService.downloadTrack(modelData)
                                        background: Rectangle { radius: 8; color: enabled ? "#315B48" : "#282F2D" }
                                        contentItem: Text {
                                            text: parent.text
                                            color: enabled ? "#F0FFF5" : "#718078"
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: searchList.count === 0
                            text: I18n.t(root.language, "searchPrompt")
                            color: "#667E72"
                            font.pixelSize: 11
                        }
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 420
                Layout.fillHeight: true
                radius: 20
                color: "#75121B1A"
                border.color: "#294A5A4C"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 17
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: I18n.t(root.language, "offlineArchive")
                            color: "#EAF4ED"
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: "LOCAL"
                            color: "#9BC9AE"
                            font.pixelSize: 9
                            font.letterSpacing: 1.4
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        TextField {
                            id: archiveSearch
                            Layout.fillWidth: true
                            placeholderText: I18n.t(root.language, "searchArchive")
                            selectByMouse: true
                            color: "#E7F2EA"
                            placeholderTextColor: "#718A7D"
                            background: Rectangle {
                                radius: 10
                                color: "#A6101918"
                                border.color: "#3556473F"
                            }
                        }

                        ComboBox {
                            id: archiveSort
                            Layout.preferredWidth: 132
                            model: ["Eklenme sırası", "Sanatçı A–Z", "Parça A–Z"]
                        }
                    }

                    ListView {
                        id: offlineList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 7
                        model: root.filteredOfflineTracks()

                        delegate: Rectangle {
                            required property var modelData
                            width: offlineList.width
                            height: 68
                            radius: 11
                            color: "#71192320"
                            border.color: "#203C483B"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 11
                                anchors.rightMargin: 11
                                spacing: 10

                                Rectangle {
                                    Layout.preferredWidth: 44
                                    Layout.preferredHeight: 44
                                    radius: 9
                                    clip: true
                                    color: "#315A4B"
                                    Image {
                                        id: offlineCover
                                        anchors.fill: parent
                                        source: modelData.coverSource
                                        asynchronous: true
                                        cache: true
                                        fillMode: Image.PreserveAspectCrop
                                        visible: status === Image.Ready
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        text: "♫"
                                        color: "#D6F0DE"
                                        font.pixelSize: 18
                                        visible: offlineCover.status !== Image.Ready
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.title
                                        color: "#E8F2EB"
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.artist + "  ·  " + modelData.licenseLabel
                                        color: "#82998D"
                                        font.pixelSize: 9
                                        elide: Text.ElideRight
                                    }
                                }

                                Button {
                                    text: "▶"
                                    Layout.preferredWidth: 36
                                    Layout.preferredHeight: 32
                                    onClicked: musicService.playTrackFromList(modelData, musicService.offlineTracks)
                                    background: Rectangle { radius: 8; color: "#315B48" }
                                    contentItem: Text {
                                        text: parent.text
                                        color: "#F0FFF5"
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: offlineList.count === 0
                            text: I18n.t(root.language, "noTracks")
                            color: "#718A7D"
                            font.pixelSize: 11
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}
