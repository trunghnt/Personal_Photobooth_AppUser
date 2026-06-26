import QtQuick
import Countdown 1.0
import QtQuick.Controls

Item {
    id: root

    signal finishcount()

    Rectangle {
        id: timecircle
        width: 64
        height: 64
        radius: width/2
        color: "#D9FFFFFF"
        z: 1

        Text {
            id: timecount
            anchors.centerIn: parent
            font {
                pixelSize: 26
                family: "Quicksand"
                bold: true
            }
            color: "#D53F8C"
            text: Countdown.timeleft
        }
    }

    Connections {
        target: Countdown
        function onCountdown_finished() {
            if(root.visible) {
                root.finishcount()
            }
        }
    }

    Rectangle {
        id: timecircle_shadow1
        anchors.centerIn: timecircle
        width: timecircle.width*1.1
        height: timecircle.height*1.1
        radius: width/2
        color: Qt.darker(timecircle_shadow2.color)
        z: 0
    }

    Rectangle {
        id: timecircle_shadow2
        anchors.centerIn: timecircle
        width: timecircle.width*1.2
        height: timecircle.height*1.2
        radius: width/2
        color: "#63B3ED"
        z: -1
    }
}
