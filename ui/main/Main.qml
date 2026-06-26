import QtQuick
import QtQuick.Controls
import Countdown 1.0
import QtQuick.VirtualKeyboard
import QtMultimedia
import Photobooth
import SubjectFrameInput 1.0
import PhotoSlotModel 1.0
import SystemConst 1.0
import ImageProcessor 1.0
import QtQuick.Layouts

Window {
    id: root
    visible: true
    visibility: {
        showFullScreen()
    }

    minimumHeight: 720
    minimumWidth: 960
    title: qsTr("Photobooth")

    property int imagenumber: 0
    property int framecut
    property int basePrice: 0
    property int quantity: 1
    property int discountValue: 0
    property var sessionPhotos: []

    StackView {
        id: stackscreen
        anchors.fill: parent
        initialItem: waitingUI
    }


    Component {
        id: waitingUI
        Rectangle {
            anchors.fill: parent
            color: "transparent"

            Background {
                bsource: "../../assets/videos/video_normalbackground.mp4"
            }

            Image {
                source: "../../assets/images/image_logo.png"
                width: 540
                height: 150
                anchors {
                    left: parent.left
                    top: parent.top
                    leftMargin: -10
                    topMargin: -20
                }
            }

            Component.onCompleted: {
                camController.startCamera()
            }

            ListModel {
                id: listStatus
                ListElement {title: "Connecting Network"; status: 0}
                ListElement {title: "Connecting Camera SDK"; status: 0}
                ListElement {title: "Connecting API"; status: 0}
                ListElement {title: "Connecting printer"; status: 0}
            }

            WaitingConnect {
                id: waitingconnectlist

                anchors.centerIn: parent
                width: parent.width * 0.6
                height: parent.height * 0.5

                model: listStatus

                Connections {
                    target: waitingconnectlist

                    function onAllConnected() {
                        stackscreen.replace(startUI)
                    }
                }
            }

            Connections {
                target: camController
                function onConnectionStatusChanged() {
                    listStatus.setProperty(1,"status",camController.connectionStatus)
                }
            }


            AppButton {
                id: waitingUI_nextBtn
                textsize: 18
                width: 100
                height: 40
                text: "NEXT"
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                    rightMargin: 20
                    bottomMargin: 20
                }
                onClicked: {
                    stackscreen.replace(startUI)
                }
                z: 1
            }
        }
    }

    Component {
        id: startUI
        Rectangle {
            anchors.fill: parent
            Background {
                bsource: "../../assets/videos/video_startbackground.mp4"
            }

            AppButton {
                id: settingwindowHide
                width: 100
                height: 50
                text: "V1.0"
                basecolor: "transparent"
                basecontains: "transparent"
                bordercolor: "transparent"
                shadow: "transparent"
                textsize: 64
                anchors {
                    right: parent.right
                    top: parent.top
                    topMargin: 20
                    rightMargin: 40
                }

                onClicked: {
                    stackscreen.replace(settingUI)
                }
            }

            z: 0

            AppButton {
                id: startUI_startBtn
                textsize: 86
                width: 380
                height: 140
                text: "START"
                basecolor: "#BFFF7EB3"
                basecontains: "#CCD1EAFF"
                baseborderwidth: 2
                baseradius: height/2
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 220
                onClicked: {
                    stackscreen.replace(layoutUI)
                    Countdown.startcount(systemSettings.selectScreenTimer)
                }
                z: 1
            }
        }
    }

    Component {
        id: settingUI
        Rectangle {
            anchors.fill: parent
            AdminSetting {
                id: adminsettingWindow

                z: 2

                onClicked: {
                    stackscreen.replace(startUI)
                }
            }
        }
    }

    Component {
        id: layoutUI

        Rectangle {
            anchors.fill: parent
            Background {
                bsource: "../../assets/videos/video_normalbackground.mp4"
            }

            Image {
                source: "../../assets/images/image_logo.png"
                width: 540
                height: 150
                anchors {
                    left: parent.left
                    top: parent.top
                    leftMargin: -10
                    topMargin: -20
                }
            }
            z: 0

            AppButton {
                id: layoutUI_previousBtn
                textsize: 18
                width: 100
                height: 40
                text: "BACK"
                anchors {
                    left: parent.left
                    bottom: parent.bottom
                    leftMargin: 20
                    bottomMargin: 20
                }
                onClicked: {
                    stackscreen.replace(startUI)
                }
                z: 1
            }

            Clockcountdown {
                enabled: stackscreen.currentItem === parent
                anchors {
                    right: parent.right
                    top: parent.top
                    rightMargin: 100
                    topMargin: 20
                }
                onFinishcount: {
                    stackscreen.replace(startUI)
                }
                z: 1
            }

            Row {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -90
                z: 2

                AppButton {
                    id: frame8cut
                    width: root.width * 0.2
                    height: root.width * 0.3
                    anchors.centerIn: parent
                    basecolor: "#A6FFFFFF"
                    onClicked: {
                        framecut = 8
                        basePrice = 40000; quantity = 1; discountValue = 0; sessionPhotos = []
                        stackscreen.replace(subjectUI)
                        Countdown.startcount(systemSettings.selectScreenTimer)

                    }
                    textbelow: "8-cut"
                    textbelowsize: 20
                    sourceImage: "../../assets/images/image_6cut.png"
                }

                AppButton {
                    id: frame4cut
                    width: root.width * 0.1
                    height: root.width * 0.3
                    anchors {
                        top: frame8cut.top
                        right: frame8cut.left
                        rightMargin: 120
                    }
                    basecolor: "#A6FFFFFF"
                    onClicked: {
                        Countdown.stopcount()
                        framecut = 4
                        basePrice = 20000; quantity = 1; discountValue = 0; sessionPhotos = []
                        stackscreen.replace(subjectUI)
                        Countdown.startcount(systemSettings.selectScreenTimer)
                    }
                    textbelow: "4-cut"
                    textbelowsize: 20
                    sourceImage: "../../assets/images/image_4cut.png"
                }

                AppButton {
                    id: framemulticut
                    width: root.width * 0.3
                    height: root.width * 0.3
                    anchors {
                        top: frame8cut.top
                        left: frame8cut.right
                        leftMargin: 120
                    }
                    basecolor: "#A6FFFFFF"
                    onClicked: {
                        framecut = 9
                        basePrice = 80000; quantity = 1; discountValue = 0; sessionPhotos = []
                        stackscreen.replace(subjectUI)
                        Countdown.startcount(systemSettings.selectScreenTimer)
                    }
                    textbelow: "Multi-cut"
                    textbelowsize: 20
                    sourceImage: "../../assets/images/image_multicut.png"
                }
            }
        }
    }

    Component {
        id: subjectUI

        Rectangle {
            anchors.fill: parent

            Component.onCompleted: {
                SubjectFrameInput.fetchFrameSubject("http://69fed3f88c70b15fa3cac27c.mockapi.io/subjectframe")
            }

            Background {
                bsource: "../../assets/videos/video_normalbackground.mp4"
            }

            Image {
                source: "../../assets/images/image_logo.png"
                width: 540
                height: 150
                anchors {
                    left: parent.left
                    top: parent.top
                    leftMargin: -10
                    topMargin: -20
                }
            }
            z: 0
            property int framevisible

            AppButton {
                id: subjectUI_previousBtn
                textsize: 18
                width: 100
                height: 40
                text: "BACK"
                anchors {
                    left: parent.left
                    bottom: parent.bottom
                    leftMargin: 20
                    bottomMargin: 20
                }
                onClicked: {

                    stackscreen.replace(layoutUI)
                    Countdown.startcount(systemSettings.selectScreenTimer)
                }
                z: 1
            }

            Clockcountdown {
                enabled: stackscreen.currentItem === parent
                anchors {
                    right: parent.right
                    top: parent.top
                    rightMargin: 100
                    topMargin: 20
                }
                onFinishcount: {
                    stackscreen.replace(startUI)
                }
                z: 1
            }

            SubjectFrame {
                id: subjectContains
                framevisible: framecut
                anchors.fill: parent
                modelnumber: 1
                //modelnumber: (framecut === 4) ? SubjectFrameInput.frame4cut : ((framecut === 8) ? SubjectFrameInput.frame8cut : SubjectFrameInput.framemulticut)

                //Cần phải lấy từ API, hiện tại gán thẳng link chỉ để test
                sourceSubject: ["../../assets/images/Cat_Subject.png"]
                textbelowSubject: [SubjectFrameInput.subjectFrameData.filter(item => Number(item.framecut) === Number(framecut)).map(item => item.image)]
                onClicked: {
                    stackscreen.replace(paymentUI)
                    Countdown.startcount(systemSettings.waitPaymentTimer)
                }
            }
        }
    }

    Component {
        id: paymentUI

        Rectangle {
            anchors.fill: parent
            property var currentVoucherInfo: null

            Background {
                bsource: "../../assets/videos/video_normalbackground.mp4"
            }

            Image {
                source: "../../assets/images/image_logo.png"
                width: 540
                height: 150
                anchors {
                    left: parent.left
                    top: parent.top
                    leftMargin: -10
                    topMargin: -20
                }
            }
            z: 0

            AppButton {
                id: paymentUI_previousBtn
                textsize: 18
                width: 100
                height: 40
                text: "BACK"
                anchors {
                    left: parent.left
                    bottom: parent.bottom
                    leftMargin: 20
                    bottomMargin: 20
                }
                onClicked: {
                    currentVoucherInfo = null
                    stackscreen.replace(subjectUI)
                    Countdown.startcount(systemSettings.selectScreenTimer)
                }
                z: 1
            }

            Clockcountdown {
                enabled: stackscreen.currentItem === parent
                anchors {
                    right: parent.right
                    top: parent.top
                    rightMargin: 100
                    topMargin: 20
                }
                onFinishcount: {
                    stackscreen.replace(startUI)
                }
                z: 1
            }

            Rectangle {
                id: previewscreen
                width: root.width * 0.47
                height: root.height * 0.68
                clip: true
                color: "transparent"
                anchors {
                    verticalCenter: parent.verticalCenter
                    left: parent.left
                    leftMargin: 60
                }
                z: 2

                Image {
                    anchors {
                        centerIn: parent
                    }
                    width: 450
                    height: 600


                    source: "../../assets/images/Cat_Subject.png"
                }
            }

            Text {
                id: previewscreenText
                anchors {
                    bottom: previewscreen.top
                    left: previewscreen.left
                    bottomMargin: 10
                }
                font.family: "Quicksand"
                font.bold: true
                font.pixelSize: root.height * 0.018
                color: "black"
                text: "Preview"
            }

            Rectangle {
                id: inforpayment
                anchors {
                    left: previewscreen.right
                    top: previewscreen.top
                    leftMargin: 40
                }
                width: root.width - 60 - previewscreen.width - 40 - 60
                height: previewscreen.height - 20 - bottomControlRow.height
                border.color: "darkgray"
                border.width: 1
                radius: 10
                z: 2

                Rectangle {
                    id: voucherImport
                    anchors {
                        left: parent.left
                        top: parent.top
                        leftMargin: 20
                        topMargin: 15
                    }
                    width: parent.width - 40
                    height: 84
                    border.color: "darkgray"
                    border.width: 1
                    radius: 10
                    z: 3
                    visible: false

                    TextField {
                        id: voucherdata
                        font {
                            pixelSize: 18
                            family: "Quicksand"
                        }
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                            verticalCenterOffset: 10
                            leftMargin: 20
                        }
                        width: 250
                    }

                    Text {
                        id: voucherImportText
                        anchors {
                            bottom: voucherdata.top
                            left: voucherdata.left
                            bottomMargin: 10
                        }
                        font.family: "Quicksand"
                        font.bold: true
                        font.pixelSize: 14
                        color: "black"
                        text: "Import voucher"
                    }

                    AppButton {
                        id: confirmvoucherButton
                        width: 80
                        height: voucherdata.height
                        text: "CONFIRM"
                        onClicked: {
                            voucherManage.fetchVouchers(voucherdata.text)
                        }
                        anchors {
                            left: voucherdata.right
                            leftMargin: 20
                            top: voucherdata.top
                        }
                    }

                    AppButton {
                        id: cancelButton
                        width: 80
                        height: voucherdata.height
                        text: "CANCEL"
                        onClicked: {
                            voucherImport.visible = false
                        }
                        anchors {
                            left: confirmvoucherButton.right
                            leftMargin: 8
                            top: voucherdata.top
                        }
                    }

                }
                Column {
                    id: invoiceDisplay
                    anchors {
                        top: {
                            if(voucherImport.visible == false) {
                                return inforpayment.top
                            } else if(voucherImport.visible == true) {
                                return voucherImport.bottom
                            }
                        }

                        left: parent.left;
                        right: parent.right;
                        margins: 20;
                        topMargin: 30
                    }
                    spacing: 12

                    Text { text: "Base Price: " + root.basePrice + " VNĐ"; font.family: "Quicksand"; font.bold: true; font.pixelSize: 16; color: "#2C3E50" }
                    Text { text: "Quantity: " + root.quantity; font.family: "Quicksand"; font.bold: true; font.pixelSize: 16; color: "#2C3E50" }
                    Text {
                        text: "Discount: - " + root.discountValue + " VNĐ";
                        font.family: "Quicksand"; font.bold: true; font.pixelSize: 16; color: "#E74C3C"
                        visible: root.discountValue > 0
                    }

                    Rectangle { width: parent.width; height: 1; color: "gray" }

                    Text {
                        text: "Total: " + Math.max(0, (root.basePrice * root.quantity) - root.discountValue) + " VNĐ";
                        font.family: "Quicksand"; font.bold: true; font.pixelSize: 22; color: "#27AE60"
                    }
                }
            }

            RowLayout {
                id: bottomControlRow
                spacing: 15
                anchors {
                    top: inforpayment.bottom
                    topMargin: 20
                    left: inforpayment.left
                    right: inforpayment.right
                }
                height: 50
                z: 2

                Rectangle {
                    Layout.preferredWidth: 150
                    Layout.fillHeight: true
                    color: "white"
                    border.width: 1
                    border.color: "white"
                    radius: 15

                    RowLayout {
                        anchors.fill: parent
                        spacing: 0

                        AppButton {
                            Layout.preferredWidth: 45
                            Layout.fillHeight: true
                            text: "-"
                            shadow: "transparent"
                            textsize: 24
                            onClicked: {
                                if(root.quantity > 1) {
                                    root.quantity--;
                                    root.discountValue = currentVoucherInfo ? (currentVoucherInfo.infor.discountPercent * (basePrice * quantity) / 100) : 0
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: root.quantity
                            font.family: "Quicksand"
                            font.bold: true
                            font.pixelSize: 22
                            color: "black"
                        }

                        AppButton {
                            Layout.preferredWidth: 45
                            Layout.fillHeight: true
                            text: "+"
                            shadow: "transparent"
                            textsize: 24
                            onClicked: {
                                root.quantity++;
                                root.discountValue = currentVoucherInfo ? (currentVoucherInfo.infor.discountPercent * (basePrice * quantity) / 100) : 0
                            }
                        }
                    }
                }

                AppButton {
                    id: voucherBtn
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: "VOUCHER"
                    textsize: 16
                    onClicked: {
                        voucherImport.visible = true
                    }
                }

                AppButton {
                    id: confirmPayment
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: "CONFIRM"
                    textsize: 16
                    onClicked: {
                        stackscreen.replace(captureUI)
                        Countdown.startcount(systemSettings.autoCountdown)
                    }
                }
            }

            Text {
                id: inforpaymentText
                anchors {
                    bottom: inforpayment.top
                    left: inforpayment.left
                    bottomMargin: 10
                }
                font.family: "Quicksand"
                font.bold: true
                font.pixelSize: root.height * 0.018
                color: "black"
                text: "Payment Information"
            }

            Rectangle {
                id: inforpayment_shadow1
                anchors.centerIn: inforpayment
                width: inforpayment.width * 1.001
                height: inforpayment.height * 1.001
                radius: inforpayment.radius
                color: "#33000000"
                z: 1
            }

            Rectangle {
                id: inforpayment_shadow2
                anchors.centerIn: inforpayment
                width: inforpayment.width * 1.002
                height: inforpayment.height * 1.002
                radius: inforpayment.radius
                color: "#1A000000"
                z: 0.5
            }

            Connections {
                target: voucherManage
                function onVouchersChanged() {
                    if (voucherManage.vouchers.length > 0) {
                        var voucherInfo = voucherManage.vouchers[0]
                        if (voucherInfo.beUsed !== undefined && voucherInfo.beUsed > 0) {
                            currentVoucherInfo = voucherInfo
                            root.discountValue = voucherInfo.infor.discountPercent * (root.basePrice * root.quantity) / 100
                        } else {
                            currentVoucherInfo = null; root.discountValue = 0; invalidvoucherAnnounce.visible = true
                        }
                    }
                }
                function onVoucherNotFound() { currentVoucherInfo = null; root.discountValue = 0; invalidvoucherAnnounce.visible = true }
            }

            Rectangle {
                id: invalidvoucherAnnounce
                anchors {
                    centerIn: inforpayment
                }
                width: 320
                height: 210
                border.color: "darkgray"
                border.width: 1
                radius: 10
                z: 4
                visible: false

                Text {
                    id: invalidvoucherText
                    anchors {
                        centerIn: parent
                    }
                    font.family: "Quicksand"
                    font.bold: false
                    font.pixelSize: 14
                    color: "black"
                    text: "Invalid voucher!"
                }

                AppButton {
                    id: confirmAnnounce
                    width: 40
                    height: 24
                    text: "OK"
                    onClicked: {
                        invalidvoucherAnnounce.visible = false
                    }
                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        top: invalidvoucherText.bottom
                        topMargin: 20
                    }
                }
            }
        }
    }

    Component {
        id: captureUI

        Rectangle {
            anchors.fill: parent
            Background {
                bsource: "../../assets/videos/video_normalbackground.mp4"
            }

            ListModel { id: leftPhotosModel }
            ListModel { id: rightPhotosModel }

            Component.onCompleted: {
                leftPhotosModel.clear()
                rightPhotosModel.clear()
            }

            Connections {
                target: camController
                function onLastPhotoPathChanged() {
                    var newPhotoUrl = camController.lastPhotoPath;
                    if (newPhotoUrl !== "") {
                        let temp = root.sessionPhotos.slice()
                        temp.push(newPhotoUrl)
                        root.sessionPhotos = temp

                        let requiredShots = (framecut === 4) ? systemSettings.shots4Cut : ((framecut === 8) ? systemSettings.shots8Cut : 10)

                        if (leftPhotosModel.count < (requiredShots / 2)) {
                            leftPhotosModel.append({ "photoUrl": newPhotoUrl })
                        } else {
                            rightPhotosModel.append({ "photoUrl": newPhotoUrl })
                        }
                    }
                }
            }

            Image {
                width: parent.width * 0.62
                height: width * 354/530
                id: capturePreview
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -20
                source: "image://live/view?" + camController.liveViewImage
                fillMode: Image.PreserveAspectFit
                cache: false
                visible: true
                clip: true

                Rectangle {
                    id: shutterFlash
                    anchors.fill: parent
                    color: "#FFFFFF"
                    opacity: 0.0
                    z: 99


                    Behavior on opacity {
                        NumberAnimation {
                            duration: 250
                            easing.type: Easing.OutCubic
                        }
                    }
                }
                Timer {
                    id: flashTimer
                    interval: 50
                    repeat: false
                    onTriggered: shutterFlash.opacity = 0.0
                }
            }

            Text {
                id: countImage
                anchors {
                    horizontalCenter: capturePreview.horizontalCenter
                    bottom: capturePreview.top
                    bottomMargin: 15
                }
                font {
                    pixelSize: 60
                    family: "Quicksand"
                    bold: true
                }
                text: imagenumber + "/" + ((framecut === 4) ? systemSettings.shots4Cut : ((framecut === 8) ? systemSettings.shots8Cut : 10))
                color: "#FFFFFF"
                style: Text.Outline
                styleColor: "#7E57C2"
            }

            Column {
                id: leftThumbnails
                width: root.width * 0.13
                spacing: 15
                anchors {
                    right: capturePreview.left
                    rightMargin: root.width * 0.02
                    verticalCenter: capturePreview.verticalCenter
                }
                Repeater {
                    model: leftPhotosModel
                    delegate: Item {
                        width: leftThumbnails.width
                        height: width * 354/530

                        Image {
                            id: leftThumbImg
                            anchors.fill: parent
                            source: photoUrl
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            cache: false

                            scale: 0.1
                            opacity: 0.0

                            Component.onCompleted: leftBubbleAnim.start()

                            ParallelAnimation {
                                id: leftBubbleAnim
                                NumberAnimation {
                                    target: leftThumbImg
                                    property: "scale"
                                    from: 0.1; to: 1.0; duration: 500
                                    easing.type: Easing.OutBack
                                    easing.overshoot: 2.0
                                }
                                NumberAnimation {
                                    target: leftThumbImg
                                    property: "opacity"
                                    from: 0.0; to: 1.0; duration: 300
                                }
                            }
                        }
                    }
                }
            }

            Column {
                id: rightThumbnails
                width: root.width * 0.13
                spacing: 15
                anchors {
                    left: capturePreview.right
                    leftMargin: root.width * 0.02
                    verticalCenter: capturePreview.verticalCenter
                }
                Repeater {
                    model: rightPhotosModel
                    delegate: Item {
                        width: rightThumbnails.width
                        height: width * 354/530

                        Image {
                            id: rightThumbImg
                            anchors.fill: parent
                            source: photoUrl
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            cache: false

                            scale: 0.1
                            opacity: 0.0

                            Component.onCompleted: rightBubbleAnim.start()

                            ParallelAnimation {
                                id: rightBubbleAnim
                                NumberAnimation {
                                    target: rightThumbImg
                                    property: "scale"
                                    from: 0.1; to: 1.0; duration: 500
                                    easing.type: Easing.OutBack
                                    easing.overshoot: 2.0
                                }
                                NumberAnimation {
                                    target: rightThumbImg
                                    property: "opacity"
                                    from: 0.0; to: 1.0; duration: 300
                                }
                            }
                        }
                    }
                }
            }

            Clockcountdown {
                enabled: stackscreen.currentItem === parent
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    top: capturePreview.bottom
                    topMargin: 15
                    horizontalCenterOffset: -20
                }
                z: 1
            }

            Connections {
                target: Countdown
                function onCountdown_finished() {
                    shutterFlash.opacity = 1.0
                    flashTimer.start()
                    imagenumber++

                    let requiredShots = (framecut === 4) ? systemSettings.shots4Cut : ((framecut === 8) ? systemSettings.shots8Cut : 10)

                    if(imagenumber <= requiredShots) {
                        camController.takePhoto()
                        if (imagenumber < requiredShots) {
                            Countdown.startcount(systemSettings.autoCountdown)
                        } else {
                            loadingCaptureOverlay.visible = true
                        }
                    }
                }
            }

            Connections {
                target: root
                function onSessionPhotosChanged() {
                    let requiredShots = (framecut === 4) ? systemSettings.shots4Cut : ((framecut === 8) ? systemSettings.shots8Cut : 10)

                    if (loadingCaptureOverlay.visible && root.sessionPhotos.length === requiredShots) {
                        loadingCaptureOverlay.visible = false
                        stackscreen.replace(pickImageUI)
                        Countdown.startcount(systemSettings.selectScreenTimer)
                    }
                }
            }

            Rectangle {
                id: loadingCaptureOverlay
                anchors.fill: parent
                color: "#CC000000"
                visible: false
                z: 999

                property int dotCount: 0
                readonly property var dotAnimationArray: ["", ".", "..", "..."]

                Timer {
                    running: loadingCaptureOverlay.visible
                    repeat: true
                    interval: 400
                    onTriggered: loadingCaptureOverlay.dotCount = (loadingCaptureOverlay.dotCount + 1) % 4
                }

                Text {
                    anchors.centerIn: parent
                    text: "Images Loading" + loadingCaptureOverlay.dotAnimationArray[loadingCaptureOverlay.dotCount]
                    font.family: "Quicksand"
                    font.pixelSize: 42
                    font.bold: true
                    color: "white"
                }
            }
        }
    }

    Component {
        id: pickImageUI

        Rectangle {
            anchors.fill: parent
            Background {
                bsource: "../../assets/videos/video_normalbackground.mp4"
            }

            Component.onCompleted: {
                PhotoSlotModel.setupSlots(framecut)
            }

            ListModel {
                id: selectImageModel

            }

            Clockcountdown {
                enabled: stackscreen.currentItem === parent
                anchors {
                    right: parent.right
                    top: parent.top
                    rightMargin: 100
                    topMargin: 20
                }
                onFinishcount: {
                    stackscreen.replace(startUI)
                }
                z: 1
            }

            //Để tạm để quay về start
            AppButton {
                id: back_pickImage
                textsize: 18
                width: 100
                height: 40
                text: "BACK"
                anchors {
                    left: parent.left
                    bottom: parent.bottom
                    leftMargin: 20
                    bottomMargin: 20
                }
                onClicked: {
                    PhotoSlotModel.clearAll()
                    root.sessionPhotos = []
                    root.imagenumber = 0
                    stackscreen.replace(startUI)
                }
                z: 1
            }

            AppButton {
                id: confirm_pickImage
                textsize: 18
                width: 120
                height: 40
                text: "CONFIRM"
                visible: PhotoSlotModel.isFull // Sẽ tự động ẩn hiện nhờ property Q_PROPERTY
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                    rightMargin: 20
                    bottomMargin: 20
                }
                onClicked: {
                    // Gọi hàm C++ để gen và upload
                    ImageProcessor.generateAndUpload(
                                PhotoSlotModel,
                                framecut,
                                "assets/images/Cat_Background.png",
                                "assets/images/Cat_Item.png"
                                )
                    // Chuyển sang UI cuối cùng
                    stackscreen.replace(finalUI)
                    Countdown.startcount(systemSettings.previewTimer)
                }
                z: 1
            }

            Rectangle {
                id: frameContainer
                width: 400
                height: 600

                color: "transparent"

                anchors {
                    verticalCenter: parent.verticalCenter
                    horizontalCenter: parent.horizontalCenter
                    horizontalCenterOffset: -320
                }

                FrameRenderer {
                    id: frameRenderer
                    anchors.fill: parent
                    slotModel: PhotoSlotModel
                    backgroundSource: "../../assets/images/Cat_Background.png"
                    overlaySource:  "../../assets/images/Cat_Item.png"
                }
            }

            ImageDisplay {
                id: imageSelect
                width: root.width * 0.2
                height: root.height * 0.8
                anchors { verticalCenter: parent.verticalCenter; left: frameContainer.right; leftMargin: 410 }

                photoModel: root.sessionPhotos

                onImageSelect: (url) => {
                                   if(url) { PhotoSlotModel.addPhoto(url) }
                               }
            }
        }
    }

    Component {
        id: finalUI

        Rectangle {
            anchors.fill: parent

            Background {
                bsource: "../../assets/videos/video_normalbackground.mp4"
            }

            Image {
                source: "../../assets/images/image_logo.png"
                width: 540
                height: 150
                anchors {
                    left: parent.left
                    top: parent.top
                    leftMargin: -10
                    topMargin: -20
                }
            }
            z: 0

            Clockcountdown {
                enabled: stackscreen.currentItem === parent
                anchors {
                    right: parent.right
                    top: parent.top
                    rightMargin: 100
                    topMargin: 20
                }
                onFinishcount: {
                    PhotoSlotModel.clearAll()
                    ImageProcessor.resetData()
                    stackscreen.replace(startUI)
                }
                z: 1
            }

            // Phần hiển thị lại ảnh đã ghép
            Rectangle {
                id: finalPreviewContainer
                width: 400
                height: 600
                color: "transparent"
                anchors {
                    verticalCenter: parent.verticalCenter
                    horizontalCenter: parent.horizontalCenter
                    horizontalCenterOffset: -320
                }

                // Hiển thị ảnh thực tế C++ vừa tạo ra
                Image {
                    anchors.fill: parent
                    source: ImageProcessor.finalImagePath
                    fillMode: Image.PreserveAspectFit
                    cache: false
                }
            }

            // Khối thông tin
            Rectangle {
                id: finalInformationBox
                anchors {
                    left: finalPreviewContainer.right
                    top: finalPreviewContainer.top
                    leftMargin: root.width/8
                }
                width: root.width/3
                height: root.height * 0.53
                border.color: "darkgray"
                border.width: 1
                radius: 10
                z: 2
                color: "#CCFFFFFF" // Thêm chút nền mờ cho dễ nhìn

                Text {
                    anchors.centerIn: parent
                    text: "Loading QR..."
                    font.family: "Quicksand"
                    font.pixelSize: 20
                    color: "black"
                    horizontalAlignment: Text.AlignHCenter
                    visible: ImageProcessor.qrImagePath === ""
                }

                Image {
                    id: qrImageDisplay
                    anchors {
                        top: parent.top
                        horizontalCenter: parent.horizontalCenter
                        topMargin: 15
                        leftMargin: 15
                    }

                    width: parent.width * 0.8
                    height: parent.width * 0.8 // Tỷ lệ vuông 1:1 cho QR code
                    fillMode: Image.PreserveAspectFit
                    source: ImageProcessor.qrImagePath !== "" ? ImageProcessor.qrImagePath : ""
                    visible: ImageProcessor.qrImagePath !== ""
                    cache: false
                }

                Text {
                    anchors {
                        top: qrImageDisplay.bottom
                        horizontalCenter: parent.horizontalCenter
                        topMargin: 10
                    }
                    text: "Scanning to download image"
                    font.family: "Quicksand"
                    font.pixelSize: 16
                    color: "#2C3E50"
                    visible: ImageProcessor.qrImagePath !== ""
                }
            }

            Text {
                anchors {
                    bottom: finalInformationBox.top
                    left: finalInformationBox.left
                    bottomMargin: 10
                }
                font.family: "Quicksand"
                font.bold: true
                font.pixelSize: root.height * 0.018
                color: "black"
                text: "Print Options"
            }

            AppButton {
                id: printButton
                width: finalInformationBox.width
                height: 60
                text: "PRINT"
                textsize: 24
                basecolor: "#BFFF7EB3"
                basecontains: "#CCD1EAFF"
                anchors {
                    top: finalInformationBox.bottom
                    topMargin: 20
                    horizontalCenter: finalInformationBox.horizontalCenter
                }
                onClicked: {
                    onClicked: {
                        printOverlayPopup.visible = true
                    }
                    console.log("Đang tiến hành lưu ảnh PNG độ phân giải gốc...")
                    // GỌI HÀM C++ LƯU ẢNH VÀO THƯ MỤC C:/Users/.../Pictures/Shots
                    ImageProcessor.savePrintCopy()
                    printer.colorCorrection = printer.tempColorCorrection
                    printer.autoRotate      = printer.tempAutoRotate
                    printer.borderless      = printer.tempBorderless
                    printer.halfCut         = printer.tempHalfCut
                    printer.testPrint(ImageProcessor.finalImagePath)

                    // ...Xử lý API hay logic máy in cứng của bạn sau này...
                }
            }

            AppButton {
                id: finishBtn
                textsize: 18
                width: 120
                height: 40
                text: "FINISH"
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                    rightMargin: 20
                    bottomMargin: 20
                }
                onClicked: {
                    PhotoSlotModel.clearAll()
                    ImageProcessor.resetData()
                    stackscreen.replace(startUI)
                }
                z: 1
            }

            Rectangle {
                id: printOverlayPopup
                anchors.fill: parent
                color: "#CC000000"
                visible: false
                z: 100

                MouseArea {
                    anchors.fill: parent
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 450
                    height: 380
                    color: "#F8FAFF"
                    radius: 20
                    border.color: "#A29BFE"
                    border.width: 2

                    Column {
                        anchors.centerIn: parent
                        spacing: 20
                        width: parent.width * 0.8

                        Text {
                            text: "Select Print Option"
                            font.family: "Quicksand"
                            font.bold: true
                            font.pixelSize: 24
                            color: "#2C3E50"
                            anchors.horizontalCenter: parent.horizontalCenter
                            bottomPadding: 10
                        }

                        AppButton {
                            width: parent.width
                            height: 55
                            text: "Standard Print"
                            textsize: 18
                            basecolor: "#BFFF7EB3"
                            basecontains: "#CCD1EAFF"
                            onClicked: {
                                printOverlayPopup.visible = false
                                ImageProcessor.savePrintCopy()
                                printerSettings.colorCorrection = PrinterSettings.tempColorCorrection
                                printerSettings.autoRotate      = PrinterSettings.tempAutoRotate
                                printerSettings.borderless      = PrinterSettings.tempBorderless
                                printerSettings.halfCut         = PrinterSettings.tempHalfCut
                                printerSettings.testPrint(ImageProcessor.finalImagePath)
                            }
                        }

                        AppButton {
                            width: parent.width
                            height: 55
                            text: "Print with QR Code"
                            textsize: 18
                            basecolor: "#BFFF7EB3"
                            basecontains: "#CCD1EAFF"
                            onClicked: {
                                printOverlayPopup.visible = false
                                ImageProcessor.savePrintCopy()
                                printerSettings.colorCorrection = PrinterSettings.tempColorCorrection
                                printerSettings.autoRotate      = PrinterSettings.tempAutoRotate
                                printerSettings.borderless      = PrinterSettings.tempBorderless
                                printerSettings.halfCut         = PrinterSettings.tempHalfCut
                                printerSettings.testPrint(ImageProcessor.finalImagePath)
                            }
                        }

                        AppButton {
                            width: parent.width
                            height: 55
                            text: "Print with Date"
                            textsize: 18
                            basecolor: "#BFFF7EB3"
                            basecontains: "#CCD1EAFF"
                            onClicked: {
                                printOverlayPopup.visible = false
                                ImageProcessor.savePrintCopy()
                                printerSettings.colorCorrection = PrinterSettings.tempColorCorrection
                                printerSettings.autoRotate      = PrinterSettings.tempAutoRotate
                                printerSettings.borderless      = PrinterSettings.tempBorderless
                                printerSettings.halfCut         = PrinterSettings.tempHalfCut
                                printerSettings.testPrint(ImageProcessor.finalImagePath)
                            }
                        }

                        AppButton {
                            width: parent.width
                            height: 55
                            text: "CANCEL"
                            textsize: 18
                            basecolor: "#E74C3C"
                            basecontains: "#C0392B"
                            onClicked: {
                                printOverlayPopup.visible = false
                            }
                        }
                    }
                }
            }
        }
    }

    InputPanel {
        id: inputPanel
        z: 99999
        y: active ? parent.height - height : parent.height

        anchors.left: parent.left
        anchors.right: parent.right

        Behavior on y {
            NumberAnimation {
                duration: 250
                easing.type: Easing.InOutQuad
            }
        }
    }
}
