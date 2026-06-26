import QtQuick
import QtQuick.Controls

Item {
    id: root

    property string imageSource
    property bool photoVisible
    property int slotIndex
    signal removeClicked(int index)

    Rectangle {
        anchors.fill: parent
        color: photoVisible
               ? "transparent"
               : "#33FFFFFF"
    }

    Image {
        anchors.fill: parent
        width: 530/3
        height: 354/3
        source: imageSource
        visible: photoVisible
        fillMode: Image.PreserveAspectCrop
        clip: true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            removeClicked(slotIndex)
        }
    }
}
