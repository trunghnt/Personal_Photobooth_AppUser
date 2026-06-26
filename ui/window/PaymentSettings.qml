import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    property var stackView
    anchors.fill: parent
    color: "#34495E"

    // --- Header ---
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
            background: Rectangle {
                color: backButton.pressed ? "#1d6fa5" : (backButton.hovered ? "#3d566e" : "#2c3e50")
                radius: 6; border.color: "#3498db"; border.width: 1
            }
            contentItem: Text {
                text: backButton.text; color: "white"; font.pixelSize: 13; font.bold: true
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
            onClicked: stackView.pop()
        }

        Text {
            text: "Payment Settings"
            anchors.centerIn: parent
            color: "white"; font.pixelSize: 22; font.bold: true
        }
    }

    // --- Nội dung chính ---
    Flickable {
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: footerArea.top
        anchors.margins: 20
        contentHeight: mainLayout.height
        clip: true

        ColumnLayout {
            id: mainLayout
            width: parent.width
            spacing: 20

            RowLayout {
                spacing: 20
                Layout.fillWidth: true

                // --- CỘT 1: PAYMENT SETTINGS & NỘI ĐỊA (Tỉ lệ 50%) ---
                Rectangle {
                    id: leftColumn
                    Layout.fillWidth: true
                    Layout.fillHeight: true // Thay vì preferredHeight, dùng fillHeight để khớp với màn hình
                    color: "#2c3e50"
                    radius: 8
                    border.color: "#7f8c8d"

                    ColumnLayout {
                        id: leftContent
                        anchors.fill: parent
                        anchors.margins: 15 // Giảm margin từ 20 xuống 15
                        spacing: 4          // Giảm spacing cực thấp để nén nội dung

                        // --- PHẦN 1: GENERAL ---
                        Text {
                            text: "Payment Settings"
                            color: "white"
                            font.bold: true
                            font.pixelSize: 18
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            spacing: 15 // Cùng spacing với bên dưới

                            Label {
                                text: "Coupon:"
                                color: "white"
                                font.pixelSize: 13
                                font.bold: true
                                Layout.preferredWidth: 140 // Độ rộng cố định (phải khớp với bên dưới)
                            }

                            ModernSwitch {
                                scale: 0.8
                                checked: true
                                Layout.alignment: Qt.AlignLeft
                            }

                            Item { Layout.fillWidth: true } // Đẩy khoảng trống thừa sang phải
                        }

                        Rectangle {
                            Layout.fillWidth: true; height: 1
                            color: "#44ffffff"
                            Layout.topMargin: 2; Layout.bottomMargin: 2
                        }

                        // --- PHẦN 2: NỘI ĐỊA ---
                        Text {
                            text: "Thanh toán nội địa"
                            color: "#2ecc71"
                            font.bold: true
                            font.pixelSize: 15
                        }

                        Repeater {
                            model: [
                                "Thanh toán tiền mặt", "Credit Card", "Samsung Pay",
                                "Kakao Pay", "Naver Pay", "Toss Pay", "Zero Pay", "Point"
                            ]
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 28
                                spacing: 15 // Cùng spacing với bên trên

                                Label {
                                    text: modelData + ":"
                                    color: "white"
                                    font.pixelSize: 13
                                    Layout.preferredWidth: 140 // Đảm bảo con số này bằng hệt bên trên
                                }

                                ModernSwitch {
                                    scale: 0.8
                                    Layout.alignment: Qt.AlignLeft
                                }

                                Item { Layout.fillWidth: true } // Đẩy khoảng trống thừa sang phải
                            }
                        }

                        // --- PHẦN 3: TERMINAL ---
                        Text {
                            text: "Card Terminal Settings"
                            color: "#2ecc71"
                            font.bold: true
                            font.pixelSize: 15
                        }

                        GridLayout {
                            columns: 2
                            rowSpacing: 5 // Giảm khoảng cách hàng trong Grid
                            columnSpacing: 10
                            Layout.fillWidth: true

                            Label { text: "Loại thiết bị:"; color: "white"; font.pixelSize: 13 }
                            ComboBox {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 30 // Ép chiều cao ComboBox thấp xuống
                                model: ["KICC", "VNPT", "PAYOO"]
                            }

                            Label { text: "Merchant No:"; color: "white"; font.pixelSize: 13 }
                            TextField {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 30 // Ép chiều cao TextField
                                font.pixelSize: 13
                                background: Rectangle { color: "white"; radius: 2 }
                            }

                            Label { text: "Terminal ID:"; color: "white"; font.pixelSize: 13 }
                            TextField {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 30
                                font.pixelSize: 13
                                background: Rectangle { color: "white"; radius: 2 }
                            }
                        }

                        Text {
                            text: "Trạng thái thiết bị: <font color='#2ecc71'>Available</font>"
                            color: "white"
                            font.bold: true
                            font.pixelSize: 13
                            textFormat: Text.StyledText
                            Layout.topMargin: 2
                        }

                        // Khoảng trống linh hoạt cuối cùng
                        Item { Layout.fillHeight: true }
                    }
                }
                // --- CỘT 2: THANH TOÁN QUỐC TẾ ---
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 550
                    color: "#2c3e50"
                    radius: 8
                    border.color: "#7f8c8d"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 14

                        Text {
                            text: "Thanh toán quốc tế"
                            color: "white"; font.bold: true; font.pixelSize: 18
                            Layout.bottomMargin: 6
                        }

                        Repeater {
                            model: [
                                { t: "WeChat Pay (Trung Quốc)", c: false },
                                { t: "AliPay (China)",           c: false },
                                { t: "Apple Pay",                c: false },
                                { t: "ThaiVan (Thái Lan)",       c: false },
                                { t: "Elepay (Nhật Bản)",        c: false },
                                { t: "VNPT (Việt Nam)",          c: true  },
                                { t: "MyPG (Malaysia)",          c: false }
                            ]

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 30
                                spacing: 10

                                Label {
                                    text: modelData.t + ":"
                                    color: "white"
                                    font.pixelSize: 13
                                    Layout.preferredWidth: 180
                                    //Layout.fillWidth: true
                                }

                                ModernSwitch {
                                    checked: modelData.c
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }
    }

    // --- Bottom Buttons Area ---
    Rectangle {
        id: footerArea
        anchors.bottom: footerInfo.top
        width: parent.width; height: 60
        color: "transparent"

        RowLayout {
            anchors.centerIn: parent
            spacing: 10

            Button {
                text: "Lưu"; implicitWidth: 100; implicitHeight: 35
                background: Rectangle { color: "#2ecc71"; radius: 4 }
                contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
            Button {
                text: "Key Settings"; implicitWidth: 120; implicitHeight: 35
                background: Rectangle { color: "#9b59b6"; radius: 4 }
                contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
            Button {
                text: "Refresh Status"; implicitWidth: 120; implicitHeight: 35
                background: Rectangle { color: "#3498db"; radius: 4 }
                contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
            Button {
                text: "QR Pay Test"; implicitWidth: 120; implicitHeight: 35
                background: Rectangle { color: "#e67e22"; radius: 4 }
                contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
        }
    }

    // --- Footer Info ---
    Rectangle {
        id: footerInfo
        anchors.bottom: parent.bottom; width: parent.width; height: 30; color: "#263238"
        RowLayout {
            anchors.fill: parent; anchors.margins: 10
            Text { text: "Device ID: PBHGM020100001"; color: "#95a5a6"; font.pixelSize: 10 }
            Item { Layout.fillWidth: true }
            Text { text: "Version: 2.0.3.4"; color: "#95a5a6"; font.pixelSize: 10 }
        }
    }

    // Component Switch
    component ModernSwitch : Switch {
        id: control
        indicator: Rectangle {
            implicitWidth: 40; implicitHeight: 20
            x: control.leftPadding; y: parent.height / 2 - height / 2
            radius: 10; color: control.checked ? "#2ecc71" : "#bdc3c7"
            Rectangle {
                x: control.checked ? parent.width - width - 2 : 2; y: 2
                width: 16; height: 16; radius: 8; color: "white"
                Behavior on x { NumberAnimation { duration: 150 } }
            }
        }
    }
}
