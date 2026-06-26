import QtQuick
import QtQuick.Controls
import QtQuick.Layouts


Rectangle {
    id: root
    anchors.fill: parent
    color: "#1a1a1a"

    signal clicked()
    // Điều hướng giữa các màn hình
    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: menuScreen
    }

    // --- MÀN HÌNH CHÍNH (MENU) ---
    Component {
        id: menuScreen
        Rectangle {
            color: "#1a1a1a"

            Button {
                id: backButton
                text: "◀ Back"
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.leftMargin: 20
                anchors.topMargin: 30
                implicitWidth: 100
                implicitHeight: 40
                z: 2
                background: Rectangle {
                    color: backButton.pressed ? "#1d6fa5" : "#2c3e50"
                    radius: 8
                    border.color: "#3498db"
                    border.width: 1
                }
                contentItem: Text {
                    text: backButton.text
                    color: "white"
                    font.pixelSize: 14
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: {

                    camController.restoreSavedSettings()

                    root.clicked()
                }
            }
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 40
                spacing: 30

                // Tiêu đề chính
                Text {
                    text: "PhotoBooth - Cài đặt"
                    color: "white"
                    font.pixelSize: 32
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 20
                }

                GridLayout {
                    Layout.alignment: Qt.AlignHCenter
                    columns: 4
                    rowSpacing: 25
                    columnSpacing: 25

                    // --- HÀNG 1 ---
                    SettingBox {
                        icon: "📷";
                        label: "Cài đặt thông số\nmáy ảnh";
                        onClicked: {

                            stackView.push("CameraSetting.qml",{stackView: stackView})
                        }

                    }

                    SettingBox {
                        icon: "⚙️";
                        label: "Cài đặt\nhệ thống";
                        onClicked: {

                            stackView.push("SystemSettings.qml",{stackView: stackView})
                        }
                    }

                    SettingBox {
                        icon: "🌐";
                        label: "Chẩn đoán\nmạng";
                        onClicked: {

                            stackView.push("NetworkDiagnostics.qml",{stackView: stackView})
                        }
                    }

                    SettingBox {
                        icon: "🖨️";
                        label: "Cài đặt\nmáy in";
                        onClicked: {
                            stackView.push("PrinterSettings.qml",{stackView: stackView})
                        }
                    }

                    // --- HÀNG 2 ---
                    SettingBox {
                        icon: "📅";
                        label: "Event\nSettings";
                        onClicked: {

                            stackView.push("EventSettings.qml",{stackView: stackView})
                        }
                    }

                    //LocalDB Monitor
                    SettingBox {
                        icon: "📊";
                        label: "LocalDB\nMonitor";
                        onClicked: {

                            stackView.push("LocalDBMonitor.qml",{stackView: stackView})
                        }
                    }
                    SettingBox {
                        icon: "💳";
                        label: "Payment\nSettings";
                        onClicked: {

                            stackView.push("PaymentSettings.qml",{stackView: stackView})
                        }
                    }
                }


                Item { Layout.fillHeight: true }
            }
        }
    }

    // --- COMPONENT MẪU CHO CÁC Ô CÀI ĐẶT ---
    component SettingBox : Rectangle {
        property string icon: ""
        property string label: ""
        signal clicked()

        width: 260; height: 190
        color: "#252525"
        radius: 12
        border.color: mouseArea.containsMouse ? "#3498db" : "#44ffffff"
        border.width: mouseArea.containsMouse ? 2 : 1

        Behavior on border.color { ColorAnimation { duration: 200 } }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 15

            Text {
                text: icon
                font.pixelSize: 45
                Layout.alignment: Qt.AlignHCenter
            }

            Text {
                text: label
                color: "white"
                font.pixelSize: 16
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignHCenter
                lineHeight: 1.2
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: "white"
            opacity: mouseArea.containsMouse ? 0.08 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }

        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }
}
