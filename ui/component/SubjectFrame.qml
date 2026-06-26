    import QtQuick
    import QtQuick.Controls

    Item {
        id: root

        property int modelnumber
        property var sourceSubject
        property var textbelowSubject
        property int framevisible
        signal clicked()

        Rectangle {
            id: subjectContainer
            width: parent.width * 0.8 //Để tạm, nữa sửa sau
            height: parent.height * 0.7
            border.color: "#FFFFFF"
            border.width: 2.5
            anchors.centerIn: parent
            radius: 25
            color: "#66FFFFFF"

            Flickable {
                id: subjectFlick
                anchors.fill: parent
                anchors.margins: 20
                contentWidth: rowContent.width + 40 //lạ lạ
                contentHeight: height
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Row {
                    id: rowContent
                    spacing: 20

                    width: childrenRect.width

                    anchors.verticalCenter: parent.verticalCenter

                    leftPadding: 20
                    rightPadding: 20

                    Repeater {
                        model: modelnumber

                        delegate: AppButton {
                            id: subjectItem
                            height: subjectFlick.height * 0.8
                            width: height * ((framevisible === 4) ? 1/3 : (framevisible === 8) ? 2/3 : 3/3)
                            sourceImage: sourceSubject[index]
                            basecolor: "#A6FFFFFF"
                            onClicked: root.clicked()
                            textbelow: textbelowSubject[index]
                            textbelowsize: 18

                            opacity: {
                                let leftEdge = subjectItem.x
                                let rightEdge = subjectItem.x + subjectItem.width

                                let viewLeft = subjectFlick.contentX
                                let viewRight = subjectFlick.contentX + subjectFlick.width

                                if(leftEdge < viewLeft || rightEdge > viewRight) {
                                    return 0.3
                                } else {
                                    return 1
                                }
                            }

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 200
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    /*Row {
        id: subject
        anchors.centerIn: parent
        spacing: 120

        Repeater {
            model: modelnumber
            AppButton {
                id: subjectAppbutton
                width: root.width * widthrate
                height: width * (heightrate/widthrate)
                onClicked: root.clicked()
                sourceImage: sourceSubject[index]
                textbelow: textbelowSubject[index]
                textbelowsize: 18
            }
        }
    }*/
