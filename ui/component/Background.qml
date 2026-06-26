import QtQuick
import QtMultimedia

Item {
    id: root
    anchors.fill: parent

    property alias bsource: backgroundMedia.source

    MediaPlayer {
        id: backgroundMedia
        videoOutput: backgroundVideo
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput {muted: true}
        autoPlay: true
        onErrorOccurred: (error, errorString) => console.log("LỖI VIDEO:", errorString)
    }

    VideoOutput {
        id: backgroundVideo
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
}
