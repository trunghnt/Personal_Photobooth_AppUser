import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root

    property var stackView
    anchors.fill: parent
    color: "#34495E" // Màu nền đồng bộ với Event Settings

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
            hoverEnabled: true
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
            text: "LocalDB Monitor"
            anchors.centerIn: parent
            color: "white"; font.pixelSize: 22; font.bold: true
        }
    }

    ColumnLayout {
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: footer.top
        anchors.margins: 20
        spacing: 15

        // --- Thanh trạng thái (Status Bar) ---
        Rectangle {
            Layout.fillWidth: true
            height: 40
            color: "#2c3e50"
            radius: 4

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 15; anchors.rightMargin: 15
                spacing: 30 // Khoảng cách giữa cụm chỉ số và đường dẫn DB

                //
                // Cái này sẽ đẩy toàn bộ nội dung bên dưới ra giữa
                Item { Layout.fillWidth: true }

                //
                RowLayout {
                    spacing: 20
                    Text { text: "Pending: <font color='#f1c40f'>0</font>"; color: "white"; font.bold: true; textFormat: Text.StyledText }
                    Text { text: "Processing: <font color='#3498db'>0</font>"; color: "white"; font.bold: true; textFormat: Text.StyledText }
                    Text { text: "Completed: <font color='#2ecc71'>0</font>"; color: "white"; font.bold: true; textFormat: Text.StyledText }
                    Text { text: "Failed: <font color='#e74c3c'>0</font>"; color: "white"; font.bold: true; textFormat: Text.StyledText }
                    Text { text: "Total: 0"; color: "white"; font.bold: true }
                }

                //
                Text {
                    id: dbPathText
                    text: "DB: C:\\Users\\PL\\Documents\\PhotoLive\\Settings\\PhotoLive.db"
                    color: "#bdc3c7"; font.pixelSize: 11
                    Layout.maximumWidth: 400
                    elide: Text.ElideMiddle
                    // Thêm một chút lề trái để tách biệt với cụm số
                    Layout.leftMargin: 10
                }

                // --- BƯỚC 4: Spacer bên phải ngoài cùng ---

                Item { Layout.fillWidth: true }
            }
        }

        // --- Bảng dữ liệu (Data Table Area) ---
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#1a1a1a"
            border.color: "#7f8c8d"
            radius: 4
            clip: true

            // Header của bảng
            Rectangle {
                id: tableHeader
                width: parent.width; height: 35
                color: "#2c3e50"
                Row {
                    anchors.fill: parent; anchors.leftMargin: 5
                    spacing: 0
                    property var cols: ["Id", "ApType", "Status", "Retry", "S3Img", "S3Vid", "TransactionId", "SessionId", "CreatedAt", "LastRetryAt", "LastError","PendingImgPath","PendingVidPath"]
                    Repeater {
                        model: parent.cols
                        Rectangle {
                            width: index === 0 ? 40 : (parent.width - 40) / (parent.cols.length - 1)
                            height: parent.height; color: "transparent"; border.color: "#7f8c8d"
                            Text { text: modelData; color: "white"; font.bold: true; font.pixelSize: 11; anchors.centerIn: parent }
                        }
                    }
                }
            }

            // Vùng hiển thị dữ liệu (Hiện đang trống như ảnh mẫu)
            Text {
                anchors.centerIn: parent
                //text:
                //color:
                visible: true // Bạn sẽ ẩn đi khi có dữ liệu thật
            }
        }

        // --- Nhóm nút điều khiển (Control Buttons) ---
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 15
            Layout.bottomMargin: 10

            Button {
                text: "Refresh"
                implicitWidth: 120; implicitHeight: 40
                onClicked: console.log("Refreshing database...")
                background: Rectangle { color: parent.hovered ? "#3d566e" : "#2c3e50"; radius: 4; border.color: "#bdc3c7" }
                contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }

            Button {
                text: "Clear Completed"
                implicitWidth: 150; implicitHeight: 40
                onClicked: console.log("Clearing completed records...")
                background: Rectangle { color: parent.hovered ? "#3d566e" : "#2c3e50"; radius: 4; border.color: "#bdc3c7" }
                contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }

            Button {
                text: "Clear All"
                implicitWidth: 120; implicitHeight: 40
                onClicked: console.log("Clearing all records...")
                background: Rectangle { color: parent.pressed ? "#c0392b" : (parent.hovered ? "#e74c3c" : "#d32f2f"); radius: 4 }
                contentItem: Text { text: parent.text; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
        }
    }

    // --- Footer ---
    Rectangle {
        id: footer
        anchors.bottom: parent.bottom; width: parent.width; height: 40; color: "#263238"
        RowLayout {
            anchors.fill: parent; anchors.margins: 15
            Text { text: "Device ID: PBHGM020100001"; color: "#95a5a6"; font.pixelSize: 10 }
            Item { Layout.fillWidth: true }
            Text { text: "Version: 2.0.3.4"; color: "#95a5a6"; font.pixelSize: 10 }
        }
    }
}
