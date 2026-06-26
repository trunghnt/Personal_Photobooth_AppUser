import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    anchors.fill: parent
    color: "#34495E"

    property var stackView

    // Header lùi xuống một chút (topMargin: 20)
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 20
        height: 60
        color: "transparent"
        z: 10

        Button {
            id: backButton
            text: "◀ Back"
            anchors.left: parent.left
            anchors.leftMargin: 30
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 80; implicitHeight: 38
            hoverEnabled: true

            background: Rectangle {
                color: backButton.pressed ? "#1d6fa5" : (backButton.hovered ? "#3d566e" : "#2c3e50")
                radius: 6
                border.color: "#3498db"
                border.width: 1
            }

            contentItem: Text {
                text: backButton.text; color: "white"
                font.pixelSize: 13; font.bold: true
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
            onClicked: stackView.pop()
        }

        Text {
            text: "Event Settings"
            anchors.centerIn: parent
            color: "white"; font.pixelSize: 22; font.bold: true
        }
    }

    // Nội dung chính
    ColumnLayout {
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 40
        anchors.topMargin: 20
        spacing: 30

        // --- NHÓM 1: EVENT MODE ---
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 600
            Layout.preferredHeight: 220
            color: "transparent"
            border.color: "white"
            border.width: 1
            radius: 4

            // Tiêu đề đè lên viền
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 15; anchors.verticalCenter: parent.top
                width: titleEvent.width + 10; height: titleEvent.height; color: "#34495E"
                Text { id: titleEvent; anchors.centerIn: parent; text: "Event Mode"; color: "white"; font.bold: true }
            }

            ColumnLayout {
                anchors.fill: parent; anchors.margins: 20; spacing: 15

                RowLayout {
                    Label { text: "Event Mode"; color: "white"; Layout.preferredWidth: 150 }
                    ModernSwitch { id: swEventMode; checked: false }
                }

                RowLayout {
                    Label { text: "Coupon Code"; color: "white"; Layout.preferredWidth: 150 }
                    TextField {
                        id: tfCoupon; text: ; Layout.fillWidth: true
                        background: Rectangle { color: "#2c3e50"; border.color: "gray"; radius: 4 }
                        color: "white"
                    }
                }

                RowLayout {
                    Label { text: "Daily Limit"; color: "white"; Layout.preferredWidth: 150 }
                    TextField {
                        id: tfDailyLimit; text: "100"; Layout.preferredWidth: 100
                        background: Rectangle { color: "#2c3e50"; border.color: "gray"; radius: 4 }
                        color: "white"; horizontalAlignment: Text.AlignHCenter
                    }
                }

                RowLayout {
                    Label { text: "Today Count"; color: "white"; Layout.preferredWidth: 150 }
                    Text { text: "0 / 100"; color: "white"; font.bold: true; Layout.fillWidth: true }
                    Button {
                        text: "Đặt lại"; implicitWidth: 100; implicitHeight: 35
                        hoverEnabled: true
                        background: Rectangle {
                            color: parent.pressed ? "#b71c1c" : (parent.hovered ? "#ef5350" : "#d32f2f")
                            radius: 4
                        }
                        contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    }
                }
            }
        }

        // --- NHÓM 2: PAID CONNECTION ---
        Rectangle {

            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 600
            Layout.preferredHeight: 120
            color: "transparent"
            border.color: "white"
            border.width: 1
            radius: 4

            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 15; anchors.verticalCenter: parent.top
                width: titlePaid.width + 10; height: titlePaid.height; color: "#34495E"
                Text { id: titlePaid; anchors.centerIn: parent; text: "Paid Connection"; color: "white"; font.bold: true }
            }

            ColumnLayout {
                anchors.fill: parent; anchors.margins: 20; spacing: 5

                RowLayout {
                    Label { text: "Enable Paid Connection"; color: "white"; Layout.preferredWidth: 200 }
                    ModernSwitch { id: swPaidConn; checked: true }
                }
                Text {
                    text: "When event quota is exhausted, switch to paid mode.";
                    color: "#bdc3c7"; font.pixelSize: 12; font.italic: true
                }
            }
        }

        // Nút Lưu ở giữa
        Item { Layout.fillHeight: true } // Spacer
        Button {
            id: btnSave
            text: "Lưu"
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 200; implicitHeight: 45
            hoverEnabled: true

            background: Rectangle {
                color: btnSave.pressed ? "#1565c0" : (btnSave.hovered ? "#42a5f5" : "#1976d2")
                radius: 4
                Behavior on color { ColorAnimation { duration: 150 } }
            }
            contentItem: Text {
                text: parent.text; color: "white"
                font.pixelSize: 16; font.bold: true
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
            onClicked: {
                // Logic lưu ở đây
                console.log("Đã lưu cấu hình Event")
            }
        }
    }

    // Footer
    Rectangle {
        anchors.bottom: parent.bottom; width: parent.width; height: 40; color: "#263238"
        RowLayout {
            anchors.fill: parent; anchors.margins: 15
            Text { text: "Device ID: PBHGM020100001"; color: "#95a5a6"; font.pixelSize: 10 }
            Item { Layout.fillWidth: true }
            Text { text: "Version: 2.0.3.4"; color: "#95a5a6"; font.pixelSize: 10 }
        }
    }

    // Component Switch dùng chung
    component ModernSwitch : Switch {
        id: control
        indicator: Rectangle {
            implicitWidth: 48; implicitHeight: 26
            x: control.leftPadding; y: parent.height / 2 - height / 2; radius: 13
            color: control.checked ? "#4CD964" : "#BDC3C7"
            Rectangle {
                x: control.checked ? parent.width - width - 2 : 2; y: 2
                width: 22; height: 22; radius: 11; color: "white"
                Behavior on x { NumberAnimation { duration: 200 } }
            }
        }
    }
}
