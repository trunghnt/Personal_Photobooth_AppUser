import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: cameraScreen
    color: "#1a1a1a"
    anchors.fill: parent

    property int countdownValue: 0
    property bool showSavedMessage: false

    Timer {
        id: savedMessageTimer
        interval: 2000
        repeat: false
        onTriggered: cameraScreen.showSavedMessage = false
    }

    Timer {
        id: countdownTimer
        interval: 1000
        repeat: true
        onTriggered: {
            if (cameraScreen.countdownValue > 1) {
                cameraScreen.countdownValue -= 1
            } else {
                cameraScreen.countdownValue = 0
                countdownTimer.stop()
                camController.takePhoto()
            }
        }
    }

    // Nút Back được thiết kế lại, lùi xuống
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
            if (stackView)
                stackView.pop()
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 12

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: cameraScreen.width * 0.25
            spacing: 10

            // Khoảng đệm để tránh bị nút Back che
            Item {
                Layout.preferredHeight: 60
                Layout.fillWidth: true
            }

            Text {

                text: {

                    if (cameraScreen.countdownValue > 0)
                        return "ĐANG ĐẾM NGƯỢC..."

                    switch (camController.connectionStatus) {

                    case 0:
                        return "ĐANG KẾT NỐI CAMERA..."

                    case 1:
                        return "LIVE STREAM (CANON R100) - READY"

                    case 2:
                        return "LỖI KẾT NỐI CAMERA!"

                    case 3:
                        return "CAMERA ĐÃ NGẮT KẾT NỐI"

                    case 4:
                        return "ĐANG KẾT NỐI LẠI CAMERA..."

                    default:
                        return "KHÔNG XÁC ĐỊNH"
                    }
                }

                color: {

                    if (cameraScreen.countdownValue > 0)
                        return "#f1c40f"

                    switch (camController.connectionStatus) {

                    case 1:
                        return "#3498db"

                    case 4:
                        return "#f39c12"

                    case 0:
                        return "#95a5a6"

                    default:
                        return "#e74c3c"
                    }
                }

                font.pixelSize: 16
                font.bold: true
            }

            Rectangle {
                id: liveViewContainer
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "black"; radius: 5; clip: true
                border.color: "#33ffffff"; border.width: 1

                Image {
                    id: livePreview
                    anchors.fill: parent
                    source: camController.connectionStatus === 1
                            ? "image://live/view/" + camController.liveViewImage
                            : ""
                    fillMode: Image.PreserveAspectFit
                    cache: false
                    asynchronous: true
                    visible: camController.connectionStatus === 1
                }

                Rectangle {
                    anchors.fill: parent
                    color: "#1a1a1a"
                    visible: camController.connectionStatus !== 1
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 20

                        BusyIndicator {
                            Layout.alignment: Qt.AlignHCenter
                            running: camController.connectionStatus === 0
                                     || camController.connectionStatus === 4

                            visible: running
                        }
                        Text {

                            text: {

                                switch (camController.connectionStatus) {

                                case 0:
                                    return "Đang kết nối camera..."

                                case 2:
                                    return "KHÔNG TÌM THẤY CAMERA"

                                case 3:
                                    return "CAMERA ĐÃ NGẮT KẾT NỐI"

                                case 4:
                                    return "Đang kết nối lại..."

                                default:
                                    return "Vui lòng đợi..."
                                }
                            }

                            color: "white"
                            font.pixelSize: 20
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: "#aa000000"
                    visible: cameraScreen.countdownValue > 0
                    Text {
                        anchors.centerIn: parent
                        text: cameraScreen.countdownValue
                        color: "white"
                        font.pixelSize: 120
                        font.bold: true
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10

                Button {
                    implicitWidth: 160; implicitHeight: 40
                    text: "CHỤP THỬ"
                    enabled: camController.connectionStatus === 1 && !savedMessageTimer.running && cameraScreen.countdownValue === 0
                    onClicked: { cameraScreen.countdownValue = 3; countdownTimer.start() }
                }

                Button {
                    implicitWidth: 160; implicitHeight: 40
                    text: cameraScreen.showSavedMessage ? "✓ Đã lưu!" : "Lưu cài đặt"
                    enabled: camController.connectionStatus === 1
                    background: Rectangle {
                        color: cameraScreen.showSavedMessage ? "#27ae60" : (parent.pressed ? "#1d6fa5" : "#3498db")
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {

                        camController.saveSettings()

                        cameraScreen.showSavedMessage = true

                        savedMessageTimer.restart()
                    }
                }
            }
        }

        // ========== CỘT PHẢI (giữ nguyên toàn bộ) ==========
        ColumnLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: 500
            Layout.fillHeight: true
            spacing: 6
            clip: true

            // 1. CAMERA SETTINGS
            ControlBox {
                title: "Camera Settings"
                Layout.fillWidth: true
                Layout.preferredHeight: 195
                Layout.maximumHeight: 195
                GridLayout {
                    anchors.fill: parent; anchors.margins: 8; anchors.topMargin: 22
                    columns: 4; rowSpacing: 5; columnSpacing: 8

                    SettingLabel { text: "Chế độ AE" }

                    SettingCombo {
                        id: aeCombo

                        model: ["M", "P", "Av", "Tv"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentAeMode)
                        }

                        Connections {
                            target: camController

                            function onCurrentAeModeChanged() {
                                aeCombo.currentIndex =
                                        aeCombo.find(camController.currentAeMode)
                            }
                        }

                        onActivated: {
                            camController.setSetting("AE", currentText)
                        }
                    }

                    SettingLabel { text: "Chụp liên tục" }
                    SettingCombo {
                        model: ["Single", "Continuous"]
                        onActivated: camController.setSetting("DriveMode", currentText)
                    }

                    SettingLabel { text: "Tốc độ (Tv)" }

                    SettingCombo {
                        id: tvCombo

                        model: ["125", "160", "200", "250"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentTv)
                        }

                        Connections {
                            target: camController

                            function onCurrentTvChanged() {
                                tvCombo.currentIndex =
                                        tvCombo.find(camController.currentTv)
                            }
                        }

                        onActivated: {
                            camController.setSetting("Tv", currentText)
                        }
                    }


                    SettingLabel { text: "Khẩu độ (Av)" }

                    SettingCombo {
                        id: avCombo

                        model: ["4.0", "5.6", "8.0", "11"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentAv)
                        }

                        Connections {
                            target: camController

                            function onCurrentAvChanged() {
                                avCombo.currentIndex =
                                        avCombo.find(camController.currentAv)
                            }
                        }

                        onActivated: {
                            camController.setSetting("Av", currentText)
                        }
                    }

                    SettingLabel { text: "ISO" }

                    SettingCombo {
                        id: isoCombo

                        model: ["Auto", "100", "400", "1600"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentIso)
                        }

                        Connections {
                            target: camController

                            function onCurrentIsoChanged() {
                                isoCombo.currentIndex =
                                        isoCombo.find(camController.currentIso)
                            }
                        }

                        onActivated: {
                            camController.setSetting("ISO", currentText)
                        }
                    }

                    SettingLabel { text: "Bù sáng" }

                    SettingCombo {
                        id: exposureCombo

                        model: ["-2", "-1", "0", "+1", "+2"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentExposure)
                        }

                        Connections {
                            target: camController

                            function onCurrentExposureChanged() {
                                exposureCombo.currentIndex =
                                        exposureCombo.find(camController.currentExposure)
                            }
                        }

                        onActivated: {
                            camController.setSetting("Exposure", currentText)
                        }
                    }

                    SettingLabel { text: "Cân bằng trắng" }

                    SettingCombo {
                        id: wbCombo

                        model: ["Auto", "Daylight", "Cloudy"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentWB)
                        }

                        Connections {
                            target: camController

                            function onCurrentWBChanged() {
                                wbCombo.currentIndex =
                                        wbCombo.find(camController.currentWB)
                            }
                        }

                        onActivated: {
                            camController.setSetting("WB", currentText)
                        }
                    }
                    SettingLabel { text: "Đo sáng" }

                    SettingCombo {
                        id: meteringCombo

                        model: ["Evaluative", "Spot"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentMetering)
                        }

                        Connections {
                            target: camController

                            function onCurrentMeteringChanged() {
                                meteringCombo.currentIndex =
                                        meteringCombo.find(camController.currentMetering)
                            }
                        }

                        onActivated: {
                            camController.setSetting("Metering", currentText)
                        }
                    }

                    SettingLabel { text: "Chất lượng hình ảnh" }

                    SettingCombo {
                        id: qualityCombo

                        model: ["LJF", "RAW", "RAW+L"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentQuality)
                        }

                        Connections {
                            target: camController

                            function onCurrentQualityChanged() {
                                qualityCombo.currentIndex =
                                        qualityCombo.find(camController.currentQuality)
                            }
                        }

                        onActivated: {
                            camController.setSetting("Quality", currentText)
                        }
                    }

                    SettingLabel { text: "Chế độ flash" }

                    SettingCombo {
                        id: flashCombo

                        model: ["0xFFFFFFFF", "AUTO", "OFF", "ON"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentFlash)
                        }

                        Connections {
                            target: camController

                            function onCurrentFlashChanged() {
                                flashCombo.currentIndex =
                                        flashCombo.find(camController.currentFlash)
                            }
                        }

                        onActivated: {
                            camController.setSetting("Flash", currentText)
                        }
                    }

                    SettingLabel { text: "Chế độ AF EVF" }

                    SettingCombo {
                        id: afCombo

                        model: ["1-point AF", "Tracking"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentAFMode)
                        }

                        Connections {
                            target: camController

                            function onCurrentAFModeChanged() {
                                afCombo.currentIndex =
                                        afCombo.find(camController.currentAFMode)
                            }
                        }

                        onActivated: {
                            camController.setSetting("AFMode", currentText)
                        }
                    }

                    SettingLabel { text: "Phong cách ảnh" }

                    SettingCombo {
                        id: pictureStyleCombo

                        model: ["Standard", "Portrait"]

                        Component.onCompleted: {
                            currentIndex = find(camController.currentPictureStyle)
                        }

                        Connections {
                            target: camController

                            function onCurrentPictureStyleChanged() {
                                pictureStyleCombo.currentIndex =
                                        pictureStyleCombo.find(camController.currentPictureStyle)
                            }
                        }

                        onActivated: {
                            camController.setSetting("PictureStyle", currentText)
                        }
                    }
                }
            }

            // 2. LIVEVIEW & CHỤP
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 50; Layout.maximumHeight: 50
                spacing: 6
                ControlBox {
                    title: "Điều khiển LiveView"
                    Layout.fillWidth: true; Layout.fillHeight: true
                    RowLayout {
                        anchors.fill: parent; anchors.topMargin: 22; anchors.bottomMargin: 5
                        anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 4
                        BlueBtn { text: "Bắt đầu"; onClicked: camController.startCamera() }
                        BlueBtn { text: "Dừng"; onClicked: camController.stopCamera() }
                        BlueBtn { text: "AF Bật"; onClicked: camController.halfPress() }
                        BlueBtn {text: "AF Tắt"; onClicked: camController.releaseShutter()}
                    }
                }
                ControlBox {
                    title: "Điều khiển chụp"
                    Layout.fillWidth: true; Layout.fillHeight: true
                    RowLayout {
                        anchors.fill: parent; anchors.topMargin: 22; anchors.bottomMargin: 5
                        anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 4
                        BlueBtn { text: "Nhấn nửa"; onClicked: camController.halfPress() }
                        BlueBtn { text: "Nhấn hết"; onClicked: camController.fullPress() }
                        BlueBtn {
                            text: "Chụp"
                            onClicked: {
                                if (cameraScreen.countdownValue === 0) {
                                    if (!countdownTimer.running) {
                                        cameraScreen.countdownValue = 3
                                        countdownTimer.start()
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 3. LẤY NÉT & VỊ TRÍ
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 170
                Layout.maximumHeight: 170
                spacing: 6
                ControlBox {
                    title: "Điều khiển lấy nét"
                    Layout.fillWidth: true; Layout.fillHeight: true
                    RowLayout {
                        id: layNetLayout
                        anchors.top: parent.top; anchors.topMargin: 22
                        anchors.left: parent.left; anchors.right: parent.right
                        anchors.bottom: parent.bottom; anchors.bottomMargin: 5
                        anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 8
                        ColumnLayout {
                            spacing: 3; Layout.fillWidth: true
                            Text { text: "Gần"; color: "white"; font.pixelSize: 9; Layout.alignment: Qt.AlignHCenter }
                            BlueBtn { text: ">>>"; onClicked: camController.driveLens(0x0003) }
                            BlueBtn { text: ">>";  onClicked: camController.driveLens(0x0002) }
                            BlueBtn { text: ">";   onClicked: camController.driveLens(0x0001) }
                        }
                        ColumnLayout {
                            spacing: 3; Layout.fillWidth: true
                            Text { text: "Xa"; color: "white"; font.pixelSize: 9; Layout.alignment: Qt.AlignHCenter }
                            BlueBtn { text: "<<<"; onClicked: camController.driveLens(0x8003) }
                            BlueBtn { text: "<<";  onClicked: camController.driveLens(0x8002) }
                            BlueBtn { text: "<";   onClicked: camController.driveLens(0x8001) }
                        }
                    }
                }
            }

            // 4. ZOOM & ĐIỀU KHIỂN KHÁC
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 90
                Layout.maximumHeight: 90
                spacing: 6
                ControlBox {
                    title: "Điều khiển zoom"
                    Layout.fillWidth: true; Layout.fillHeight: true
                    RowLayout {
                        anchors.fill: parent; anchors.topMargin: 22; anchors.bottomMargin: 5
                        anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 8
                        BlueBtn { text: "Vừa khung"; height: 30; onClicked: camController.setSetting("Zoom", "1") }
                        BlueBtn { text: "Phóng to"; height: 30; onClicked: camController.setSetting("Zoom", "5") }
                    }
                }
                ControlBox {
                    title: "Điều khiển khác"
                    Layout.fillWidth: true; Layout.fillHeight: true
                    GridLayout {
                        anchors.fill: parent
                        anchors.topMargin: 22
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        anchors.bottomMargin: 8
                        columns: 2
                        rowSpacing: 6
                        columnSpacing: 10

                        BlueBtn { text: "WB"; height: 28; onClicked: camController.setSetting("Action", "DoWB") }
                        BlueBtn { text: "Điểm AF"; height: 28; onClicked: camController.setSetting("Action", "ToggleAFGrid") }
                        BlueBtn { text: "Kiểm tra"; height: 28; onClicked: camController.setSetting("Action", "CheckStatus") }
                        BlueBtn {

                            text: camController.connectionStatus === 4
                                  ? "Đang reconnect..."
                                  : "Kết nối lại"

                            enabled: camController.connectionStatus !== 4

                            onClicked: {

                                if (camController.connectionStatus !== 4) {
                                    camController.restartCamera()
                                }
                            }
                        }                    }
                }
            }

            // 5 & 6. REMOTE CONTROL + ẢNH CHỤP GẦN ĐÂY
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 6

                ControlBox {
                    title: "Remote Control"
                    Layout.preferredWidth: 350
                    Layout.maximumWidth: 350
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        anchors.topMargin: 22
                        spacing: 8

                        RowLayout {
                            spacing: 8; Layout.fillWidth: true
                            Text { text: "Thiết bị"; color: "white"; font.pixelSize: 10; Layout.preferredWidth: 55 }
                            Rectangle {
                                Layout.fillWidth: true; height: 24; color: "white"; radius: 2
                                Text { anchors.centerIn: parent; text: "마이크 (USB Audio Device)"; font.pixelSize: 10; color: "black" }
                            }
                            Rectangle {
                                width: 40; height: 24; color: "#27ae60"; radius: 2
                                Text { anchors.centerIn: parent; text: "ON"; color: "white"; font.bold: true; font.pixelSize: 10 }
                            }
                        }

                        RowLayout {
                            spacing: 8; Layout.fillWidth: true
                            Text { text: "Độ nhạy"; color: "white"; font.pixelSize: 10; Layout.preferredWidth: 55 }
                            Slider {
                                id: volSlider
                                Layout.fillWidth: true; height: 22
                                from: 0; to: 100; value: 37
                                onMoved: camController.setSetting("MicSensitivity", Math.floor(value).toString())
                            }
                            Rectangle {
                                width: 35; height: 24; color: "transparent"
                                border.color: "#3498db"; border.width: 1; radius: 2
                                Text { anchors.centerIn: parent; text: Math.floor(volSlider.value); color: "#3498db"; font.bold: true; font.pixelSize: 11 }
                            }
                        }

                        Button {
                            Layout.fillWidth: true; implicitHeight: 26
                            text: "Lưu độ nhạy"
                            contentItem: Text {
                                text: parent.text; color: "white"; font.pixelSize: 10; font.bold: true
                                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle { color: parent.pressed ? "#1d6fa5" : "#3498db"; radius: 3 }
                            onClicked: camController.setSetting("Action", "SaveMicConfig")
                        }

                        RowLayout {
                            spacing: 8; Layout.fillWidth: true
                            Text { text: "Mức độ"; color: "white"; font.pixelSize: 10; Layout.preferredWidth: 55 }
                            Rectangle {
                                Layout.fillWidth: true; height: 8; color: "#000"; radius: 2; border.color: "#33ffffff"
                                Rectangle {
                                    width: parent.width * 0.45; height: parent.height; radius: 2
                                    gradient: Gradient {
                                        orientation: Gradient.Horizontal
                                        GradientStop { position: 0.0; color: "#2ecc71" }
                                        GradientStop { position: 1.0; color: "#27ae60" }
                                    }
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true; spacing: 10
                        Text { text: "Tiến trình tải:"; color: "white"; font.pixelSize: 11; font.bold: true }
                        Rectangle {
                            Layout.fillWidth: true; height: 14; color: "#222"; radius: 6; border.color: "#44ffffff"
                            Rectangle {
                                width: parent.width * camController.downloadProgress
                                height: parent.height; color: "#3498db"; radius: 6
                                Behavior on width { NumberAnimation { duration: 200 } }
                            }
                        }
                    }

                    ControlBox {
                        title: "Ảnh chụp gần đây"
                        Layout.fillWidth: true; Layout.fillHeight: true
                        Rectangle {
                            anchors.fill: parent; anchors.margins: 5; anchors.topMargin: 22
                            color: "#000"; radius: 2; border.color: "#44ffffff"; clip: true
                            Image {
                                anchors.fill: parent
                                source: camController.lastPhotoPath !== ""
                                        ? camController.lastPhotoPath + "?t=" + Date.now()
                                        : ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true; cache: false; smooth: true; mipmap: true
                            }
                            Text {
                                anchors.centerIn: parent; text: "Chưa có ảnh"
                                color: "#44ffffff"; visible: camController.lastPhotoPath === ""
                            }
                        }
                    }
                }
            }

            // Components
            component SettingCombo : ComboBox {
                id: control
                Layout.fillWidth: true; implicitHeight: 22
                indicator: Canvas {
                    x: control.width - width - 5; y: (control.height - height) / 2
                    width: 8; height: 5
                    onPaint: {
                        var ctx = getContext("2d"); ctx.reset()
                        ctx.moveTo(0, 0); ctx.lineTo(width, 0); ctx.lineTo(width / 2, height)
                        ctx.closePath(); ctx.fillStyle = "#7f8c8d"; ctx.fill()
                    }
                }
                contentItem: Text {
                    text: control.displayText; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter
                    leftPadding: 5; rightPadding: 20; color: "#2c3e50"
                }
                background: Rectangle { color: "white"; radius: 2; border.color: control.activeFocus ? "#3498db" : "#bdc3c7" }
            }

            component ControlBox : Rectangle {
                id: cb
                property string title: ""
                color: "#252525"; border.color: "#44ffffff"; radius: 4
                Text {
                    x: 10; y: 5
                    text: cb.title
                    color: "#3498db"
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            component SettingLabel : Label {
                Layout.preferredWidth: 85
                color: "#ecf0f1"; font.pixelSize: 9; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
            }

            component BlueBtn : Button {
                id: bbtn
                implicitHeight: 22; Layout.fillWidth: true
                background: Rectangle { color: bbtn.pressed ? "#1d6fa5" : "#3498db"; radius: 3 }
                contentItem: Text { text: bbtn.text; color: "white"; font.pixelSize: 9; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }

            component CustomNavButton : Button {
                id: nbtn
                background: Rectangle { color: nbtn.pressed ? "#34495e" : "#2c3e50"; border.color: "#3498db"; radius: 4 }
                contentItem: Text { text: nbtn.text; color: "white"; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
        }
    }
}
