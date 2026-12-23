import QtQuick
import "../i18n.js" as I18n

Item {
    id: root

    property int currentIndex: 0
    property string language: "tr"
    property bool dragging: false
    property bool dragGesture: false
    property bool reducedMotion: false
    property bool effectsEnabled: !reducedMotion
    property real blobCenterX: width * (currentIndex + 0.5) / 3
    property real blobWidth: 116
    property real dragStartX: blobCenterX
    property real animationTime: 0.0

    width: 468
    height: 88

    function moveBlob(x) {
        blobCenterX = Math.max(58, Math.min(width - 58, x));
        var nextIndex = Math.max(0, Math.min(2, Math.floor(blobCenterX / (width / 3))));
        if (nextIndex !== currentIndex)
            currentIndex = nextIndex;
    }

    function settleBlob() {
        dragging = false;
        blobWidth = 116;
        blobCenterX = width * (currentIndex + 0.5) / 3;
    }

    onCurrentIndexChanged: {
        if (!dragging)
            blobCenterX = width * (currentIndex + 0.5) / 3;
    }

    onWidthChanged: {
        if (!dragging)
            blobCenterX = width * (currentIndex + 0.5) / 3;
    }

    Timer {
        interval: 16
        repeat: true
        running: !root.reducedMotion
        onTriggered: root.animationTime += 0.016
    }

    Rectangle {
        anchors.fill: parent
        radius: 30
        color: "#B20A1112"
        border.width: 1
        border.color: "#42D7F3E7"

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 29
            color: "transparent"
            border.width: 1
            border.color: "#12FFFFFF"
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: 28
            anchors.rightMargin: 28
            height: 1
            radius: 1
            color: "#48FFFFFF"
        }
    }

    Rectangle {
        id: liquidTether
        visible: root.effectsEnabled
        z: 1
        y: (root.height - height) / 2
        height: root.dragging ? 30 : 0
        x: Math.min(root.dragStartX, root.blobCenterX) - 8
        width: root.dragging ? Math.abs(root.blobCenterX - root.dragStartX) + 16 : 0
        radius: height / 2
        opacity: root.dragging ? 0.82 : 0.0
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#6C8EF0BD" }
            GradientStop { position: 0.45; color: "#A83FBD8D" }
            GradientStop { position: 1.0; color: "#4B8AD7B6" }
        }
        Behavior on height {
            enabled: !root.reducedMotion
            SpringAnimation { spring: 4.0; damping: 0.34 }
        }
        Behavior on opacity {
            enabled: !root.reducedMotion
            NumberAnimation { duration: 160 }
        }
    }

    ShaderEffect {
        id: liquidBlob
        z: 2
        visible: root.effectsEnabled
        x: root.blobCenterX - width / 2
        y: (root.height - height) / 2
        width: root.blobWidth
        height: 62

        property vector2d dimensions: Qt.vector2d(width, height)
        property real time: root.animationTime
        property real pressure: root.dragging ? 1.0 : 0.18

        fragmentShader: "qrc:/qt/qml/StellarMusic/shaders/liquid.frag.qsb"

        Behavior on x {
            enabled: !root.dragging && !root.reducedMotion
            SpringAnimation { spring: 3.8; damping: 0.28; epsilon: 0.5 }
        }

        Behavior on width {
            enabled: !root.reducedMotion
            SpringAnimation { spring: 4.4; damping: 0.30; epsilon: 0.5 }
        }
    }

    Repeater {
        model: [
            { label: I18n.t(root.language, "menu"), glyph: "⌂" },
            { label: I18n.t(root.language, "library"), glyph: "▤" },
            { label: I18n.t(root.language, "settings"), glyph: "⚙" }
        ]

        delegate: Item {
            id: tab
            required property int index
            required property var modelData

            width: root.width / 3
            height: root.height
            x: index * width
            z: 3

            Column {
                anchors.centerIn: parent
                spacing: 3

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: tab.modelData.glyph
                    color: root.currentIndex === tab.index ? "#F0FFF7" : "#94B4A6"
                    font.pixelSize: root.currentIndex === tab.index ? 23 : 20
                    font.weight: Font.Medium
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: tab.modelData.label
                    color: root.currentIndex === tab.index ? "#F2FFF8" : "#91A99E"
                    font.pixelSize: 11
                    font.weight: root.currentIndex === tab.index ? Font.DemiBold : Font.Normal
                    letterSpacing: 0.3
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                pressAndHoldInterval: 420
                cursorShape: root.dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor

                onPressed: root.dragGesture = false

                onClicked: {
                    if (root.dragGesture)
                        return;
                    root.currentIndex = tab.index;
                }

                onPressAndHold: function(mouse) {
                    root.dragGesture = true;
                    root.dragging = true;
                    root.dragStartX = root.blobCenterX;
                    root.blobWidth = 154;
                    var pointInDock = mapToItem(root, mouse.x, mouse.y);
                    root.moveBlob(pointInDock.x);
                }

                onPositionChanged: function(mouse) {
                    if (pressed && root.dragging) {
                        var pointInDock = mapToItem(root, mouse.x, mouse.y);
                        root.moveBlob(pointInDock.x);
                    }
                }

                onReleased: {
                    if (root.dragging)
                        root.settleBlob();
                }

                onCanceled: {
                    if (root.dragging)
                        root.settleBlob();
                }
            }
        }
    }
}
