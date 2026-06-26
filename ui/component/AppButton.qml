import QtQuick
import QtMultimedia

Item {
    id: root

    property alias textsize: buttonText.font.pixelSize
    property alias text: buttonText.text
    property alias textbelow: belowText.text
    property alias textbelowsize: belowText.font.pixelSize
    property color basecolor: "#CC8E7F91"
    property alias sourceImage: buttonImage.source
    signal clicked()
    property int baseradius: 15
    property int baseborderwidth: 1
    property color basecontains: "#FFACC7"
    property color shadow: "#406E5A7E"
    property color bordercolor: "#B197FC"
    property alias imagewidth: buttonImage.width
    property alias imageheight: buttonImage.height

    property bool enableClickAnimation: true

    MouseArea {
            id: commonbuttonMousearea
            anchors.fill: parent
            hoverEnabled: true
            z: 10
            onClicked: root.clicked()
        }
    Item {
        id: visualContainer
        anchors.fill: parent
        scale: (root.enableClickAnimation && commonbuttonMousearea.pressed) ? 0.92 : 1.0

                Behavior on scale {
                    NumberAnimation {
                        duration: 100
                        easing.type: Easing.OutQuad
                    }
    }
                Rectangle {
                    id: commonbutton

                    anchors.fill: parent
                    border.color: "transparent"
                    radius: baseradius
                    border.width: baseborderwidth
                    z: 1

                    color: if(commonbuttonMousearea.containsPress) {
                               return Qt.darker(basecontains)
                           } else if(commonbuttonMousearea.containsMouse) {
                               return basecontains
                           } else {
                               return basecolor
                           }

                    Image {
                        id: buttonImage
                        anchors.centerIn: parent
                        width: 2/3 * parent.width
                        height: 2/3 * parent.height
                    }

                    Text {
                        id: buttonText
                        anchors.centerIn: parent
                        font.family: "Quicksand"
                        font.bold: true
                        color: "#F8FAFF"
                    }

                    Text {
                        id: belowText
                        anchors {
                            top: parent.bottom
                            topMargin: 20
                            horizontalCenter: parent.horizontalCenter
                        }
                        font.family: "Quicksand"
                        font.bold: true
                        color: "#5D5C61"
                        visible: true
                    }

                }

                Rectangle {
                    id: commonbutton_shadow1
                    width: commonbutton.width
                    height: commonbutton.height
                    radius: commonbutton.radius
                    color: Qt.lighter(shadow)
                    x: 2
                    y: 3
                    z: 0
                }

                Rectangle {
                    id: commonbutton_shadow2
                    width: commonbutton.width
                    height: commonbutton.height
                    radius: commonbutton.radius
                    color: shadow
                    x: 3.5
                    y: 5
                    z: -1
                }

                Rectangle{
                    id: commonbutton_shadow3
                    visible: if(commonbuttonMousearea.containsMouse) {
                                 return true
                             } else {
                                 return false
                             }

                    width: commonbutton.width
                    height: commonbutton.height
                    radius: commonbutton.radius
                    color: Qt.darker(shadow)
                    x: 5
                    y: 7
                    z: -1
                }
    }


}
