import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    property string title: ""
    property var stackView

    radius: 8
    color: "transparent"
    border.color: "#b0bec5"
    border.width: 1

    default property alias content: container.data

    Text {
        text: " " + root.title + " "
        color: "white"
        font.bold: true
        font.pixelSize: 14

        x: 14
        y: -9
        z: 2

        Rectangle {
            anchors.fill: parent
            color: "#546e7a"
            z: -1
        }
    }

    Item {
        id: container
        anchors.fill: parent
        anchors.margins: 20
    }
}
