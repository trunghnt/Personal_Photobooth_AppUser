import QtQuick
import QtQuick.Controls
import "../component"

Item {
    id: root
    signal clicked()
    signal imageSelect(string fileUrl)
    property var photoModel: []

    property real originalItemWidth: 200

    ListModel {
        id: internalImageModel
    }

    onPhotoModelChanged: {
        internalImageModel.clear()
        for (var i = 0; i < photoModel.length; i++) {
            internalImageModel.append({ "filePath": photoModel[i] })
        }
    }

    Rectangle {
        id: imageContainer

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right

        width: (originalItemWidth * 2) + gridContent.spacing + (imageFlick.anchors.margins * 2)

        border.color: "#FFFFFF"
        border.width: 2.5
        radius: 25
        color: "#66FFFFFF"
        clip: true

        Flickable {
            id: imageFlick
            anchors.fill: parent
            anchors.margins: 20

            contentWidth: width
            contentHeight: gridContent.height
            flickableDirection: Flickable.VerticalFlick
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Grid {
                id: gridContent
                columns: 2
                spacing: 20
                width: imageFlick.width
                horizontalItemAlignment: Grid.AlignHCenter

                Repeater {
                    model: internalImageModel

                    delegate: AppButton {
                        id: imageItem

                        width: root.originalItemWidth
                        height: width * 0.6

                        property string currentPath: model.filePath
                        property bool isSel: PhotoSlotModel.isSelected(currentPath)

                        Connections {
                            target: PhotoSlotModel
                            function onSelectionChanged() {
                                imageItem.isSel = PhotoSlotModel.isSelected(currentPath)
                            }
                        }

                        bordercolor: isSel ? "#B197FC" : "transparent"
                        baseborderwidth: isSel ? 4 : 1

                        scale: clickArea.pressed ? 0.92 : 1.0
                        Behavior on scale {
                            NumberAnimation {
                                duration: 100
                                easing.type: Easing.OutQuad
                            }
                        }

                        sourceImage: currentPath
                        imagewidth: imageItem.width
                        imageheight: imageItem.height
                        basecolor: "transparent"
                        shadow: "transparent"
                        onClicked: {
                            if(!isSel) {
                                root.imageSelect(currentPath)
                            }
                        }

                        opacity: {
                            if(isSel) return 0.4
                            let currentScroll = imageFlick.contentY

                            let topEdge = imageItem.y
                            let bottomEdge = imageItem.y + imageItem.height

                            let viewTop = currentScroll
                            let viewBottom = currentScroll + imageFlick.height

                            if (topEdge < viewTop || bottomEdge > viewBottom) {
                                return 0.3
                            } else {
                                return 1
                            }
                        }

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 250
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }
                }
            }
        }
    }
}
