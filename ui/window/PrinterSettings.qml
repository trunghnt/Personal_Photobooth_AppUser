import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.folderlistmodel

Rectangle {
    id: printerPage
    color: "#2c3e50"

    // ── Biến tạm ──
    property bool   tempColorCorrection: false
    property bool   tempAutoRotate:      false
    property bool   tempBorderless:      false
    property bool   tempHalfCut:         false
    property string selectedImagePath:   ""

    // ── Popup chọn 10 ảnh gần nhất ──
    Popup {
        id: photoPicker
        anchors.centerIn: parent
        width: 680
        height: 460
        modal: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            color: "#1a2a3a"
            radius: 10
            border.color: "#ff9800"
            border.width: 2
        }

        FolderListModel {
            id: folderModel
            folder: {
                if (typeof camController !== "undefined" && camController.photoSavePath !== "")
                    return "file:///" + camController.photoSavePath.replace(/\\/g, "/")
                return ""
            }
            nameFilters:  ["*.jpg", "*.jpeg", "*.png", "*.bmp"]
            sortField:    FolderListModel.Time
            sortReversed: true
            showDirs:     false
            showFiles:    true
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // ── Tiêu đề + nút đóng ──
            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "Chọn ảnh để in thử"
                    color: "white"; font.pixelSize: 18; font.bold: true
                    Layout.fillWidth: true
                }

                Button {
                    text: "✕"
                    implicitWidth: 32; implicitHeight: 32
                    background: Rectangle {
                        color: parent.pressed ? "#c0392b" : "#e74c3c"; radius: 4
                    }
                    contentItem: Text {
                        text: parent.text; color: "white"
                        font.bold: true; font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment:   Text.AlignVCenter
                    }
                    onClicked: photoPicker.close()
                }
            }

            // ── Đường dẫn thư mục ──
            Text {
                text: typeof camController !== "undefined"
                      ? "Thư mục: " + camController.photoSavePath
                      : "Thư mục: (chưa kết nối camera)"
                color: "#aaaaaa"; font.pixelSize: 11
                elide: Text.ElideLeft
                Layout.fillWidth: true
            }

            // ── Grid 10 ảnh gần nhất ──
            GridView {
                id: photoGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                cellWidth:  (width - 10) / 5
                cellHeight: cellWidth * 0.75 + 26
                clip: true
                model: Math.min(folderModel.count, 10)

                delegate: Item {
                    width:  photoGrid.cellWidth
                    height: photoGrid.cellHeight

                    property string filePath: index < folderModel.count
                                              ? folderModel.get(index, "fileURL").toString()
                                              : ""
                    property string fileName: index < folderModel.count
                                              ? folderModel.get(index, "fileName")
                                              : ""

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        color:        itemMouse.containsMouse ? "#2a3a4a" : "#0a1520"
                        border.color: itemMouse.containsMouse ? "#ff9800" : "#44ffffff"
                        border.width: itemMouse.containsMouse ? 2 : 1
                        radius: 4

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 4
                            spacing: 3

                            Image {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                source: filePath
                                fillMode: Image.PreserveAspectCrop
                                clip: true
                                asynchronous: true

                                BusyIndicator {
                                    anchors.centerIn: parent
                                    running: parent.status === Image.Loading
                                    visible: running
                                    width: 20; height: 20
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    color: "#111"
                                    visible: parent.status === Image.Error
                                    Text {
                                        anchors.centerIn: parent
                                        text: "⚠"; color: "#e74c3c"; font.pixelSize: 18
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: fileName
                                color: "#cccccc"; font.pixelSize: 9
                                elide: Text.ElideMiddle
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }

                        MouseArea {
                            id: itemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                selectedImagePath = filePath
                                photoPicker.close()
                            }
                        }
                    }
                }

                // Placeholder khi chưa có ảnh
                Text {
                    anchors.centerIn: parent
                    text: "Chưa có ảnh nào trong thư mục PhotoBooth"
                    color: "#888888"; font.pixelSize: 14
                    visible: folderModel.count === 0
                }
            }

            // ── Đếm ảnh ──
            Text {
                text: folderModel.count === 0
                      ? "Không có ảnh"
                      : "Hiển thị %1 ảnh mới nhất (tổng: %2)"
                .arg(Math.min(folderModel.count, 10))
                .arg(folderModel.count)
                color: "#888888"; font.pixelSize: 11
                Layout.alignment: Qt.AlignRight
            }
        }
    }

    MouseArea {
        x: 0
        y: 0
        width: parent.width
        height: parent.height
        onClicked: {}
    }

    Component.onCompleted: {
        tempColorCorrection = printer.colorCorrection
        tempAutoRotate      = printer.autoRotate
        tempBorderless      = printer.borderless
        tempHalfCut         = printer.halfCut
    }

    // 1. NÚT BACK
    Button {
        id: backButton
        text: "◀ Back"
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 20
        anchors.topMargin: 17
        implicitWidth: 100
        implicitHeight: 40
        z: 10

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
            tempColorCorrection = printer.colorCorrection
            tempAutoRotate      = printer.autoRotate
            tempBorderless      = printer.borderless
            tempHalfCut         = printer.halfCut

            if (typeof stackView !== "undefined")
                stackView.pop()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // --- TIÊU ĐỀ ---
        Text {
            text: "Cài đặt máy in giấy ảnh"
            color: "white"
            font.pixelSize: 24
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        RowLayout {
            spacing: 20
            Layout.fillHeight: true
            Layout.fillWidth: true

            // ================= CỘT TRÁI (60% width) =================
            ColumnLayout {
                Layout.preferredWidth: parent.width * 0.6
                spacing: 15

                // 1. CHỌN MÁY IN
                Rectangle {
                    id: selectPrinterBox
                    Layout.fillWidth: true
                    Layout.preferredHeight: 180
                    color: "#2c3e50"
                    radius: 5
                    border.color: "#ff9800"
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 15

                        Text {
                            text: "Chọn máy in"
                            color: "white"
                            font.pixelSize: 18
                            font.bold: true
                        }

                        ComboBox {
                            id: printerCombo
                            Layout.fillWidth: true
                            Layout.preferredHeight: 45
                            model: ["DNP QW-410"]

                            indicator: Text {
                                x: printerCombo.width - width - 15
                                y: (printerCombo.height - height) / 2
                                text: "▼"
                                font.pixelSize: 12
                                color: "black"
                            }

                            delegate: ItemDelegate {
                                width: printerCombo.width
                                text: modelData
                                highlighted: printerCombo.highlightedIndex === index
                            }

                            contentItem: Text {
                                leftPadding: 10
                                rightPadding: printerCombo.indicator.width + 20
                                text: printerCombo.displayText
                                font.pixelSize: 16
                                color: "#444"
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }

                            background: Rectangle {
                                implicitWidth: 120
                                implicitHeight: 40
                                color: "white"
                                border.color: "#bdc3c7"
                                radius: 2
                            }
                        }

                        Button {
                            text: "Làm mới máy in"
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: 180
                            Layout.preferredHeight: 40

                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 14
                                font.bold: true
                                color: "white"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            background: Rectangle {
                                color: parent.down ? "#e68a00" : "#ff9800"
                                radius: 2
                            }

                            onClicked: printer.refreshPrinter()
                        }
                    }
                }

                // 2. TRẠNG THÁI MÁY IN
                Rectangle {
                    id: printerStatusBox
                    Layout.fillWidth: true
                    Layout.preferredHeight: 275
                    color: "#1a2a3a"
                    radius: 5
                    border.color: "#ff9800"
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 10

                        Text {
                            text: "Trạng thái máy in"
                            color: "white"
                            font.pixelSize: 18
                            font.bold: true
                            Layout.bottomMargin: 5
                        }

                        GridLayout {
                            columns: 4
                            columnSpacing: 15
                            rowSpacing: 6
                            Layout.fillWidth: true

                            // --- HÀNG 1 ---
                            Text { text: "Tên máy in"; color: "white"; font.pixelSize: 14; Layout.preferredWidth: 100 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text {
                                    anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.printerName
                                    color: "#ff9800"; font.bold: true; font.pixelSize: 13
                                }
                            }

                            Text { text: "Trạng thái"; color: "white"; font.pixelSize: 14; Layout.preferredWidth: 100 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text {
                                    anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.printerStatus
                                    color: (printer.printerStatus === "Sẵn sàng" ||
                                            printer.printerStatus === "Đã kết nối")
                                           ? "#2ecc71" : "#e74c3c"
                                    font.bold: true; font.pixelSize: 13
                                }
                            }

                            // --- HÀNG 2 ---
                            Text { text: "Số seri"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.serialNumber
                                    color: "#333"; font.pixelSize: 13 }
                            }

                            Text { text: "Phiên bản FW"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.firmwareVersion
                                    color: "#333"; font.pixelSize: 13 }
                            }

                            // --- HÀNG 3 ---
                            Text { text: "Tổng số bản in"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.totalPrints.toString()
                                    color: "#333"; font.pixelSize: 13 }
                            }

                            Text { text: "Boot FW"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.bootFirmware
                                    color: "#333"; font.pixelSize: 13 }
                            }

                            // --- HÀNG 4 ---
                            Text { text: "Số lần đầu in"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.headCount.toString()
                                    color: "#333"; font.pixelSize: 13 }
                            }

                            Text { text: "In còn lại"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.remainingPrints.toString()
                                    color: printer.remainingPrints < 20 ? "#e74c3c" : "#333"
                                    font.bold: printer.remainingPrints < 20
                                    font.pixelSize: 13 }
                            }

                            // --- HÀNG 5 ---
                            Text { text: "Trạng thái in"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.printStatus
                                    color: "#333"; font.pixelSize: 13 }
                            }

                            Text { text: "Thông báo in"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.printMessage
                                    color: "#333"; font.pixelSize: 13 }
                            }

                            // --- HÀNG 6 ---
                            Text { text: "Số lượng giấy"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.paperCount.toString()
                                    color: "#333"; font.pixelSize: 13 }
                            }

                            Text { text: "Mã lỗi"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text { anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.errorCode
                                    color: printer.errorCode === "None" ? "#333" : "#e74c3c"
                                    font.bold: printer.errorCode !== "None"
                                    font.pixelSize: 13 }
                            }

                            // --- HÀNG 7 ---
                            Text { text: "Ribbon Type"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text {
                                    anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.ribbonType
                                    color: "#333"; font.pixelSize: 13 }
                            }

                            Text { text: "Ribbon Remain"; color: "white"; font.pixelSize: 14 }
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 25; color: "#e0e0e0"; radius: 2
                                Text {
                                    anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                                    text: printer.ribbonRemain.toString()
                                    color: printer.ribbonRemain < 20 ? "#e74c3c" : "#333"
                                    font.bold: printer.ribbonRemain < 20
                                    font.pixelSize: 13 }
                            }
                        }
                    }
                }

                // 3. NHẬT KÝ MÁY IN
                Rectangle {
                    id: printerLogBox
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredHeight: 200
                    color: "transparent"
                    radius: 5
                    border.color: "#ff9800"
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 10

                        Text {
                            text: "Nhật ký máy in"
                            color: "white"
                            font.pixelSize: 18
                            font.bold: true
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            color: "#0a1520"
                            border.color: "#44ffffff"
                            border.width: 1
                            radius: 2
                            clip: true

                            Flickable {
                                id: logFlickable
                                anchors.fill: parent
                                anchors.margins: 10
                                contentWidth:  width
                                contentHeight: logArea.implicitHeight
                                clip: true

                                // Tự động scroll xuống cuối khi có log mới
                                onContentHeightChanged: {
                                    if (contentHeight > height)
                                        contentY = contentHeight - height
                                }

                                Text {
                                    id: logArea
                                    width: logFlickable.width
                                    wrapMode: Text.WordWrap
                                    textFormat: Text.PlainText
                                    color: "white"
                                    font.family: "Consolas"
                                    font.pixelSize: 13
                                    text: printer.printLog
                                }

                                ScrollBar.vertical: ScrollBar {
                                    policy: ScrollBar.AsNeeded
                                }
                            }
                        }
                    }
                }
            }

            // ================= CỘT PHẢI (40% width) =================
            ColumnLayout {
                Layout.preferredWidth: parent.width * 0.4
                Layout.fillHeight: true
                spacing: 15

                // --- CỘT PHẢI: IN THỬ ---
                Rectangle {
                    id: testPrintBox
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: "transparent"
                    radius: 5
                    border.color: "#ff9800"
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 12

                        Text {
                            text: "In thử"
                            color: "white"
                            font.pixelSize: 18
                            font.bold: true
                        }

                        // 1. Khung hiển thị hình ảnh mẫu
                        Rectangle {
                            id: imagePreviewFrame
                            Layout.fillWidth: true
                            Layout.preferredHeight: parent.height * 0.45
                            color: "#0a1520"
                            border.color: "#44ffffff"
                            border.width: 1
                            radius: 2
                            clip: true

                            Image {
                                id: previewImage
                                anchors.fill: parent
                                fillMode: Image.PreserveAspectFit
                                source: selectedImagePath
                                visible: selectedImagePath !== ""
                            }

                            Text {
                                anchors.centerIn: parent
                                text: "Hình ảnh thử"
                                color: "#88ffffff"
                                font.pixelSize: 14
                                visible: selectedImagePath === ""
                            }
                        }

                        // 2. Nhóm Tùy chọn thử
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: "Tùy chọn thử"
                                color: "white"
                                font.pixelSize: 14
                                font.bold: true
                                Layout.bottomMargin: 2
                            }

                            Component {
                                id: customCheckBox
                                RowLayout {
                                    id: control
                                    property string labelText: ""
                                    property bool checked: false
                                    spacing: 12
                                    Layout.fillWidth: false

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: control.checked = !control.checked
                                    }

                                    Rectangle {
                                        width: 18; height: 18
                                        color: "transparent"
                                        border.color: "#ff9800"
                                        border.width: 1
                                        radius: 2

                                        Text {
                                            anchors.centerIn: parent
                                            text: "✓"
                                            color: "#ff9800"
                                            font.bold: true
                                            font.pixelSize: 14
                                            visible: control.checked
                                        }
                                    }

                                    Text {
                                        text: labelText
                                        color: "white"
                                        font.pixelSize: 13
                                    }
                                }
                            }

                            Loader {
                                id: colorLoader
                                sourceComponent: customCheckBox
                                onLoaded: {
                                    item.labelText = "Chỉnh màu"
                                    item.checked = tempColorCorrection
                                    item.checkedChanged.connect(function() {
                                        tempColorCorrection = item.checked
                                    })
                                }
                                Connections {
                                    target: printerPage
                                    function onTempColorCorrectionChanged() {
                                        if (colorLoader.item) colorLoader.item.checked = tempColorCorrection
                                    }
                                }
                            }

                            Loader {
                                id: rotateLoader
                                sourceComponent: customCheckBox
                                onLoaded: {
                                    item.labelText = "Tự động xoay"
                                    item.checked = tempAutoRotate
                                    item.checkedChanged.connect(function() {
                                        tempAutoRotate = item.checked
                                    })
                                }
                                Connections {
                                    target: printerPage
                                    function onTempAutoRotateChanged() {
                                        if (rotateLoader.item) rotateLoader.item.checked = tempAutoRotate
                                    }
                                }
                            }

                            Loader {
                                id: borderLoader
                                sourceComponent: customCheckBox
                                onLoaded: {
                                    item.labelText = "Không viền"
                                    item.checked = tempBorderless
                                    item.checkedChanged.connect(function() {
                                        tempBorderless = item.checked
                                    })
                                }
                                Connections {
                                    target: printerPage
                                    function onTempBorderlessChanged() {
                                        if (borderLoader.item) borderLoader.item.checked = tempBorderless
                                    }
                                }
                            }

                            Loader {
                                id: halfCutLoader
                                sourceComponent: customCheckBox
                                onLoaded: {
                                    item.labelText = "Half Cut (2x6 x 2)"
                                    item.checked = tempHalfCut
                                    item.checkedChanged.connect(function() {
                                        tempHalfCut = item.checked
                                    })
                                }
                                Connections {
                                    target: printerPage
                                    function onTempHalfCutChanged() {
                                        if (halfCutLoader.item) halfCutLoader.item.checked = tempHalfCut
                                    }
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        // 3. Nhóm nút bấm
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            Layout.bottomMargin: 5

                            // --- Nút Chọn hình ảnh ---
                            Button {
                                id: selectImageButton
                                text: "Chọn hình ảnh"
                                Layout.fillWidth: true
                                Layout.preferredHeight: 40

                                contentItem: Text {
                                    text: selectImageButton.text
                                    font.pixelSize: 14; font.bold: true; color: "white"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }

                                background: Rectangle {
                                    color: selectImageButton.down ? "#357abd" : "#4a90e2"
                                    radius: 4
                                    border.color: selectImageButton.hovered ? "#ffffff" : "transparent"
                                    border.width: 1
                                }

                                onClicked: photoPicker.open()   // ← mở popup 10 ảnh gần nhất
                            }

                            Button {
                                id: testPrintButton
                                text: "In thử"
                                Layout.fillWidth: true
                                Layout.preferredHeight: 40

                                // 1. BỎ ĐIỀU KIỆN selectedImagePath !== "" ĐỂ NÚT LUÔN SÁNG KHI CÓ MÁY IN
                                enabled: printerSettings.printerStatus !== "Chưa kết nối" &&
                                         printerSettings.printerStatus !== "Không tìm thấy máy in"

                                contentItem: Text {
                                    text: testPrintButton.text
                                    font.pixelSize: 14; font.bold: true; color: "white"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }

                                background: Rectangle {
                                    color: !testPrintButton.enabled ? "#888888"
                                                                    : testPrintButton.down ? "#e68a00" : "#ff9800"
                                    radius: 4
                                    border.color: testPrintButton.hovered ? "#ffffff" : "transparent"
                                    border.width: 1
                                }

                                onClicked: {
                                    printerSettings.colorCorrection = tempColorCorrection
                                    printerSettings.autoRotate      = tempAutoRotate
                                    printerSettings.borderless      = tempBorderless
                                    printerSettings.halfCut         = tempHalfCut

                                    // 2. TẠO ĐƯỜNG DẪN ẢNH TEST
                                    // Nếu bạn muốn lấy ảnh online để test nhanh:
                                    let testPath = "../../assets/images/image_logo.png"

                                    // HOẶC nếu đã có ảnh trong project (file qrc):
                                    // let testPath = "qrc:/images/test_pattern.png"

                                    // HOẶC nếu có ảnh sẵn trong ổ đĩa máy tính (ví dụ Windows):
                                    // let testPath = "file:///C:/test_image.jpg"

                                    // Nếu người dùng đã chọn ảnh thì in ảnh đó, nếu chưa thì in ảnh test bất kỳ phía trên
                                    let finalPath = selectedImagePath !== "" ? selectedImagePath : testPath

                                    printerSettings.testPrint(finalPath)
                                }
                            }
                        }
                    }
                }

                // Nút Lưu cài đặt
                Timer {
                    id: saveFeedbackTimer
                    interval: 2000
                    repeat: false
                    onTriggered: {
                        saveSettingsButton.text = "Lưu cài đặt"
                    }
                }

                Button {
                    id: saveSettingsButton
                    text: "Lưu cài đặt"
                    Layout.alignment: Qt.AlignRight
                    implicitWidth: 150
                    implicitHeight: 45

                    contentItem: Text {
                        text: saveSettingsButton.text
                        font.pixelSize: 14; font.bold: true; color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: saveSettingsButton.text === "Đã lưu ✓"
                               ? "#1565C0"
                               : (saveSettingsButton.down ? "#0D47A1" : "#5cb85c")
                        radius: 4
                        border.color: saveSettingsButton.hovered ? "#ffffff" : "transparent"
                        border.width: 1
                        opacity: saveSettingsButton.hovered ? 0.9 : 1.0
                    }

                    onClicked: {
                        printer.colorCorrection = tempColorCorrection
                        printer.autoRotate      = tempAutoRotate
                        printer.borderless      = tempBorderless
                        printer.halfCut         = tempHalfCut

                        printer.saveSettings()

                        text = "Đã lưu ✓"
                        saveFeedbackTimer.restart()
                    }
                }
            }
        }
    }
}
