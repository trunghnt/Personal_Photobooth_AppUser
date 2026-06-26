import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Item {
    id: root

    property string fontFamily: "Quicksand"
    property int fontPixelSize: 38
    property color textColor: "#7D798B"
    property color statusColor: "#A29BFE"

    property alias model: listView.model

    signal allConnected()

    function checkAllStatuses() {
            if (!listView.model || listView.model.count === 0) {
                return;
            }

            for (var i = 0; i < listView.model.count; i++) {
                var item = listView.model.get(i);
                if (item.status !== 1) {
                    return;
                }
            }
            root.allConnected();
        }

    ListView {
        id: listView
        anchors.fill: parent
        spacing: 30
        clip: true

        delegate: RowLayout {
            width: listView.width
            spacing: 40

            property int dotCount: 0
            readonly property var dotAnimationArray: ["", ".", "..", "..."]

            Timer {
                interval: 400
                running: model.status === 0
                repeat: true
                onTriggered: parent.dotCount = (parent.dotCount + 1) % 4
            }

            Component.onCompleted: {
                            if (model && model.status !== undefined) {
                                root.checkAllStatuses();
                            }
                        }

            Connections {
                            target: model
                            function onStatusChanged() {
                                root.checkAllStatuses();
                            }
                        }

            Text {
                text: model.title
                font.family: root.fontFamily
                font.pixelSize: root.fontPixelSize
                color: root.textColor
                Layout.fillWidth: true
                elide: Text.ElideRight
                font.bold: true
            }

            Text {
                font.family: root.fontFamily
                font.pixelSize: root.fontPixelSize
                horizontalAlignment: Text.AlignRight
                Layout.preferredWidth: root.fontPixelSize * 7
                font.bold: true
                text: {
                    if ((model.status === 0) || (model.status === 4)) {
                        return "Connecting" + parent.dotAnimationArray[parent.dotCount];
                    } else if (model.status === 1) {
                        return "Connected ✓";
                    } else if ((model.status === 2) || (model.status === 3)){
                        return "Failed ✗";
                    }
                }

                color: {
                    if (model.status === 1) return "#2ECC71";
                    if ((model.status === 2) || (model.status === 3)) return "#E74C3C";
                    return root.statusColor;
                }
            }
        }
    }
}
