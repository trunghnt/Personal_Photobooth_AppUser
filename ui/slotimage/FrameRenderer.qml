import QtQuick
import PhotoSlotModel 1.0

Item {
    id: root
    property var slotModel
    property string overlaySource
    property string framecutStyle
    property string backgroundSource
    property int rowperColumn

    Image {
        id: frameBackground
        anchors.fill: parent
        source: backgroundSource
        z: 0
    }

    Image {
        id: frameOverlay
        anchors.fill: parent
        source: overlaySource
        z: 2
    }

    Repeater {
        model: slotModel
        visible: true

        delegate: PhotoSlot {
            width: 530/3
            height: 354/3
            x: (index % 2 === 0) ? 20 : 610/3
            y: 20 + (Math.floor(index / 2) * 374/3)
            imageSource: imagePath
            photoVisible: visibleRole
            slotIndex: index

            z: 1

            onRemoveClicked: {
                PhotoSlotModel.removePhoto(index)
            }
        }
    }
}
