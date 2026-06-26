import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls.Material 2.15

Rectangle {
    id: root

    property var stackView
    anchors.fill: parent
    color: "#34495E"


    // --- DỮ LIỆU GIẢ LẬP (sẽ kết nối thực sau) ---
    property string internetStatus: "Connected (46ms)"
    property string localIp: "192.168.1.41"
    property string gateway: "192.168.1.1"
    property string dnsServer: "192.168.1.1"
    property string serverStatus: "Đã kết nối"
    property string serverUrl: "https://prism.hingom.com"
    property string serverResponse: "3929ms"
    property string lastCheck: "09:09:22"
    property string authCode: "200"
    property string authMessage: "Success"
    property string lastRequest: "2026-04-19 09:03:17"
    property string diagLog: "[09:09:22] Network diagnostics started"

    // Header
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 20
        height: 60 // Chiều cao chuẩn cho Header
        color: "transparent" // Hoặc màu nền nếu bạn muốn (#34495E)
        z: 10

        // 1. NÚT BACK
        Button {
            id: backButton
            text: "◀ Back"
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 100
            implicitHeight: 55

            // THÊM DÒNG NÀY
            hoverEnabled: true

            background: Rectangle {
                // CẬP NHẬT LOGIC MÀU: Nhấn -> Hover (Trỏ chuột) -> Bình thường
                color: backButton.pressed ? "#1d6fa5" : (backButton.hovered ? "#3498db" : "#2c3e50")
                radius: 8
                border.color: "#3498db"
                border.width: 1

                // Thêm hiệu ứng chuyển màu mượt mà (tùy chọn)
                Behavior on color { ColorAnimation { duration: 150 } }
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
                stackView.pop()
            }
        }

        // TIÊU ĐỀ (Căn giữa hoàn toàn trong Header)
        Text {
            text: "Chẩn đoán mạng"
            anchors.centerIn: parent
            color: "white"
            font.pixelSize: 20
            font.bold: true
        }
    }

    // Footer
    Rectangle {
        id: footer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 32
        color: "#263238"

        Text {
            text: "Device ID: PBHGM020100001"
            anchors.left: parent.left; anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            color: "#90A4AE"; font.pixelSize: 10
        }
        Text {
            text: "Version: 2.0.3.4"
            anchors.right: parent.right; anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            color: "#90A4AE"; font.pixelSize: 10
        }
    }

    // Content
    RowLayout {
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: footer.top
        anchors.margins: 16
        spacing: 16

        // ===== CỘT TRÁI =====
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: parent.width * 0.48
            color: "#2c3e50"
            radius: 8

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 0

                // Trạng thái mạng
                Text {
                    text: "Trạng thái mạng"
                    color: "white"; font.pixelSize: 15; font.bold: true
                    Layout.bottomMargin: 12
                }

                NetRow { label: "Kết nối Internet";  value: root.internetStatus; valueColor: "#00bcd4" }
                NetRow { label: "Địa chỉ IP nội bộ"; value: root.localIp;        valueColor: "#00bcd4" }
                NetRow { label: "Cổng";              value: root.gateway;         valueColor: "#00bcd4" }
                NetRow { label: "Máy chủ DNS";       value: root.dnsServer;       valueColor: "#00bcd4" }

                // Divider
                Rectangle { Layout.fillWidth: true; height: 1; color: "#546e7a"; Layout.topMargin: 12; Layout.bottomMargin: 12 }

                // Trạng thái máy chủ
                Text {
                    text: "Trạng thái máy chủ"
                    color: "white"; font.pixelSize: 15; font.bold: true
                    Layout.bottomMargin: 12
                }

                NetRow { label: "Máy chủ PRISM";    value: root.serverStatus;   valueColor: "#f39c12" }
                NetRow { label: "URL máy chủ";       value: root.serverUrl;       valueColor: "white";   valueFontSize: 11 }
                NetRow { label: "Thời gian phản hồi"; value: root.serverResponse; valueColor: "#f39c12" }
                NetRow { label: "Kiểm tra lần cuối"; value: root.lastCheck;       valueColor: "white" }

                // Divider
                Rectangle { Layout.fillWidth: true; height: 1; color: "#546e7a"; Layout.topMargin: 12; Layout.bottomMargin: 12 }

                // Prism Auth
                Text {
                    text: "Prism Auth"
                    color: "#f39c12"; font.pixelSize: 15; font.bold: true
                    Layout.bottomMargin: 12
                }

                NetRow { label: "Mã phản hồi";      value: root.authCode;        valueColor: "#00bcd4" }
                NetRow { label: "Thông báo phản hồi"; value: root.authMessage;    valueColor: "#2ecc71" }
                NetRow { label: "Yêu cầu cuối";      value: root.lastRequest;     valueColor: "white" }

                Item { Layout.fillHeight: true }
            }
        }

        // ===== CỘT PHẢI =====
        ColumnLayout {
            Layout.fillHeight: true
            Layout.fillWidth: true
            spacing: 12

            // Công cụ chẩn đoán
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 100
                color: "#2c3e50"
                radius: 8

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    Text {
                        text: "Công cụ chẩn đoán"
                        color: "white"; font.pixelSize: 15; font.bold: true
                    }

                    RowLayout {
                        spacing: 10

                        // Nút Kiểm tra Ping
                        Button {
                            id: btnPing
                            text: "Kiểm tra Ping"
                            implicitHeight: 47
                            hoverEnabled: true

                            background: Rectangle {
                                // Thứ tự ưu tiên: Nhấn (đậm nhất) -> Trỏ chuột (sáng) -> Bình thường
                                color: btnPing.pressed ? "#1565c0" : (btnPing.hovered ? "#42a5f5" : "#1976d2")
                                radius: 4

                                // Hiệu ứng mượt mà khi đổi màu
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }

                            contentItem: Text {
                                text: parent.text; color: "white"
                                font.pixelSize: 12; font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: {
                                root.diagLog += "\n[" + Qt.formatTime(new Date(), "hh:mm:ss") + "] Ping test started..."
                            }
                        }

                        // Nút Kiểm tra kết nối máy chủ
                        Button {
                            id: btnServer
                            text: "Kiểm tra kết nối máy chủ"
                            implicitHeight: 47
                            hoverEnabled: true

                            background: Rectangle {
                                color: btnServer.pressed ? "#1565c0" : (btnServer.hovered ? "#42a5f5" : "#1976d2")
                                radius: 4
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }

                            contentItem: Text {
                                text: parent.text; color: "white"
                                font.pixelSize: 12; font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: {
                                root.diagLog += "\n[" + Qt.formatTime(new Date(), "hh:mm:ss") + "] Server connection test started..."
                            }
                        }

                        // Nút Làm mới
                        Button {
                            id: btnRefresh
                            text: "Làm mới"
                            implicitHeight: 47
                            hoverEnabled: true

                            background: Rectangle {
                                // Màu xanh lá sáng lên khi hover
                                color: btnRefresh.pressed ? "#1a6b2a" : (btnRefresh.hovered ? "#2ecc71" : "#27ae60")
                                radius: 4
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }

                            contentItem: Text {
                                text: parent.text; color: "white"
                                font.pixelSize: 12; font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: {
                                root.diagLog += "\n[" + Qt.formatTime(new Date(), "hh:mm:ss") + "] Refreshing network status..."
                            }
                        }
                    }
                }
            }

            // Nhật ký chẩn đoán
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#2c3e50"
                radius: 8

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text {
                        text: "Nhật ký chẩn đoán"
                        color: "white"; font.pixelSize: 15; font.bold: true
                    }

                    // Log area
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: "#1a252f"
                        radius: 4

                        ScrollView {
                            anchors.fill: parent
                            anchors.margins: 8
                            clip: true

                            Text {
                                id: logText
                                text: root.diagLog
                                color: "#00ff41"
                                font.pixelSize: 12
                                font.family: "Courier New"
                                wrapMode: Text.WordWrap
                                width: parent.width
                            }
                        }
                    }

                    // Nút xóa + xuất
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Item { Layout.fillWidth: true }

                        // NÚT XÓA NHẬT KÝ
                        Button {
                            id: btnClearLog
                            text: "Xóa nhật ký"
                            implicitWidth: 110; implicitHeight: 47
                            hoverEnabled: true // Bật hiệu ứng hover

                            background: Rectangle {
                                // Nhấn: #555 | Hover: #78909c (sáng hơn) | Bình thường: #607d8b
                                color: btnClearLog.pressed ? "#455a64" : (btnClearLog.hovered ? "#78909c" : "#607d8b")
                                radius: 4

                                // Hiệu ứng chuyển màu mượt
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }

                            contentItem: Text {
                                text: parent.text; color: "white"
                                font.pixelSize: 11; font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: root.diagLog = ""
                        }

                        // NÚT XUẤT NHẬT KÝ
                        Button {
                            id: btnExportLog
                            text: "Xuất nhật ký"
                            implicitWidth: 110; implicitHeight: 47
                            hoverEnabled: true // Bật hiệu ứng hover

                            background: Rectangle {
                                // Nhấn: #1565c0 | Hover: #42a5f5 | Bình thường: #1976d2
                                color: btnExportLog.pressed ? "#1565c0" : (btnExportLog.hovered ? "#42a5f5" : "#1976d2")
                                radius: 4

                                // Hiệu ứng chuyển màu mượt
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }

                            contentItem: Text {
                                text: parent.text; color: "white"
                                font.pixelSize: 11; font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: {
                                root.diagLog += "\n[" + Qt.formatTime(new Date(), "hh:mm:ss") + "] Log exported."
                            }
                        }
                    }
                }
            }
        }
    }

    // --- COMPONENT ---
    component NetRow : RowLayout {
        property string label: ""
        property string value: ""
        property color valueColor: "white"
        property int valueFontSize: 12

        Layout.fillWidth: true
        Layout.preferredHeight: 24

        Text {
            text: label
            color: "white"; font.pixelSize: 12
            Layout.preferredWidth: 160
        }
        Text {
            text: value
            color: valueColor
            font.pixelSize: valueFontSize
            font.bold: valueColor !== "white"
            Layout.fillWidth: true
        }
    }
}
