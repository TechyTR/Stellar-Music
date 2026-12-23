import QtQuick

Item {
    id: root

    property point pointerPosition: Qt.point(width * 0.5, height * 0.5)
    property point rippleOrigin: Qt.point(width * 0.5, height * 0.5)
    property real pointerStrength: 0.0
    property real rippleProgress: -1.0
    property real animationTime: 0.0
    property bool pointerInside: false
    property bool effectsEnabled: true

    ShaderEffect {
        anchors.fill: parent
        visible: root.effectsEnabled

        property vector2d resolution: Qt.vector2d(Math.max(width, 1), Math.max(height, 1))
        property vector2d pointerPosition: Qt.vector2d(root.pointerPosition.x, root.pointerPosition.y)
        property real pointerStrength: root.effectsEnabled ? root.pointerStrength : 0.0
        property vector2d rippleOrigin: Qt.vector2d(root.rippleOrigin.x, root.rippleOrigin.y)
        property real rippleProgress: root.effectsEnabled ? root.rippleProgress : -1.0
        property real time: root.animationTime

        fragmentShader: "qrc:/qt/qml/StellarMusic/shaders/touchlight.frag.qsb"
    }

    Timer {
        interval: 16
        repeat: true
        running: root.effectsEnabled

        onTriggered: {
            root.animationTime += 0.016;

            if (!root.effectsEnabled) {
                root.pointerStrength = 0.0;
                root.pointerInside = false;
                root.rippleProgress = -1.0;
                return;
            }

            if (root.pointerInside) {
                root.pointerStrength = Math.min(1.0, root.pointerStrength + 0.12);
            } else {
                root.pointerStrength *= 0.91;
                if (root.pointerStrength < 0.008)
                    root.pointerStrength = 0.0;
            }

            if (root.rippleProgress >= 0.0) {
                root.rippleProgress += 0.016 / 0.76;
                if (root.rippleProgress >= 1.0)
                    root.rippleProgress = -1.0;
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        cursorShape: Qt.ArrowCursor

        onEntered: {
            if (!root.effectsEnabled)
                return;
            root.pointerInside = true;
            root.pointerStrength = 0.65;
        }

        onExited: {
            root.pointerInside = false;
        }

        onPositionChanged: function(mouse) {
            if (!root.effectsEnabled)
                return;
            root.pointerPosition = Qt.point(mouse.x, mouse.y);
            root.pointerInside = true;
            root.pointerStrength = 1.0;
        }

        onClicked: function(mouse) {
            if (!root.effectsEnabled)
                return;
            root.rippleOrigin = Qt.point(mouse.x, mouse.y);
            root.rippleProgress = 0.0;
            root.pointerPosition = Qt.point(mouse.x, mouse.y);
            root.pointerStrength = 1.0;
        }
    }
}
