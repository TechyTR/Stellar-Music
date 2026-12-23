import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../i18n.js" as I18n

Item {
    id: root

    property var appState
    property bool ambientLight: appState.ambientLight
    property bool reducedMotion: appState.reducedMotion
    property var selectedTags: musicService.preferredTags
    property string themeName: appState.themeName
    property string accentColor: appState.accentColor
    property bool optimizationMode: appState.optimizationMode
    property bool backgroundPlayback: appState.backgroundPlayback
    property string nowBarStyle: appState.nowBarStyle
    property string iconStyle: appState.iconStyle
    property string sticker: appState.sticker
    property real stickerScale: appState.stickerScale
    property real stickerX: appState.stickerX
    property real stickerY: appState.stickerY
    property string language: appState.language

    property var selectedTags: musicService.preferredTags
    property string themeName: preferences.themeName
    property string accentColor: preferences.accentColor
    property bool optimizationMode: preferences.optimizationMode
    property bool backgroundPlayback: preferences.backgroundPlayback
    property string nowBarStyle: preferences.nowBarStyle
    property string iconStyle: preferences.iconStyle
    property string sticker: preferences.sticker
    property real stickerScale: preferences.stickerScale
    property real stickerX: preferences.stickerX
    property real stickerY: preferences.stickerY

    onThemeNameChanged: appState.themeName = themeName
    onAccentColorChanged: appState.accentColor = accentColor
    onOptimizationModeChanged: appState.optimizationMode = optimizationMode
    onBackgroundPlaybackChanged: appState.backgroundPlayback = backgroundPlayback
    onNowBarStyleChanged: appState.nowBarStyle = nowBarStyle
    onIconStyleChanged: {
        appState.iconStyle = iconStyle;
        musicService.setApplicationIcon(iconStyle);
    }
    onStickerChanged: appState.sticker = sticker
    onStickerScaleChanged: appState.stickerScale = stickerScale
    onStickerXChanged: appState.stickerX = stickerX
    onStickerYChanged: appState.stickerY = stickerY
    onLanguageChanged: appState.language = language
    onAmbientLightChanged: appState.ambientLight = ambientLight
    onReducedMotionChanged: appState.reducedMotion = reducedMotion

    onSelectedTagsChanged: musicService.setPreferredTags(selectedTags)

    Component.onCompleted: musicService.setApplicationIcon(root.iconStyle)

    onThemeNameChanged: preferences.themeName = themeName
    onAccentColorChanged: preferences.accentColor = accentColor
    onOptimizationModeChanged: preferences.optimizationMode = optimizationMode
    onBackgroundPlaybackChanged: preferences.backgroundPlayback = backgroundPlayback
    onNowBarStyleChanged: preferences.nowBarStyle = nowBarStyle
    onIconStyleChanged: {
        preferences.iconStyle = iconStyle;
        musicService.setApplicationIcon(iconStyle);
    }
    onStickerChanged: preferences.sticker = sticker
    onStickerScaleChanged: preferences.stickerScale = stickerScale
    onStickerXChanged: preferences.stickerX = stickerX
    onStickerYChanged: preferences.stickerY = stickerY

    onSelectedTagsChanged: musicService.setPreferredTags(selectedTags)

    Component.onCompleted: musicService.setApplicationIcon(root.iconStyle)

    function toggleTag(tag) {
        var next = selectedTags.slice();
        var position = next.indexOf(tag);
        if (position >= 0) {
            if (next.length === 1)
                return;
            next.splice(position, 1);
        } else {
            next.push(tag);
        }
        selectedTags = next;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 20

        RowLayout {
            Layout.fillWidth: true
            Text { text: I18n.t(root.language, "language"); color: "#DCEAE0"; font.pixelSize: 11; font.weight: Font.DemiBold }
            Item { Layout.fillWidth: true }
            ComboBox {
                Layout.preferredWidth: 180
                model: [
                    { label: "Türkçe", code: "tr" },
                    { label: "English", code: "en" },
                    { label: "Deutsch", code: "de" },
                    { label: "Italiano", code: "it" },
                    { label: "简体中文", code: "zh" },
                    { label: "Français", code: "fr" },
                    { label: "العربية", code: "ar" }
                ]
                textRole: "label"
                currentIndex: Math.max(0, ["tr", "en", "de", "it", "zh", "fr", "ar"].indexOf(root.language))
                onActivated: root.language = model[index].code
            }
        }

        ColumnLayout {
            spacing: 5
            Text {
                text: I18n.t(root.language, "settings")
                color: "#F1F7F3"
                font.pixelSize: 29
                font.weight: Font.DemiBold
            }
            Text {
                text: I18n.t(root.language, "settingsSubtitle")
                color: "#8FA69B"
                font.pixelSize: 13
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 20
                color: "#75121B1A"
                border.color: "#294A5A4C"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 22
                    spacing: 13

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Çevrimdışı başlangıç paketi"
                            color: "#EAF4ED"
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: "FIRST RUN"
                            color: "#9BC9AE"
                            font.pixelSize: 9
                            font.letterSpacing: 1.4
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: "İlk kurulumunu internet olan yerde tamamla. Sevdiğin türleri seç; Stellar Music izinli parçaları indirip sanal makinenin diskine kalıcı olarak kaydetsin. Okulda internet olmasa da bu arşiv çalışır."
                        color: "#8FA69B"
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "JAMENDO DEVELOPER CLIENT ID"
                            color: "#8FB69C"
                            font.pixelSize: 9
                            font.letterSpacing: 1.3
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: "ID AL  ↗"
                            color: "#A6D5B7"
                            font.pixelSize: 9
                            font.weight: Font.DemiBold
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Qt.openUrlExternally("https://devportal.jamendo.com/")
                            }
                        }
                    }

                    TextField {
                        id: clientIdField
                        Layout.fillWidth: true
                        text: musicService.clientId
                        placeholderText: "Jamendo Client ID değerini buraya gir"
                        selectByMouse: true
                        onEditingFinished: musicService.setClientId(text)
                        color: "#E7F2EA"
                        placeholderTextColor: "#718A7D"
                        background: Rectangle {
                            radius: 11
                            color: "#A6101918"
                            border.color: "#3556473F"
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Müzik tarzların"
                            color: "#E5F1E8"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: selectedTags.length + " seçili"
                            color: "#8BA99A"
                            font.pixelSize: 9
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: [
                                { label: "Electronic", tag: "electronic" },
                                { label: "Ambient", tag: "ambient" },
                                { label: "Rock", tag: "rock" },
                                { label: "Jazz", tag: "jazz" },
                                { label: "Classical", tag: "classical" },
                                { label: "Hip hop", tag: "hiphop" },
                                { label: "Pop", tag: "pop" },
                                { label: "Soundtrack", tag: "soundtrack" },
                                { label: "World", tag: "world" }
                            ]

                            delegate: Button {
                                required property var modelData
                                checkable: true
                                checked: root.selectedTags.indexOf(modelData.tag) >= 0
                                text: modelData.label
                                onClicked: root.toggleTag(modelData.tag)
                                background: Rectangle {
                                    radius: 15
                                    color: parent.checked ? "#315B48" : "#77172220"
                                    border.color: parent.checked ? "#719D83" : "#36544740"
                                }
                                contentItem: Text {
                                    text: parent.text
                                    color: parent.checked ? "#F0FFF5" : "#A0B6A9"
                                    font.pixelSize: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Paket büyüklüğü"
                            color: "#E5F1E8"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: Math.round(trackCount.value) + " parça"
                            color: "#A8D5B9"
                            font.pixelSize: 11
                        }
                    }

                    Slider {
                        id: trackCount
                        Layout.fillWidth: true
                        from: 8
                        to: 48
                        stepSize: 4
                        value: 24
                    }

                    Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 46
                        text: musicService.busy ? "Paket hazırlanıyor…" : "Tercihlerini kaydet ve otomatik indir"
                        enabled: !musicService.busy && clientIdField.text.trim().length > 0 && root.selectedTags.length > 0
                        onClicked: {
                            musicService.setClientId(clientIdField.text);
                            musicService.prepareOfflinePack(root.selectedTags, Math.round(trackCount.value));
                        }
                        background: Rectangle {
                            radius: 13
                            color: parent.enabled ? "#3B7658" : "#29342F"
                            border.color: parent.enabled ? "#78B58D" : "#34433A"
                        }
                        contentItem: Text {
                            text: parent.text
                            color: parent.enabled ? "#F4FFF7" : "#7F9186"
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: musicService.status
                        color: "#A4C4B0"
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                    }

                    Text {
                        Layout.fillWidth: true
                        text: "En fazla 512 MB indirme sınırı. Yalnızca sağlayıcının indirmeye açıkça izin verdiği parçalar kaydedilir."
                        color: "#6F877B"
                        font.pixelSize: 9
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }

                    Text {
                        Layout.fillWidth: true
                        text: "Yerel arşiv: " + musicService.libraryPath
                        color: "#637C70"
                        font.pixelSize: 9
                        wrapMode: Text.WrapAnywhere
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 330
                Layout.fillHeight: true
                radius: 20
                color: "#75121B1A"
                border.color: "#294A5A4C"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 14

                    Text {
                        text: "Görünüm ve hareket"
                        color: "#EAF4ED"
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                    }

                    Button {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        text: "✦  Kişiselleştirme stüdyosunu aç"
                        onClicked: customizationPopup.open()
                        background: Rectangle { radius: 12; color: "#315B48"; border.color: "#719D83" }
                        contentItem: Text { text: parent.text; color: "#F0FFF5"; font.pixelSize: 11; font.weight: Font.DemiBold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    }

                    Text {
                        text: "Tema"
                        color: "#E4EFE8"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 7
                        Repeater {
                            model: ["Frosted Glass (Beta)", "Liquid Glass (Beta)", "Stellar Aurora", "Basic"]
                            delegate: Button {
                                required property string modelData
                                text: modelData
                                checkable: true
                                checked: root.themeName === modelData
                                onClicked: root.themeName = modelData
                                background: Rectangle {
                                    radius: 13
                                    color: parent.checked ? "#315B48" : "#77172220"
                                    border.color: parent.checked ? "#719D83" : "#36544740"
                                }
                                contentItem: Text {
                                    text: parent.text
                                    color: parent.checked ? "#F0FFF5" : "#A0B6A9"
                                    font.pixelSize: 9
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 9
                        visible: root.themeName === "Basic"
                        Repeater {
                            model: ["#70C99B", "#78A9E8", "#C18BE8", "#E5A66B", "#E47F91", "#E5D987"]
                            delegate: Rectangle {
                                required property string modelData
                                width: 25
                                height: 25
                                radius: 13
                                color: modelData
                                border.width: root.accentColor === modelData ? 3 : 1
                                border.color: root.accentColor === modelData ? "#F4FFF7" : "#66777777"
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: root.accentColor = parent.modelData
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 70
                        radius: 13
                        color: "#182D2522"
                        border.color: "#31534840"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 12
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text { text: "Optimizasyon modu"; color: "#E4EFE8"; font.pixelSize: 11 }
                                Text { text: "Görsel efekt ve animasyon yükünü azalt"; color: "#819A8D"; font.pixelSize: 9 }
                            }
                            Switch {
                                checked: root.optimizationMode
                                onToggled: {
                                    root.optimizationMode = checked;
                                    if (checked)
                                        root.reducedMotion = true;
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 70
                        radius: 13
                        color: "#182D2522"
                        border.color: "#31534840"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 12
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text { text: "Arka planda çalma"; color: "#E4EFE8"; font.pixelSize: 11 }
                                Text { text: "Pencere küçültülünce müziği sürdür"; color: "#819A8D"; font.pixelSize: 9 }
                            }
                            Switch {
                                checked: root.backgroundPlayback
                                onToggled: root.backgroundPlayback = checked
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 78
                        radius: 13
                        color: "#182D2522"
                        border.color: "#31534840"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 12
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5
                                Text { text: "Ortam ışığı"; color: "#E4EFE8"; font.pixelSize: 11 }
                                Text { text: "İmleci takip eden parlama"; color: "#819A8D"; font.pixelSize: 9 }
                            }
                            Switch {
                                checked: root.ambientLight
                                onToggled: root.ambientLight = checked
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 78
                        radius: 13
                        color: "#182D2522"
                        border.color: "#31534840"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 12
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5
                                Text { text: "Azaltılmış hareket"; color: "#E4EFE8"; font.pixelSize: 11 }
                                Text { text: "Animasyon yoğunluğunu düşür"; color: "#819A8D"; font.pixelSize: 9 }
                            }
                            Switch {
                                checked: root.reducedMotion
                                onToggled: root.reducedMotion = checked
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 115
                        radius: 13
                        color: "#182D2522"
                        border.color: "#31534840"
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 6
                            Text {
                                text: "Sanal makine notu"
                                color: "#C9E7D3"
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                            Text {
                                Layout.fillWidth: true
                                text: "Müzikler uygulama klasöründe değil, kullanıcı veri alanında tutulur. VM'yi taşırken sanal diski veya bu klasörü de birlikte taşı."
                                color: "#819A8D"
                                font.pixelSize: 9
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                    Text {
                        text: "Qt 6  ·  C++20  ·  GLSL  ·  CMake"
                        color: "#637C70"
                        font.pixelSize: 9
                        font.letterSpacing: 0.7
                    }
                }
            }
        }
    }

    Popup {
        id: customizationPopup
        parent: Overlay.overlay
        x: (Overlay.overlay.width - width) / 2
        y: (Overlay.overlay.height - height) / 2
        width: Math.min(root.width - 40, 520)
        height: Math.min(root.height - 40, 570)
        modal: true
        focus: true
        padding: 20
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle {
            radius: 22
            color: "#F0121D1C"
            border.color: "#648B9A7A"
        }
        contentItem: Flickable {
            clip: true
            contentWidth: width
            contentHeight: studioColumn.implicitHeight
            ColumnLayout {
                id: studioColumn
                width: parent.width
                spacing: 13
                Text { text: "Kişiselleştirme stüdyosu"; color: "#F0F8F2"; font.pixelSize: 20; font.weight: Font.DemiBold }
                Text { text: "Görünüm tercihlerin otomatik kaydedilir."; color: "#91AA9B"; font.pixelSize: 10 }
                Text { text: "Now Bar / Island tasarımı"; color: "#E4EFE8"; font.pixelSize: 12; font.weight: Font.DemiBold }
                ComboBox {
                    Layout.fillWidth: true
                    model: ["Stellar Island", "Dynamic Island", "Samsung Now Bar", "Xiaomi Island", "Kompakt"]
                    currentIndex: Math.max(0, ["Stellar Island", "Dynamic Island", "Samsung Now Bar", "Xiaomi Island", "Kompakt"].indexOf(root.nowBarStyle))
                    onActivated: root.nowBarStyle = currentText
                }
                Text { text: "Uygulama simgesi"; color: "#E4EFE8"; font.pixelSize: 12; font.weight: Font.DemiBold }
                Flow {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: [
                            { name: "Stellar Star", glyph: "✳" },
                            { name: "Orbit", glyph: "◉" },
                            { name: "Comet", glyph: "☄" },
                            { name: "Wave", glyph: "≋" }
                        ]
                        delegate: Button {
                            required property var modelData
                            checkable: true
                            checked: root.iconStyle === modelData.name
                            text: modelData.glyph + "  " + modelData.name
                            onClicked: root.iconStyle = modelData.name
                            background: Rectangle { radius: 11; color: parent.checked ? "#315B48" : "#251D2926"; border.color: parent.checked ? "#83B99A" : "#425C5148" }
                            contentItem: Text { text: parent.text; color: "#EAF4ED"; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        }
                    }
                }
                Text { text: "Arayüz çıkartması"; color: "#E4EFE8"; font.pixelSize: 12; font.weight: Font.DemiBold }
                Flow {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: ["Yok", "✦", "☄", "♫", "☾", "✿", "⚡", "♡"]
                        delegate: Button {
                            required property string modelData
                            checkable: true
                            checked: root.sticker === modelData
                            text: modelData
                            onClicked: root.sticker = modelData
                            background: Rectangle { radius: 10; color: parent.checked ? "#315B48" : "#251D2926"; border.color: parent.checked ? "#83B99A" : "#425C5148" }
                            contentItem: Text { text: parent.text; color: "#EAF4ED"; font.pixelSize: 17; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        }
                    }
                }
                Text { text: "Boyut"; color: "#E4EFE8"; font.pixelSize: 12; font.weight: Font.DemiBold }
                Slider { Layout.fillWidth: true; from: 0.7; to: 2.0; value: root.stickerScale; onMoved: root.stickerScale = value }
                Text { text: "Çıkartmayı ana ekranda sürükleyerek konumlandırabilirsin."; color: "#91AA9B"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                Button {
                    Layout.fillWidth: true
                    text: "Çıkartma konumunu sıfırla"
                    onClicked: { root.stickerX = 0.84; root.stickerY = 0.12; }
                    background: Rectangle { radius: 10; color: "#251D2926"; border.color: "#425C5148" }
                    contentItem: Text { text: parent.text; color: "#C6D9CC"; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Item { Layout.fillWidth: true }
                    Button {
                        text: "Kapat"
                        onClicked: customizationPopup.close()
                        background: Rectangle { radius: 10; color: "#315B48" }
                        contentItem: Text { text: parent.text; color: "#F0FFF5"; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; leftPadding: 16; rightPadding: 16; topPadding: 8; bottomPadding: 8 }
                    }
                }
            }
        }
    }

}
