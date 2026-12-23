import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia

Window {
    id: root
    visible: true
    width: 1280
    height: 800
    minimumWidth: 900
    minimumHeight: 600
    color: "#050A0A"
    title: "Stellar Music"

    property bool splashFinished: false
    property bool playerReady: playerLoader.status === Loader.Ready
    property bool canEnter: splashFinished && playerReady

    Loader {
        id: playerLoader
        anchors.fill: parent
        asynchronous: true
        active: true
        source: "Player.qml"
        visible: false
    }

    VideoOutput {
        id: bootVideoOutput
        anchors.fill: parent
        visible: !root.splashFinished
        fillMode: VideoOutput.PreserveAspectCrop
    }

    MediaPlayer {
        id: bootVideo
        videoOutput: bootVideoOutput
        source: Qt.resolvedUrl("assets/Boot.mp4")
        audioOutput: null
        onPlaybackStateChanged: {
            if (playbackState === MediaPlayer.StoppedState && mediaStatus === MediaPlayer.EndOfMedia)
                root.splashFinished = true;
        }
        onErrorOccurred: function(error, errorString) {
            root.splashFinished = true;
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.splashFinished
        color: "#080D0D"
        opacity: bootVideo.hasVideo ? 0.0 : 1.0
        Text {
            anchors.centerIn: parent
            text: "STELLAR"
            color: "#EAF5EE"
            font.pixelSize: 34
            font.weight: Font.DemiBold
            font.letterSpacing: 8
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.verticalCenter
            anchors.topMargin: 36
            text: "M U S I C"
            color: "#7CA28E"
            font.pixelSize: 11
            font.letterSpacing: 5
        }
    }

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 34
        spacing: 9
        visible: !root.splashFinished
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: playerLoader.status === Loader.Ready ? "Hazır" : "Stellar hazırlanıyor…"
            color: "#D6E9DC"
            font.pixelSize: 12
        }
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 210
            Layout.preferredHeight: 3
            radius: 2
            color: "#263A32"
            Rectangle {
                width: playerLoader.status === Loader.Ready ? parent.width : parent.width * 0.45
                height: parent.height
                radius: 2
                color: "#70C99B"
                Behavior on width { NumberAnimation { duration: 500 } }
            }
        }
    }

    Timer {
        interval: 8000
        running: true
        repeat: false
        onTriggered: root.splashFinished = true
    }

    Timer {
        interval: 80
        running: root.canEnter
        repeat: false
        onTriggered: {
            playerLoader.visible = true;
            root.hide();
            playerLoader.item.visible = true;
        }
    }

    Component.onCompleted: {
        bootVideo.play();
        if (!bootVideo.hasVideo)
            bootVideo.pause();
    }
}
