import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    anchors.fill: parent
    color: "#34495E"


    // Header
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 20
        height: 55
        color: "transparent"

        z: 10

        // 1. NÚT BACK (Nằm bên trong Header)
        Button {
            id: backButton
            text: "◀ Back"
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 90
            implicitHeight: 40

            background: Rectangle {
                color: backButton.pressed ? "#1d6fa5" : "#2c3e50"
                radius: 6
                border.color: "#3498db"
                border.width: 1
            }

            contentItem: Text {
                text: backButton.text
                color: "white"
                font.pixelSize: 13
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            onClicked: {
                systemSettings.restoreSavedSettings()

                if (typeof stackView !== "undefined") stackView.pop()
            }
        }

        // TIÊU ĐỀ (Vẫn nằm giữa Header)
        Text {
            text: "Cài đặt hệ thống"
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
        height: 55
        color: "#263238"

        RowLayout {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 8
            Text { text: "ID: PBHGM020100001"; color: "#90A4AE"; font.pixelSize: 10 }
            Item { Layout.fillWidth: true }
            Text { text: "Version: 2.0.3.4"; color: "#90A4AE"; font.pixelSize: 10 }
        }

        Button {
            id: saveButton
            anchors.centerIn: parent
            implicitWidth: 180; implicitHeight: 36
            text: saveButton.saved ? "✓ ĐÃ LƯU" : "LƯU CÀI ĐẶT"
            property bool saved: false

            background: Rectangle {
                color: saveButton.pressed
                       ? "#1a6b2a"
                       : saveButton.saved ? "#1565C0" : "#4caf50"
                radius: 4
            }            contentItem: Text {
                text: parent.text; color: "white"
                font.pixelSize: 13; font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            // KẾT NỐI: Gọi hàm lưu của C++
            onClicked: {
                systemSettings.saveSettings()
                saveButton.saved = true
                savedTimer.restart()
            }
            Timer {
                id: savedTimer
                interval: 2000
                onTriggered: saveButton.saved = false
            }
        }
    }

    // Content area
    Rectangle {
        id: contentArea
        anchors.top: header.bottom
        anchors.topMargin: 12
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: footer.top
        color: "transparent"

        RowLayout {
            id: mainRow
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            // Left column (50%)
            ColumnLayout {
                id: leftCol
                Layout.preferredWidth: contentArea.width * 0.5
                Layout.fillHeight: true
                spacing: 12

                /* Cài đặt mặc định */
                Rectangle {
                    id: defaultSettingBox
                    color: "transparent"
                    radius: 4
                    border.color: "white"
                    border.width: 1
                    Layout.fillWidth: true
                    implicitHeight: 200

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.top
                        width: titleText.width + 10
                        height: titleText.height
                        color: "#34495E"
                        Text { id: titleText; anchors.centerIn: parent; text: "Cài đặt mặc định"; color: "white"; font.bold: true; font.pixelSize: 14 }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        anchors.topMargin: 12
                        spacing: 10

                        RowLayout {
                            spacing: 8; Label { text: "Ngôn ngữ:"; color: "white"; Layout.preferredWidth: 160 }
                            ComboBox {
                                id: cbLang
                                Layout.fillWidth: true

                                model: ["Tiếng Việt", "English"]

                                Component.onCompleted: {
                                    currentIndex = model.indexOf(systemSettings.language)
                                }

                                Connections {
                                    target: systemSettings

                                    function onLanguageChanged() {
                                        cbLang.currentIndex =
                                                cbLang.model.indexOf(systemSettings.language)
                                    }
                                }

                                onActivated: {
                                    systemSettings.language = currentText
                                }
                            }
                        }
                        RowLayout {
                            spacing: 8; Label { text: "Quốc gia:"; color: "white"; Layout.preferredWidth: 160 }
                            ComboBox {
                                id: cbCountry
                                Layout.fillWidth: true

                                model: ["Việt Nam (VNM)", "Korea"]

                                Component.onCompleted: {
                                    currentIndex = model.indexOf(systemSettings.country)
                                }

                                Connections {
                                    target: systemSettings

                                    function onCountryChanged() {
                                        cbCountry.currentIndex =
                                                cbCountry.model.indexOf(systemSettings.country)
                                    }
                                }

                                onActivated: {
                                    systemSettings.country = currentText
                                }
                            }
                        }
                        RowLayout {
                            spacing: 8; Label { text: "Chế độ chạy:"; color: "white"; Layout.preferredWidth: 160 }
                            ComboBox {
                                id: cbMode
                                Layout.fillWidth: true

                                model: ["Chế độ sản xuất", "Thử nghiệm"]

                                Component.onCompleted: {
                                    currentIndex = model.indexOf(systemSettings.runMode)
                                }

                                Connections {
                                    target: systemSettings

                                    function onRunModeChanged() {
                                        cbMode.currentIndex =
                                                cbMode.model.indexOf(systemSettings.runMode)
                                    }
                                }

                                onActivated: {
                                    systemSettings.runMode = currentText
                                }
                            }
                        }
                        RowLayout {
                            spacing: 8; Label { text: "Máy chủ:"; color: "white"; Layout.preferredWidth: 160 }
                            ComboBox {
                                id: cbServer
                                Layout.fillWidth: true

                                model: ["Sản xuất", "Thử nghiệm"]

                                Component.onCompleted: {
                                    currentIndex = model.indexOf(systemSettings.server)
                                }

                                Connections {
                                    target: systemSettings

                                    function onServerChanged() {
                                        cbServer.currentIndex =
                                                cbServer.model.indexOf(systemSettings.server)
                                    }
                                }

                                onActivated: {
                                    systemSettings.server = currentText
                                }
                            }
                        }
                        RowLayout {
                            spacing: 8; Label { text: "Địa chỉ máy chủ:"; color: "white"; Layout.preferredWidth: 160 }
                            TextField {
                                id: tfServerUrl
                                Layout.fillWidth: true

                                Component.onCompleted: {
                                    text = systemSettings.serverUrl
                                }

                                Connections {
                                    target: systemSettings

                                    function onServerUrlChanged() {
                                        if (tfServerUrl.text !== systemSettings.serverUrl)
                                            tfServerUrl.text = systemSettings.serverUrl
                                    }
                                }

                                onEditingFinished: {
                                    systemSettings.serverUrl = text
                                }
                            }
                        }
                    }
                }

                /* Cài đặt bộ hẹn giờ */
                Rectangle {
                    id: timerSettingBox
                    color: "transparent"; radius: 6; border.color: "#FFFFFF"; border.width: 1
                    Layout.fillWidth: true; implicitHeight: 200

                    Rectangle {
                        anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.top
                        width: timerTitleText.width + 10; height: timerTitleText.height; color: "#34495E"
                        Text { id: timerTitleText; anchors.centerIn: parent; text: "Cài đặt bộ hẹn giờ"; color: "white"; font.bold: true; font.pixelSize: 14 }
                    }

                    RowLayout {
                        anchors.fill: parent; anchors.margins: 15; anchors.topMargin: 20; spacing: 40

                        // Cột trái Timer
                        ColumnLayout {
                            Layout.fillWidth: true; Layout.alignment: Qt.AlignTop; spacing: 15
                            GridLayout {
                                columns: 3; columnSpacing: 8; rowSpacing: 8; Layout.fillWidth: true
                                Label { text: "Xem trước:"; color: "white"; Layout.preferredWidth: 120 }
                                TextField {
                                    id: tfPreview

                                    text: systemSettings.previewTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onPreviewTimerChanged() {
                                            if (tfPreview.text !== systemSettings.previewTimer.toString())
                                                tfPreview.text =
                                                        systemSettings.previewTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.previewTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }

                                Label { text: "Màn hình chọn:"; color: "white"; Layout.preferredWidth: 120 }
                                TextField {
                                    id: tfSelectScreen

                                    text: systemSettings.selectScreenTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onSelectScreenTimerChanged() {
                                            if (tfSelectScreen.text !== systemSettings.selectScreenTimer.toString())
                                                tfSelectScreen.text =
                                                        systemSettings.selectScreenTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.selectScreenTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }

                                Label { text: "Ảnh lựa chọn:"; color: "white"; Layout.preferredWidth: 120 }
                                TextField {
                                    id: tfPhotoSelect

                                    text: systemSettings.photoSelectTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onPhotoSelectTimerChanged() {
                                            if (tfPhotoSelect.text !== systemSettings.photoSelectTimer.toString())
                                                tfPhotoSelect.text =
                                                        systemSettings.photoSelectTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.photoSelectTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }

                                Label { text: "Chờ thanh toán:"; color: "white"; Layout.preferredWidth: 120 }
                                TextField {
                                    id: tfWaitPayment

                                    text: systemSettings.waitPaymentTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onWaitPaymentTimerChanged() {
                                            if (tfWaitPayment.text !== systemSettings.waitPaymentTimer.toString())
                                                tfWaitPayment.text =
                                                        systemSettings.waitPaymentTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.waitPaymentTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }

                                Label { text: "Màn hình lỗi:"; color: "white"; Layout.preferredWidth: 120 }
                                TextField {
                                    id: tfErrorScreen

                                    text: systemSettings.errorScreenTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onErrorScreenTimerChanged() {
                                            if (tfErrorScreen.text !== systemSettings.errorScreenTimer.toString())
                                                tfErrorScreen.text =
                                                        systemSettings.errorScreenTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.errorScreenTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }
                            }
                        }

                        // Cột phải Timer
                        ColumnLayout {
                            Layout.fillWidth: true; Layout.alignment: Qt.AlignTop; spacing: 8

                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Label { text: "Chọn bộ lọc:"; color: "white"; Layout.preferredWidth: 140 }
                                Item { width: 16 }
                                TextField {
                                    id: tfFilter

                                    text: systemSettings.filterTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onFilterTimerChanged() {
                                            if (tfFilter.text !== systemSettings.filterTimer.toString())
                                                tfFilter.text =
                                                        systemSettings.filterTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.filterTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }
                            }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Label { text: "Phương thức thanh toán:"; color: "white"; Layout.preferredWidth: 140 }
                                Item { width: 16 }
                                TextField {
                                    id: tfPaymentMethod

                                    text: systemSettings.paymentMethodTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onPaymentMethodTimerChanged() {
                                            if (tfPaymentMethod.text !== systemSettings.paymentMethodTimer.toString())
                                                tfPaymentMethod.text =
                                                        systemSettings.paymentMethodTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.paymentMethodTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }
                            }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Label { text: "Thanh toán đơn giá:"; color: "white"; Layout.preferredWidth: 140 }
                                Item { width: 16 }
                                TextField {
                                    id: tfUnitPayment

                                    text: systemSettings.unitPaymentTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onUnitPaymentTimerChanged() {
                                            if (tfUnitPayment.text !== systemSettings.unitPaymentTimer.toString())
                                                tfUnitPayment.text =
                                                        systemSettings.unitPaymentTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.unitPaymentTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }
                            }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Label { text: "Chọn mã giảm giá:"; color: "white"; Layout.preferredWidth: 140 }
                                Item { width: 16 }
                                TextField {
                                    id: tfDiscount

                                    text: systemSettings.discountTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onDiscountTimerChanged() {
                                            if (tfDiscount.text !== systemSettings.discountTimer.toString())
                                                tfDiscount.text =
                                                        systemSettings.discountTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.discountTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }
                            }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Label { text: "Chờ in:"; color: "white"; Layout.preferredWidth: 140 }
                                Item { width: 16 }
                                TextField {
                                    id: tfPrintWait

                                    text: systemSettings.printWaitTimer.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onPrintWaitTimerChanged() {
                                            if (tfPrintWait.text !== systemSettings.printWaitTimer.toString())
                                                tfPrintWait.text =
                                                        systemSettings.printWaitTimer.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.printWaitTimer = parseInt(text)
                                    }
                                }                                Label { text: "giây"; color: "white" }
                            }
                        }
                    }
                }

                /* Cài đặt máy ảnh */
                Rectangle {
                    id: cameraSettingBox
                    color: "transparent"; radius: 6; border.color: "#FFFFFF"; border.width: 1
                    Layout.fillWidth: true; implicitHeight: 200

                    Rectangle {
                        anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.top
                        width: cameraTitleText.width + 10; height: cameraTitleText.height; color: "#34495E"
                        Text { id: cameraTitleText; anchors.centerIn: parent; text: "Cài đặt máy ảnh"; color: "white"; font.bold: true; font.pixelSize: 14 }
                    }

                    RowLayout {
                        anchors.fill: parent; anchors.margins: 12; anchors.topMargin: 20; spacing: 120
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 10
                            RowLayout {
                                Label { text: "Tổng số lượt chụp:"; color: "white"; Layout.preferredWidth: 180 }
                                TextField {
                                    id: tfTotalShots

                                    text: systemSettings.totalShots.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onTotalShotsChanged() {
                                            if (tfTotalShots.text !== systemSettings.totalShots.toString())
                                                tfTotalShots.text =
                                                        systemSettings.totalShots.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.totalShots = parseInt(text)
                                    }
                                }                                Item { width: 8 }
                            }
                            RowLayout {
                                Label { text: "Đếm ngược chụp tự động:"; color: "white"; Layout.preferredWidth: 180 }
                                TextField {
                                    id: tfAutoCountdown

                                    text: systemSettings.autoCountdown.toString()

                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter

                                    Connections {
                                        target: systemSettings

                                        function onAutoCountdownChanged() {
                                            if (tfAutoCountdown.text !== systemSettings.autoCountdown.toString())
                                                tfAutoCountdown.text =
                                                        systemSettings.autoCountdown.toString()
                                        }
                                    }

                                    onEditingFinished: {
                                        systemSettings.autoCountdown = parseInt(text)
                                    }
                                }                                Item { width: 8 }
                            }
                            RowLayout {
                                Label { text: "Số ảnh chụp đối với 4 cut:"; color: "white"; Layout.preferredWidth: 180 }
                                TextField {
                                    id: tfShots4Cut
                                    text: systemSettings.shots4Cut.toString()
                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter
                                    Connections {
                                        target: systemSettings
                                        function onShots4CutChanged() {
                                            if (tfShots4Cut.text !== systemSettings.shots4Cut.toString())
                                                tfShots4Cut.text = systemSettings.shots4Cut.toString()
                                        }
                                    }
                                    onEditingFinished: { systemSettings.shots4Cut = parseInt(text) }
                                }
                                Item { width: 8 }
                            }

                            RowLayout {
                                Label { text: "Số ảnh chụp đối với 8 cut:"; color: "white"; Layout.preferredWidth: 180 }
                                TextField {
                                    id: tfShots8Cut
                                    text: systemSettings.shots8Cut.toString()
                                    Layout.preferredWidth: 69
                                    horizontalAlignment: Text.AlignHCenter
                                    Connections {
                                        target: systemSettings
                                        function onShots8CutChanged() {
                                            if (tfShots8Cut.text !== systemSettings.shots8Cut.toString())
                                                tfShots8Cut.text = systemSettings.shots8Cut.toString()
                                        }
                                    }
                                    onEditingFinished: { systemSettings.shots8Cut = parseInt(text) }
                                }
                                Item { width: 8 }      // ← thêm cho đồng bộ với các row khác
                            }

                        }
                        ColumnLayout {
                            Layout.preferredWidth: root.width * 0.44
                            spacing: 10

                            RowLayout {
                                Layout.alignment: Qt.AlignLeft
                                Label { text: "Số ảnh thu nhỏ tối đa:"; color: "white"; Layout.preferredWidth: 180 }
                                TextField {
                                    id: tfMaxThumbs
                                    text: systemSettings.maxThumbs.toString()
                                    Layout.preferredWidth: 68
                                    horizontalAlignment: Text.AlignHCenter
                                    Connections {
                                        target: systemSettings
                                        function onMaxThumbsChanged() {
                                            if (tfMaxThumbs.text !== systemSettings.maxThumbs.toString())
                                                tfMaxThumbs.text = systemSettings.maxThumbs.toString()
                                        }
                                    }
                                    onEditingFinished: { systemSettings.maxThumbs = parseInt(text) }
                                }
                                Item { width: 8 }
                            }

                            RowLayout {
                                Layout.alignment: Qt.AlignLeft
                                Label { text: "Khoảng thời gian EVF GC:"; color: "white"; Layout.preferredWidth: 180 }
                                TextField {
                                    id: tfEvfGc
                                    text: systemSettings.evfGcInterval.toString()
                                    Layout.preferredWidth: 68
                                    horizontalAlignment: Text.AlignHCenter
                                    Connections {
                                        target: systemSettings
                                        function onEvfGcIntervalChanged() {
                                            if (tfEvfGc.text !== systemSettings.evfGcInterval.toString())
                                                tfEvfGc.text = systemSettings.evfGcInterval.toString()
                                        }
                                    }
                                    onEditingFinished: { systemSettings.evfGcInterval = parseInt(text) }
                                }
                                Item { width: 8 }
                            }

                            RowLayout {
                                Layout.alignment: Qt.AlignLeft
                                Label { text: "Khoảng tắt EVF (ms):"; color: "white"; Layout.preferredWidth: 180 }
                                TextField {
                                    id: tfEvfOff
                                    Layout.preferredWidth: 68
                                    horizontalAlignment: Text.AlignHCenter
                                    text: systemSettings.evfOffInterval.toString()
                                    Connections {
                                        target: systemSettings
                                        function onEvfOffIntervalChanged() {
                                            if (tfEvfOff.text !== systemSettings.evfOffInterval.toString())
                                                tfEvfOff.text = systemSettings.evfOffInterval.toString()
                                        }
                                    }
                                    onEditingFinished: {
                                        let value = parseInt(text)
                                        if (!isNaN(value))
                                            systemSettings.evfOffInterval = value
                                    }
                                }
                                Item { width: 8 }
                            }
                        }
                    }
                }
            }

            // Right column (50%)
            ColumnLayout {
                id: rightCol
                Layout.preferredWidth: contentArea.width * 0.5; Layout.fillHeight: true; spacing: 12

                RowLayout {
                    Layout.fillWidth: true; spacing: 15

                    /* Cài đặt nâng cao */
                    Rectangle {
                        id: advancedSettingBox
                        color: "transparent"; radius: 4; border.color: "white"; border.width: 1
                        Layout.fillWidth: true; implicitHeight: 200

                        Rectangle {
                            anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.top
                            width: advancedTitleText.width + 10; height: advancedTitleText.height; color: "#34495E"
                            Text { id: advancedTitleText; anchors.centerIn: parent; text: "Cài đặt nâng cao"; color: "white"; font.bold: true; font.pixelSize: 14 }
                        }

                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 15; anchors.topMargin: 15; spacing: 12
                            RowLayout {
                                Label { text: "Máy in thẻ:"; color: "white"; Layout.preferredWidth: 140 } Item { Layout.fillWidth: true }
                                ModernSwitch {
                                    id: swCardPrinter

                                    Component.onCompleted: {
                                        checked =
                                                systemSettings.cardPrinterEnabled
                                    }

                                    Connections {
                                        target: systemSettings

                                        function onCardPrinterEnabledChanged() {
                                            swCardPrinter.checked =
                                                    systemSettings.cardPrinterEnabled
                                        }
                                    }

                                    onCheckedChanged:
                                        systemSettings.cardPrinterEnabled =
                                        checked
                                }                            }
                            RowLayout {
                                Label { text: "Máy in ảnh:"; color: "white"; Layout.preferredWidth: 140 } Item { Layout.fillWidth: true }
                                ModernSwitch {
                                    id: swPhotoPrinter

                                    checked: systemSettings.photoPrinterEnabled

                                    Connections {
                                        target: systemSettings

                                        function onPhotoPrinterEnabledChanged() {
                                            if (swPhotoPrinter.checked !== systemSettings.photoPrinterEnabled)
                                                swPhotoPrinter.checked = systemSettings.photoPrinterEnabled
                                        }
                                    }

                                    onCheckedChanged: {
                                        if (systemSettings.photoPrinterEnabled !== checked)
                                            systemSettings.photoPrinterEnabled = checked
                                    }
                                }                            }
                            RowLayout {
                                Label { text: "Điều khiển nguồn:"; color: "white"; Layout.preferredWidth: 140 } Item { Layout.fillWidth: true }
                                ModernSwitch {
                                    id: swPowerCtrl

                                    checked: systemSettings.powerCtrlEnabled

                                    Connections {
                                        target: systemSettings

                                        function onPowerCtrlEnabledChanged() {
                                            if (swPowerCtrl.checked !== systemSettings.powerCtrlEnabled)
                                                swPowerCtrl.checked = systemSettings.powerCtrlEnabled
                                        }
                                    }

                                    onCheckedChanged: {
                                        if (systemSettings.powerCtrlEnabled !== checked)
                                            systemSettings.powerCtrlEnabled = checked
                                    }
                                }                            }
                            RowLayout {
                                Label { text: "Tạm ngừng vận hành:"; color: "#FF5252"; font.bold: true; Layout.preferredWidth: 140 } Item { Layout.fillWidth: true }
                                ModernSwitch {
                                    id: swPauseOp

                                    checked: systemSettings.pauseOpEnabled

                                    Connections {
                                        target: systemSettings

                                        function onPauseOpEnabledChanged() {
                                            if (swPauseOp.checked !== systemSettings.pauseOpEnabled)
                                                swPauseOp.checked = systemSettings.pauseOpEnabled
                                        }
                                    }

                                    onCheckedChanged: {
                                        if (systemSettings.pauseOpEnabled !== checked)
                                            systemSettings.pauseOpEnabled = checked
                                    }
                                }                            }
                        }
                    }

                    /* Cài đặt âm thanh */
                    Rectangle {
                        id: soundSettingBox
                        color: "transparent"; radius: 6; border.color: "#FFFFFF"; border.width: 1
                        Layout.fillWidth: true; implicitHeight: 200

                        Rectangle {
                            anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.top
                            width: soundTitleText.width + 10; height: soundTitleText.height; color: "#34495E"
                            Text { id: soundTitleText; anchors.centerIn: parent; text: "Cài đặt âm thanh"; color: "white"; font.bold: true; font.pixelSize: 14 }
                        }

                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 12; anchors.topMargin: 15; spacing: 8
                            RowLayout {
                                Label { text: "Hướng dẫn giọng:"; color: "white"; Layout.preferredWidth: 140 } Item { Layout.fillWidth: true }
                                ModernSwitch {
                                    id: swVoiceGuide

                                    checked: systemSettings.voiceGuideEnabled

                                    Connections {
                                        target: systemSettings

                                        function onVoiceGuideEnabledChanged() {
                                            if (swVoiceGuide.checked !== systemSettings.voiceGuideEnabled)
                                                swVoiceGuide.checked = systemSettings.voiceGuideEnabled
                                        }
                                    }

                                    onCheckedChanged: {
                                        if (systemSettings.voiceGuideEnabled !== checked)
                                            systemSettings.voiceGuideEnabled = checked
                                    }
                                }                            }
                            RowLayout {
                                Label { text: "Nhạc nền:"; color: "white"; Layout.preferredWidth: 140 } Item { Layout.fillWidth: true }
                                ModernSwitch {
                                    id: swBgmOn

                                    checked: systemSettings.bgmEnabled

                                    Connections {
                                        target: systemSettings

                                        function onBgmEnabledChanged() {
                                            if (swBgmOn.checked !== systemSettings.bgmEnabled)
                                                swBgmOn.checked = systemSettings.bgmEnabled
                                        }
                                    }

                                    onCheckedChanged: {
                                        if (systemSettings.bgmEnabled !== checked)
                                            systemSettings.bgmEnabled = checked
                                    }
                                }                            }
                            RowLayout {
                                Label { text: "Âm lượng:"; color: "white"; Layout.preferredWidth: 140 }
                                Slider {
                                    id: sVolume

                                    from: 0
                                    to: 1

                                    Layout.fillWidth: true

                                    value: systemSettings.volume

                                    Connections {
                                        target: systemSettings

                                        function onVolumeChanged() {
                                            if (sVolume.value !== systemSettings.volume)
                                                sVolume.value = systemSettings.volume
                                        }
                                    }

                                    onMoved: {
                                        if (systemSettings.volume !== value)
                                            systemSettings.volume = value
                                    }

                                    background: Rectangle {
                                        x: sVolume.leftPadding
                                        y: sVolume.topPadding + sVolume.availableHeight / 2 - height / 2

                                        implicitWidth: 200
                                        implicitHeight: 4

                                        width: sVolume.availableWidth
                                        height: implicitHeight

                                        radius: 2
                                        color: "#BDC3C7"

                                        Rectangle {
                                            width: sVolume.visualPosition * parent.width
                                            height: parent.height
                                            color: "#4CD964"
                                            radius: 2
                                        }
                                    }
                                }
                            }
                            RowLayout {
                                Label { text: "Nhạc nền in:"; color: "white"; Layout.preferredWidth: 140 } Item { Layout.fillWidth: true }
                                ModernSwitch {
                                    id: swPrintBgmOn

                                    checked: systemSettings.printBgmEnabled

                                    Connections {
                                        target: systemSettings

                                        function onPrintBgmEnabledChanged() {
                                            if (swPrintBgmOn.checked !== systemSettings.printBgmEnabled)
                                                swPrintBgmOn.checked = systemSettings.printBgmEnabled
                                        }
                                    }

                                    onCheckedChanged: {
                                        if (systemSettings.printBgmEnabled !== checked)
                                            systemSettings.printBgmEnabled = checked
                                    }
                                }                            }
                        }
                    }
                }

                // Component Switch dùng chung
                component ModernSwitch : Switch {
                    id: control
                    indicator: Rectangle {
                        implicitWidth: 44; implicitHeight: 24; x: control.leftPadding; y: parent.height / 2 - height / 2; radius: 12
                        color: control.checked ? "#4CD964" : "#BDC3C7"
                        Rectangle {
                            x: control.checked ? parent.width - width - 2 : 2; y: 2; width: 20; height: 20; radius: 10; color: "white"
                            Behavior on x { NumberAnimation { duration: 200 } }
                        }
                    }
                }

                // Bottom row: Auto shutdown + Maintenance
                RowLayout {
                    Layout.fillWidth: true; spacing: 12
                    Rectangle {
                        color: "white"; radius: 6; border.color: "#B0BEC5"; border.width: 1
                        Layout.fillWidth: true; implicitHeight: 140
                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 12; spacing: 8
                            Text { text: "Cài đặt tự động đóng"; color: "#37474F"; font.bold: true; font.pixelSize: 14 }
                            Text { text: "Đặt thời gian tự động tắt cho từng ngày trong tuần."; color: "#37474F"; wrapMode: Text.WordWrap }
                            Button {
                                text: "Cài đặt"; Layout.fillWidth: true
                                background: Rectangle { color: "#4CAF50"; radius: 4 }
                                contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter }
                            }
                        }
                    }

                    Rectangle {
                        color: "white"; radius: 6; border.color: "#B0BEC5"; border.width: 1
                        Layout.fillWidth: true; implicitHeight: 140
                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 12; spacing: 8
                            Text { text: "Bảo trì hệ thống"; color: "#37474F"; font.bold: true; font.pixelSize: 14 }
                            RowLayout {
                                spacing: 8
                                Label { text: "API Queue:"; color: "#37474F" }
                                Label { text: "대기: 0 / 완료: 0 / 실패: 0"; color: "#2E7D32"; font.bold: true }
                            }
                            Button {
                                text: "Xóa hàng chờ"; Layout.fillWidth: true
                                background: Rectangle { color: "#E53935"; radius: 4 }
                                contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter }
                                // KẾT NỐI: Gọi hàm xóa queue
                                onClicked: systemSettings.clearQueue()
                            }
                        }
                    }
                }
            }
        }
    }
}
