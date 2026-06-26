#include "CameraControl.h"
#include <QDebug>
#include <QStandardPaths>
#include <QDir>
#include <QTimer>
#include <QDateTime>
#include <QThread>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QCoreApplication>
#include <QElapsedTimer>


// --- Helper Mapping ---
uint32_t mapIsoValue(QString val) {
    if (val == "100") return 0x48;
    if (val == "200") return 0x50;
    if (val == "400") return 0x58;
    if (val == "800") return 0x60;
    if (val == "1600") return 0x68;
    if (val == "3200") return 0x70;
    if (val == "6400") return 0x78;
    return 0x00;
}

uint32_t mapTvValue(QString val) {
    if (val == "125")  return 0x53;
    if (val == "160")  return 0x55;
    if (val == "200")  return 0x57;
    if (val == "250")  return 0x5B;
    return 0x53;
}

uint32_t mapAvValue(QString val) {
    if (val == "4.0") return 0x28;
    if (val == "5.6") return 0x30;
    if (val == "8.0") return 0x38;
    if (val == "11")  return 0x40;
    return 0x30;
}

uint32_t mapAeMode(QString val) {
    if (val == "M") return kEdsAEMode_Manual;
    if (val == "P") return kEdsAEMode_Program;
    if (val == "Av") return kEdsAEMode_Av;
    if (val == "Tv") return kEdsAEMode_Tv;
    return kEdsAEMode_Program;
}

uint32_t mapDriveMode(QString val) {
    if (val == "Continuous") return 1;
    return 0;
}

uint32_t mapQuality(QString val) {
    if (val == "RAW") return EdsImageQuality_LR;
    if (val == "RAW+L") return EdsImageQuality_LRLJF;
    return EdsImageQuality_LJF;
}

uint32_t mapPictureStyle(QString val) {
    if (val == "Portrait") return kEdsPictureStyle_Portrait;
    return kEdsPictureStyle_Standard;
}
bool CameraControl::setProperty(EdsPropertyID propID, EdsUInt32 value)
{
    if (!m_camera)
    {
        qDebug() << ">>> [SET PROPERTY] Camera null";
        return false;
    }

    EdsError err = EdsSetPropertyData(
        m_camera,
        propID,
        0,
        sizeof(value),
        &value
        );

    if (err != EDS_ERR_OK)
    {
        qDebug() << ">>> [SET PROPERTY] Failed:"
                 << propID
                 << "Err =" << err;

        return false;
    }

    qDebug() << ">>> [SET PROPERTY] OK:"
             << propID
             << "=" << value;

    return true;
}

template<typename T>
void CameraControl::updateSetting(
    QString &member,
    const T &value,
    void (CameraControl::*signal)())
{
    QString newValue = QString::fromUtf8(QVariant(value).toString().toUtf8());

    if (member != newValue)
    {
        member = newValue;
        emit (this->*signal)();
    }
}

// --- Implementation ---

CameraControl::CameraControl(QObject *parent) : QObject(parent) {
    m_liveSettings.aeMode = "P";
    m_liveSettings.tv = "125";
    m_liveSettings.av = "4.0";
    m_liveSettings.iso = "Auto";
    m_liveSettings.exposure = "0";
    m_liveSettings.wb = "Auto";
    m_liveSettings.metering = "Evaluative";
    m_liveSettings.quality = "LJF";
    m_liveSettings.flash = "0xFFFFFFFF";
    m_liveSettings.afMode = "1-point AF";
    m_liveSettings.pictureStyle = "Standard";

    m_savedSettings = m_liveSettings;
    m_timer = new QTimer(this);
    connect(m_timer, &QTimer::timeout, this, &CameraControl::updateLiveView);
    // Khởi tạo SDK một lần duy nhất
    if (EdsInitializeSDK() != EDS_ERR_OK) {
        qDebug() << ">>> [ERROR] Failed to initialize EDSDK";
    } else {
        qDebug() << ">>> [INFO] EDSDK initialized";
        loadSettings();
    }
}

EdsError EDSCALLBACK CameraControl::handleObjectEvent(EdsObjectEvent event, EdsBaseRef object, EdsVoid* context) {
    auto controller = reinterpret_cast<CameraControl*>(context);
    qDebug() << ">>> [EVENT] Object Event received:" << event;
    if (event == 516 || event == 520) {  // DirItemCreated (516) hoặc DirItemRequestTransfer (520)
        qDebug() << ">>> [EVENT] New image detected! Downloading...";
        if (object) {
            EdsRetain(object);
            EdsDirectoryItemRef item = static_cast<EdsDirectoryItemRef>(object);
            QMetaObject::invokeMethod(controller, [controller, item]() {
                controller->downloadImage(item);
                EdsRelease(item);
            }, Qt::QueuedConnection);
        }
    }
    return EDS_ERR_OK;
}

EdsError EDSCALLBACK CameraControl::handleProgressEvent(EdsUInt32 inPercent, EdsVoid* inContext, EdsBool* outCancel) {
    auto controller = reinterpret_cast<CameraControl*>(inContext);
    QMetaObject::invokeMethod(controller, [controller, inPercent]() {
        qreal progress = (qreal)inPercent / 100.0;
        controller->m_downloadProgress = progress;
        emit controller->downloadProgressChanged();
        qDebug() << ">>> [PROGRESS]" << inPercent << "%";
    }, Qt::QueuedConnection);
    return EDS_ERR_OK;
}
EdsError EDSCALLBACK CameraControl::handleStateEvent(EdsStateEvent event,EdsUInt32 parameter,EdsVoid* context) {
    Q_UNUSED(parameter);

    auto controller = reinterpret_cast<CameraControl*>(context);

    qDebug() << ">>> [STATE EVENT]" << event;

    switch (event) {

    case kEdsStateEvent_Shutdown:
        qDebug() << ">>> [STATE] Camera disconnected!";

        controller->m_status = 3;
        emit controller->connectionStatusChanged();

        break;

    case kEdsStateEvent_WillSoonShutDown:
        qDebug() << ">>> [STATE] Camera will shutdown soon";

        if (controller->m_camera) {
            EdsSendCommand(
                controller->m_camera,
                kEdsCameraCommand_ExtendShutDownTimer,
                0
                );
        }

        break;

    default:
        break;
    }

    return EDS_ERR_OK;
}

void CameraControl::startCamera() {
    qDebug() << ">>> [START] startCamera() called. Current status:" << m_status;

    if (m_camera && m_status == 1)
    {
        qDebug() << ">>> [START] Camera already connected";
        return;
    }
    if (m_status == 0) {
        qDebug() << ">>> [START] Connection already in progress. Skipping.";
        return;
    }

    m_status = 0;
    emit connectionStatusChanged();

    QTimer::singleShot(1000, this, [this]() {

        EdsCameraListRef list = nullptr;

        if (EdsGetCameraList(&list) != EDS_ERR_OK) {
            qDebug() << ">>> [ERROR] EdsGetCameraList failed!";
            m_status = 2;
            emit connectionStatusChanged();
            return;
        }

        EdsUInt32 count = 0;
        EdsGetChildCount(list, &count);

        qDebug() << ">>> [START] Found" << count << "camera(s)";

        if (count == 0) {
            qDebug() << ">>> [ERROR] No camera found!";
            m_status = 2;
            emit connectionStatusChanged();

            if (list)
                EdsRelease(list);

            return;
        }

        EdsError err = EdsGetChildAtIndex(list, 0, &m_camera);

        if (err != EDS_ERR_OK || !m_camera) {
            qDebug() << ">>> [ERROR] Cannot get camera reference!";
            m_status = 2;
            emit connectionStatusChanged();

            if (list)
                EdsRelease(list);

            return;
        }

        qDebug() << ">>> [START] Opening session...";

        err = EdsOpenSession(m_camera);

        if (err != EDS_ERR_OK) {
            qDebug() << ">>> [ERROR] EdsOpenSession failed:" << err;

            m_status = 2;
            emit connectionStatusChanged();

            if (list)
                EdsRelease(list);

            return;
        }

        qDebug() << ">>> [START] Session opened OK";

        // =========================
        // Đăng ký Camera State Event
        // =========================
        err = EdsSetCameraStateEventHandler(
            m_camera,
            kEdsStateEvent_All,
            CameraControl::handleStateEvent,
            this
            );

        qDebug() << ">>> [START] SetCameraStateEventHandler:"
                 << (err == EDS_ERR_OK ? "OK" : "FAIL");

        // =========================
        // Cấu hình lưu ảnh
        // =========================
        EdsUInt32 saveTo = kEdsSaveTo_Host;

        EdsSetPropertyData(
            m_camera,
            kEdsPropID_SaveTo,
            0,
            sizeof(saveTo),
            &saveTo
            );

        EdsCapacity capacity = {0x7FFFFFFF, 0x1000, 1};
        EdsSetCapacity(m_camera, capacity);

        // =========================
        // Đăng ký Object Event
        // =========================
        err = EdsSetObjectEventHandler(
            m_camera,
            kEdsObjectEvent_All,
            CameraControl::handleObjectEvent,
            this
            );

        qDebug() << ">>> [START] SetObjectEventHandler:"
                 << (err == EDS_ERR_OK ? "OK" : "FAIL");

        // =========================
        // Bật Live View
        // =========================
        EdsUInt32 device = kEdsEvfOutputDevice_PC;

        err = EdsSetPropertyData(
            m_camera,
            kEdsPropID_Evf_OutputDevice,
            0,
            sizeof(device),
            &device
            );

        qDebug() << ">>> [START] Enable LiveView:"
                 << (err == EDS_ERR_OK ? "OK" : "FAIL");

        m_status = 1;
        m_isReconnecting = false;

        m_timer->start(66);

        readCameraSettings();
        QTimer::singleShot(1500, this, [this]() {

            applySavedSettingsToCamera();

            readCameraSettings();
        });
        qDebug() << ">>> [START] Camera ready! Status = 1";

        if (list)
            EdsRelease(list);

        emit connectionStatusChanged();
    });
}

void CameraControl::readCameraSettings()
{
    if (!m_camera)
        return;

    qDebug() << ">>> [SETTINGS] Reading camera settings...";

    CameraSettings tempSettings;

    // =====================================================
    // AE MODE
    // =====================================================

    EdsUInt32 aeMode = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_AEMode,
            0,
            sizeof(aeMode),
            &aeMode) == EDS_ERR_OK)
    {
        if (aeMode == kEdsAEMode_Manual)
            tempSettings.aeMode = "M";

        else if (aeMode == kEdsAEMode_Program)
            tempSettings.aeMode = "P";

        else if (aeMode == kEdsAEMode_Av)
            tempSettings.aeMode = "Av";

        else if (aeMode == kEdsAEMode_Tv)
            tempSettings.aeMode = "Tv";

        else
            tempSettings.aeMode = "P";
    }

    // =====================================================
    // TV
    // =====================================================

    EdsUInt32 tv = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_Tv,
            0,
            sizeof(tv),
            &tv) == EDS_ERR_OK)
    {
        if (tv == 0x53)
            tempSettings.tv = "125";

        else if (tv == 0x55)
            tempSettings.tv = "160";

        else if (tv == 0x57)
            tempSettings.tv = "200";

        else if (tv == 0x5B)
            tempSettings.tv = "250";

        else
            tempSettings.tv = "125";
    }

    // =====================================================
    // AV
    // =====================================================

    EdsUInt32 av = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_Av,
            0,
            sizeof(av),
            &av) == EDS_ERR_OK)
    {
        if (av == 0x28)
            tempSettings.av = "4.0";

        else if (av == 0x30)
            tempSettings.av = "5.6";

        else if (av == 0x38)
            tempSettings.av = "8.0";

        else if (av == 0x40)
            tempSettings.av = "11";

        else
            tempSettings.av = "4.0";
    }

    // =====================================================
    // ISO
    // =====================================================

    EdsUInt32 iso = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_ISOSpeed,
            0,
            sizeof(iso),
            &iso) == EDS_ERR_OK)
    {
        if (iso == 0x00)
            tempSettings.iso = "Auto";

        else if (iso == 0x48)
            tempSettings.iso = "100";

        else if (iso == 0x50)
            tempSettings.iso = "200";

        else if (iso == 0x58)
            tempSettings.iso = "400";

        else if (iso == 0x60)
            tempSettings.iso = "800";

        else if (iso == 0x68)
            tempSettings.iso = "1600";

        else if (iso == 0x70)
            tempSettings.iso = "3200";

        else if (iso == 0x78)
            tempSettings.iso = "6400";

        else
            tempSettings.iso = "Auto";
    }

    // =====================================================
    // EXPOSURE
    // =====================================================

    EdsUInt32 exposure = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_ExposureCompensation,
            0,
            sizeof(exposure),
            &exposure) == EDS_ERR_OK)
    {
        if (exposure == 0x10)
            tempSettings.exposure = "-2";

        else if (exposure == 0x13)
            tempSettings.exposure = "-1";

        else if (exposure == 0x18)
            tempSettings.exposure = "0";

        else if (exposure == 0x1D)
            tempSettings.exposure = "+1";

        else if (exposure == 0x20)
            tempSettings.exposure = "+2";

        else
            tempSettings.exposure = "0";
    }

    // =====================================================
    // WHITE BALANCE
    // =====================================================

    EdsUInt32 wb = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_WhiteBalance,
            0,
            sizeof(wb),
            &wb) == EDS_ERR_OK)
    {
        if (wb == kEdsWhiteBalance_Auto)
            tempSettings.wb = "Auto";

        else if (wb == kEdsWhiteBalance_Daylight)
            tempSettings.wb = "Daylight";

        else if (wb == kEdsWhiteBalance_Cloudy)
            tempSettings.wb = "Cloudy";

        else
            tempSettings.wb = "Auto";
    }

    // =====================================================
    // METERING
    // =====================================================

    EdsUInt32 metering = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_MeteringMode,
            0,
            sizeof(metering),
            &metering) == EDS_ERR_OK)
    {
        tempSettings.metering =
            (metering == 1)
                ? "Spot"
                : "Evaluative";
    }

    // =====================================================
    // QUALITY
    // =====================================================

    EdsUInt32 quality = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_ImageQuality,
            0,
            sizeof(quality),
            &quality) == EDS_ERR_OK)
    {
        if (quality == EdsImageQuality_LR)
            tempSettings.quality = "RAW";

        else if (quality == EdsImageQuality_LRLJF)
            tempSettings.quality = "RAW+L";

        else
            tempSettings.quality = "LJF";
    }

    // =====================================================
    // FLASH
    // =====================================================

    EdsUInt32 flash = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_FlashOn,
            0,
            sizeof(flash),
            &flash) == EDS_ERR_OK)
    {
        if (flash == 0)
            tempSettings.flash = "OFF";

        else if (flash == 1)
            tempSettings.flash = "ON";

        else if (flash == 2)
            tempSettings.flash = "AUTO";

        else
            tempSettings.flash = "0xFFFFFFFF";
    }

    // =====================================================
    // AF MODE
    // =====================================================

    EdsUInt32 afMode = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_Evf_AFMode,
            0,
            sizeof(afMode),
            &afMode) == EDS_ERR_OK)
    {
        if (afMode == Evf_AFMode_LiveCatchAF)
            tempSettings.afMode = "Tracking";

        else
            tempSettings.afMode = "1-point AF";
    }

    // =====================================================
    // PICTURE STYLE
    // =====================================================

    EdsUInt32 picStyle = 0;

    if (EdsGetPropertyData(
            m_camera,
            kEdsPropID_PictureStyle,
            0,
            sizeof(picStyle),
            &picStyle) == EDS_ERR_OK)
    {
        if (picStyle == kEdsPictureStyle_Portrait)
            tempSettings.pictureStyle = "Portrait";

        else
            tempSettings.pictureStyle = "Standard";
    }

    // =====================================================
    // UPDATE LIVE SETTINGS
    // =====================================================

    m_liveSettings = tempSettings;

    // =====================================================
    // UPDATE UI
    // =====================================================

    updateSetting(
        m_currentAeMode,
        tempSettings.aeMode,
        &CameraControl::currentAeModeChanged
        );

    updateSetting(
        m_currentTv,
        tempSettings.tv,
        &CameraControl::currentTvChanged
        );

    updateSetting(
        m_currentAv,
        tempSettings.av,
        &CameraControl::currentAvChanged
        );

    updateSetting(
        m_currentIso,
        tempSettings.iso,
        &CameraControl::currentIsoChanged
        );

    updateSetting(
        m_currentExposure,
        tempSettings.exposure,
        &CameraControl::currentExposureChanged
        );

    updateSetting(
        m_currentWB,
        tempSettings.wb,
        &CameraControl::currentWBChanged
        );

    updateSetting(
        m_currentMetering,
        tempSettings.metering,
        &CameraControl::currentMeteringChanged
        );

    updateSetting(
        m_currentQuality,
        tempSettings.quality,
        &CameraControl::currentQualityChanged
        );

    updateSetting(
        m_currentFlash,
        tempSettings.flash,
        &CameraControl::currentFlashChanged
        );

    updateSetting(
        m_currentAFMode,
        tempSettings.afMode,
        &CameraControl::currentAFModeChanged
        );

    updateSetting(
        m_currentPictureStyle,
        tempSettings.pictureStyle,
        &CameraControl::currentPictureStyleChanged
        );

    qDebug() << ">>> [SETTINGS] Camera settings read completed";
}

void CameraControl::setSetting(const QString &settingName, const QString &value)
{
    qDebug() << ">>> [SETTING] Called with:" << settingName << "=" << value;


    if (settingName == "AE") {
        m_liveSettings.aeMode = value;
        updateSetting(m_currentAeMode, value, &CameraControl::currentAeModeChanged);

    } else if (settingName == "ISO") {
        m_liveSettings.iso = value;
        updateSetting(m_currentIso, value, &CameraControl::currentIsoChanged);

    } else if (settingName == "Tv") {
        m_liveSettings.tv = value;
        updateSetting(m_currentTv, value, &CameraControl::currentTvChanged);

    } else if (settingName == "Av") {
        m_liveSettings.av = value;
        updateSetting(m_currentAv, value, &CameraControl::currentAvChanged);

    } else if (settingName == "Exposure") {
        m_liveSettings.exposure = value;
        updateSetting(m_currentExposure, value, &CameraControl::currentExposureChanged);

    } else if (settingName == "WB") {
        m_liveSettings.wb = value;
        updateSetting(m_currentWB, value, &CameraControl::currentWBChanged);

    } else if (settingName == "Metering") {
        m_liveSettings.metering = value;
        updateSetting(m_currentMetering, value, &CameraControl::currentMeteringChanged);

    } else if (settingName == "Quality") {
        m_liveSettings.quality = value;
        updateSetting(m_currentQuality, value, &CameraControl::currentQualityChanged);

    } else if (settingName == "Flash") {
        m_liveSettings.flash = value;
        updateSetting(m_currentFlash, value, &CameraControl::currentFlashChanged);

    } else if (settingName == "AFMode") {
        m_liveSettings.afMode = value;
        updateSetting(m_currentAFMode, value, &CameraControl::currentAFModeChanged);

    } else if (settingName == "PictureStyle") {
        m_liveSettings.pictureStyle = value;
        updateSetting(m_currentPictureStyle, value, &CameraControl::currentPictureStyleChanged);
    }
    // Update local settings + apply xuống camera ngay
    qDebug() << ">>> [SETTING] Updated local setting only";

    // =========================================
    // SET CAMERA PROPERTY
    // =========================================
    if (settingName == "ISO") {

        if (setProperty(
                kEdsPropID_ISOSpeed,
                mapIsoValue(value)
                ))
        {
            updateSetting(
                m_currentIso,
                value,
                &CameraControl::currentIsoChanged
                );
        }

    } else if (settingName == "Tv") {

        setProperty(
            kEdsPropID_Tv,
            mapTvValue(value)
            );

    } else if (settingName == "Av") {

        setProperty(
            kEdsPropID_Av,
            mapAvValue(value)
            );

    } else if (settingName == "Exposure") {

        QMap<QString,EdsUInt32> map = {
            {"-2",0x10},
            {"-1",0x13},
            {"0",0x18},
            {"+1",0x1D},
            {"+2",0x20}
        };

        setProperty(
            kEdsPropID_ExposureCompensation,
            map.value(value, 0x18)
            );

    } else if (settingName == "WB") {

        QMap<QString,EdsUInt32> map = {
            {"Auto",kEdsWhiteBalance_Auto},
            {"Daylight",kEdsWhiteBalance_Daylight},
            {"Cloudy",kEdsWhiteBalance_Cloudy}
        };

        setProperty(
            kEdsPropID_WhiteBalance,
            map.value(value, kEdsWhiteBalance_Auto)
            );

    } else if (settingName == "Metering") {

        QMap<QString,EdsUInt32> map = {
            {"Evaluative",3},
            {"Spot",1}
        };

        setProperty(
            kEdsPropID_MeteringMode,
            map.value(value, 3)
            );

    } else if (settingName == "Flash") {

        QMap<QString,EdsUInt32> map = {
            {"OFF",0},
            {"ON",1},
            {"AUTO",2},
            {"0xFFFFFFFF",0xFFFFFFFF}
        };

        setProperty(
            kEdsPropID_FlashOn,
            map.value(value, 0xFFFFFFFF)
            );

    } else if (settingName == "AFMode") {

        QMap<QString,EdsUInt32> map = {
            {"1-point AF", Evf_AFMode_LiveSingleExpandCross},
            {"Tracking", Evf_AFMode_LiveCatchAF}
        };

        setProperty(
            kEdsPropID_Evf_AFMode,
            map.value(value, Evf_AFMode_LiveSingleExpandCross)
            );

    } else if (settingName == "Zoom") {

        setProperty(
            kEdsPropID_Evf_Zoom,
            value.toUInt()
            );

    } else if (settingName == "MicSensitivity") {

        qDebug() << "Mic sensitivity:" << value;

    } else if (settingName == "Action") {

        if (value == "DoWB") {

            EdsSendCommand(
                m_camera,
                kEdsCameraCommand_DoClickWBEvf,
                0
                );

            qDebug() << ">>> [ACTION] DoWB executed";

        } else if (value == "CheckStatus") {

            qDebug() << "CheckStatus: battery/card OK";

        } else if (value == "ToggleAFGrid") {

            qDebug() << "ToggleAFGrid not supported";

        } else if (value == "SaveMicConfig") {

            qDebug() << "SaveMicConfig not implemented";
        }

    } else if (settingName == "AE") {

        setProperty(
            kEdsPropID_AEMode,
            mapAeMode(value)
            );

    } else if (settingName == "DriveMode") {

        setProperty(
            kEdsPropID_DriveMode,
            mapDriveMode(value)
            );

    } else if (settingName == "Quality") {

        setProperty(
            kEdsPropID_ImageQuality,
            mapQuality(value)
            );

    } else if (settingName == "PictureStyle") {

        setProperty(
            kEdsPropID_PictureStyle,
            mapPictureStyle(value)
            );

    } else {

        qDebug() << "setSetting not handled:"
                 << settingName
                 << value;
    }
}
void CameraControl::moveFocus(const QString &direction) {
    if (!m_camera) return;
    static EdsPoint currentPoint = {400, 300};
    const int step = 50;
    if (direction == "Up")      currentPoint.y = qMax(0, currentPoint.y - step);
    else if (direction == "Down")  currentPoint.y = qMin(800, currentPoint.y + step);
    else if (direction == "Left")  currentPoint.x = qMax(0, currentPoint.x - step);
    else if (direction == "Right") currentPoint.x = qMin(800, currentPoint.x + step);
    else if (direction == "Center") { currentPoint.x = 400; currentPoint.y = 300; }
    EdsSetFramePoint(m_camera, currentPoint, true);
    qDebug() << "MoveFocus to" << currentPoint.x << currentPoint.y;
}

void CameraControl::downloadImage(EdsDirectoryItemRef item) {
    qDebug() << ">>> [DOWNLOAD] Start download";
    if (!item) {
        qDebug() << ">>> [DOWNLOAD] Item is null";
        return;
    }

    EdsDirectoryItemInfo info;
    if (EdsGetDirectoryItemInfo(item, &info) != EDS_ERR_OK) {
        qDebug() << ">>> [DOWNLOAD] Cannot get item info";
        return;
    }
    qDebug() << ">>> [DOWNLOAD] Original file name:" << info.szFileName << ", size:" << info.size;

    QString path = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation) + "/Photobooth";
    QDir dir;
    if (!dir.exists(path)) {
        if (!dir.mkpath(path)) {
            qDebug() << ">>> [DOWNLOAD] Cannot create directory:" << path;
            return;
        }
        qDebug() << ">>> [DOWNLOAD] Created directory:" << path;
    }

    QDateTime now = QDateTime::currentDateTime();
    QString timestamp = now.toString("yyyyMMdd_hhmmss_zzz");
    QString originalName = QString::fromLocal8Bit(info.szFileName);
    int dotIndex = originalName.lastIndexOf('.');
    QString extension = (dotIndex != -1) ? originalName.mid(dotIndex) : ".jpg";
    QString uniqueFileName = QString("IMG_%1%2").arg(timestamp).arg(extension);
    QString fullPath = path + "/" + uniqueFileName;
    qDebug() << ">>> [DOWNLOAD] Unique file name:" << uniqueFileName;

    EdsStreamRef stream = nullptr;
    if (EdsCreateFileStream(fullPath.toLocal8Bit().data(), kEdsFileCreateDisposition_CreateAlways, kEdsAccess_ReadWrite, &stream) != EDS_ERR_OK) {
        qDebug() << ">>> [DOWNLOAD] Cannot create file stream";
        return;
    }

    EdsSetProgressCallback(stream, CameraControl::handleProgressEvent, kEdsProgressOption_Periodically, this);

    if (EdsDownload(item, info.size, stream) == EDS_ERR_OK) {
        EdsDownloadComplete(item);
        m_lastPhotoPath = QUrl::fromLocalFile(fullPath).toString();
        emit lastPhotoPathChanged();
        m_downloadProgress = 0;
        emit downloadProgressChanged();
        qDebug() << ">>> [DOWNLOAD] SUCCESS! Image saved to:" << m_lastPhotoPath;
    } else {
        qDebug() << ">>> [DOWNLOAD] ERROR: Download failed";
        EdsDownloadCancel(item);
    }

    if (stream) EdsRelease(stream);
    qDebug() << ">>> [DOWNLOAD] End download";
}

void CameraControl::updateLiveView()
{
    if (!m_camera || m_status != 1)
        return;

    if (m_isUpdatingLiveView)
        return;

    m_isUpdatingLiveView = true;

    EdsStreamRef stream = nullptr;
    EdsEvfImageRef evfImage = nullptr;

    EdsError err = EdsCreateMemoryStream(0, &stream);

    if (err == EDS_ERR_OK)
    {
        err = EdsCreateEvfImageRef(stream, &evfImage);
    }

    if (err == EDS_ERR_OK)
    {
        err = EdsDownloadEvfImage(m_camera, evfImage);

        // THÊM ĐOẠN NÀY NGAY TẠI ĐÂY
        if (err == EDS_ERR_OBJECT_NOTREADY)
        {
            if (evfImage)
                EdsRelease(evfImage);

            if (stream)
                EdsRelease(stream);

            m_isUpdatingLiveView = false;
            return;
        }
    }

    if (err == EDS_ERR_OK)
    {
        void* data = nullptr;
        EdsUInt64 length = 0;

        EdsGetPointer(stream, &data);
        EdsGetLength(stream, &length);

        if (data && length > 0)
        {
            QPixmap tempPixmap;

            if (tempPixmap.loadFromData(
                    static_cast<const uchar*>(data),
                    static_cast<uint>(length),
                    "JPG"))
            {
                currentPixmap = tempPixmap;
                m_refreshCount++;

                emit liveViewImageChanged();
            }
        }
    }

    if (evfImage)
        EdsRelease(evfImage);

    if (stream)
        EdsRelease(stream);

    m_isUpdatingLiveView = false;
}

void CameraControl::driveLens(int driveCommand) {
    if (m_camera) {
        EdsSendCommand(m_camera, kEdsCameraCommand_DriveLensEvf, driveCommand);
        qDebug() << "DriveLens command:" << driveCommand;
    }
}

void CameraControl::takePhoto()
{
    if (!m_camera)
        return;

    if (m_status != 1)
        return;

    if (m_isCapturing)
    {
        qDebug() << ">>> [PHOTO] Capture busy";
        return;
    }

    m_isCapturing = true;

    qDebug() << ">>> [PHOTO] Taking photo";

    // Half press AF
    EdsError err = EdsSendCommand(
        m_camera,
        kEdsCameraCommand_PressShutterButton,
        kEdsCameraCommand_ShutterButton_Halfway
        );

    if (err != EDS_ERR_OK)
    {
        qDebug() << ">>> [PHOTO] Half press failed:" << err;

        m_isCapturing = false;
        return;
    }

    // Full press
    QTimer::singleShot(100, this, [this]()
                       {
                           if (!m_camera)
                               return;

                           EdsError err = EdsSendCommand(
                               m_camera,
                               kEdsCameraCommand_PressShutterButton,
                               kEdsCameraCommand_ShutterButton_Completely
                               );

                           qDebug() << ">>> [PHOTO] Full press:" << err;
                       });

    // Release
    QTimer::singleShot(300, this, [this]()
                       {
                           if (m_camera)
                           {
                               EdsSendCommand(
                                   m_camera,
                                   kEdsCameraCommand_PressShutterButton,
                                   kEdsCameraCommand_ShutterButton_OFF
                                   );
                           }

                           m_isCapturing = false;

                           qDebug() << ">>> [PHOTO] Capture finished";
                       });
}

void CameraControl::halfPress()
{
    if (!m_camera) return;

    EdsSendCommand(
        m_camera,
        kEdsCameraCommand_PressShutterButton,
        kEdsCameraCommand_ShutterButton_Halfway
        );

    qDebug() << "Half press (AF)";
}

void CameraControl::fullPress()
{
    if (!m_camera)
        return;

    EdsSendCommand(
        m_camera,
        kEdsCameraCommand_PressShutterButton,
        kEdsCameraCommand_ShutterButton_Completely
        );

    QTimer::singleShot(200, this, [this]() {

        if (!m_camera)
            return;

        EdsSendCommand(
            m_camera,
            kEdsCameraCommand_PressShutterButton,
            kEdsCameraCommand_ShutterButton_OFF
            );
    });

    qDebug() << "Full press";
}
void CameraControl::releaseShutter()
{
    if (!m_camera) return;

    EdsSendCommand(
        m_camera,
        kEdsCameraCommand_PressShutterButton,
        kEdsCameraCommand_ShutterButton_OFF
        );

    qDebug() << "Shutter released";
}
void CameraControl::stopCamera()
{
    m_timer->stop();

    // Nếu đang update liveview thì đợi async
    if (m_isUpdatingLiveView)
    {
        QTimer::singleShot(50, this, &CameraControl::stopCamera);
        return;
    }

    if (m_camera)
    {
        EdsUInt32 device = kEdsEvfOutputDevice_TFT;

        EdsSetPropertyData(
            m_camera,
            kEdsPropID_Evf_OutputDevice,
            0,
            sizeof(device),
            &device
            );

        EdsCloseSession(m_camera);
        EdsRelease(m_camera);
        m_camera = nullptr;

        qDebug() << ">>> [STOP] Camera session closed and released";
    }

    if (!m_isReconnecting)
    {
        m_status = 3;
        emit connectionStatusChanged();
    }

    qDebug() << ">>> [STOP] Camera stopped";

    emit cameraStopped();
}
void CameraControl::restartCamera()
{
    qDebug() << ">>> [RECONNECT] Restarting camera...";

    if (m_status == 4)
        return;

    m_isReconnecting = true;

    m_status = 4;
    emit connectionStatusChanged();

    // Khi stop xong thì mới start lại
    connect(this,
            &CameraControl::cameraStopped,
            this,
            [this]()
            {
                qDebug() << ">>> [RECONNECT] Trying reconnect...";

                disconnect(this,
                           &CameraControl::cameraStopped,
                           nullptr,
                           nullptr);

                QTimer::singleShot(1000, this, [this]()
                                   {
                                       startCamera();
                                   });
            },
            Qt::SingleShotConnection);

    stopCamera();
}
void CameraControl::saveSettings()
{
    QJsonObject obj = settingsToJson();

    QJsonDocument doc(obj);

    QString path =
        QStandardPaths::writableLocation(
            QStandardPaths::AppDataLocation
            );

    QDir().mkpath(path);

    QFile file(path + "/camera_settings.json");

    if (file.open(QIODevice::WriteOnly))
    {
        file.write(doc.toJson(QJsonDocument::Indented));
        file.close();

        qDebug() << ">>> [SETTINGS] Saved to:"
                 << file.fileName();
    }
    else
    {
        qDebug() << ">>> [SETTINGS] Save failed!";
    }
    m_savedSettings = m_liveSettings;
}
void CameraControl::loadSettings()
{
    QString path =
        QStandardPaths::writableLocation(
            QStandardPaths::AppDataLocation
            );

    QFile file(path + "/camera_settings.json");

    if (!file.exists())
    {
        qDebug() << ">>> [SETTINGS] No settings file";
        return;
    }

    if (!file.open(QIODevice::ReadOnly))
    {
        qDebug() << ">>> [SETTINGS] Cannot open settings";
        return;
    }

    QByteArray data = file.readAll();
    file.close();

    QJsonDocument doc = QJsonDocument::fromJson(data);

    if (!doc.isObject())
        return;

    QJsonObject obj = doc.object();

    qDebug() << ">>> [SETTINGS] Loading saved settings";

    // =========================
    // LOAD vào SAVED SETTINGS
    // =========================

    jsonToSettings(obj);

    // =========================
    // UI HIỂN THỊ GIÁ TRỊ ĐÃ LƯU
    // =========================

    updateSetting(
        m_currentAeMode,
        m_savedSettings.aeMode,
        &CameraControl::currentAeModeChanged
        );

    updateSetting(
        m_currentIso,
        m_savedSettings.iso,
        &CameraControl::currentIsoChanged
        );

    updateSetting(
        m_currentTv,
        m_savedSettings.tv,
        &CameraControl::currentTvChanged
        );

    updateSetting(
        m_currentAv,
        m_savedSettings.av,
        &CameraControl::currentAvChanged
        );

    updateSetting(
        m_currentWB,
        m_savedSettings.wb,
        &CameraControl::currentWBChanged
        );

    updateSetting(
        m_currentQuality,
        m_savedSettings.quality,
        &CameraControl::currentQualityChanged
        );

    updateSetting(
        m_currentFlash,
        m_savedSettings.flash,
        &CameraControl::currentFlashChanged
        );

    updateSetting(
        m_currentExposure,
        m_savedSettings.exposure,
        &CameraControl::currentExposureChanged
        );

    updateSetting(
        m_currentMetering,
        m_savedSettings.metering,
        &CameraControl::currentMeteringChanged
        );

    updateSetting(
        m_currentAFMode,
        m_savedSettings.afMode,
        &CameraControl::currentAFModeChanged
        );

    updateSetting(
        m_currentPictureStyle,
        m_savedSettings.pictureStyle,
        &CameraControl::currentPictureStyleChanged
        );

    // =========================
    // realtime settings = saved settings
    // =========================

    m_liveSettings = m_savedSettings;

    qDebug() << ">>> [SETTINGS] Settings loaded OK";
}
void CameraControl::applySavedSettingsToCamera()
{
    setSetting("AE", m_savedSettings.aeMode);
    setSetting("ISO", m_savedSettings.iso);
    setSetting("Tv", m_savedSettings.tv);
    setSetting("Av", m_savedSettings.av);
    setSetting("WB", m_savedSettings.wb);
    setSetting("Quality", m_savedSettings.quality);
    setSetting("Flash", m_savedSettings.flash);
    setSetting("Exposure", m_savedSettings.exposure);
    setSetting("Metering", m_savedSettings.metering);
    setSetting("AFMode", m_savedSettings.afMode);
    setSetting("PictureStyle", m_savedSettings.pictureStyle);
}
QJsonObject CameraControl::settingsToJson() const
{
    QJsonObject obj;

    obj["AE"] = m_liveSettings.aeMode;
    obj["ISO"] = m_liveSettings.iso;
    obj["Tv"] = m_liveSettings.tv;
    obj["Av"] = m_liveSettings.av;
    obj["WB"] = m_liveSettings.wb;
    obj["Quality"] = m_liveSettings.quality;
    obj["Flash"] = m_liveSettings.flash;
    obj["Exposure"] = m_liveSettings.exposure;
    obj["Metering"] = m_liveSettings.metering;
    obj["AFMode"] = m_liveSettings.afMode;
    obj["PictureStyle"] = m_liveSettings.pictureStyle;

    return obj;
}
void CameraControl::jsonToSettings(const QJsonObject &obj)
{
    if (obj.contains("AE"))
        m_savedSettings.aeMode = obj["AE"].toString();

    if (obj.contains("ISO"))
        m_savedSettings.iso = obj["ISO"].toString();

    if (obj.contains("Tv"))
        m_savedSettings.tv = obj["Tv"].toString();

    if (obj.contains("Av"))
        m_savedSettings.av = obj["Av"].toString();

    if (obj.contains("WB"))
        m_savedSettings.wb = obj["WB"].toString();

    if (obj.contains("Quality"))
        m_savedSettings.quality = obj["Quality"].toString();

    if (obj.contains("Flash"))
        m_savedSettings.flash = obj["Flash"].toString();

    if (obj.contains("Exposure"))
        m_savedSettings.exposure = obj["Exposure"].toString();

    if (obj.contains("Metering"))
        m_savedSettings.metering = obj["Metering"].toString();

    if (obj.contains("AFMode"))
        m_savedSettings.afMode = obj["AFMode"].toString();

    if (obj.contains("PictureStyle"))
        m_savedSettings.pictureStyle = obj["PictureStyle"].toString();
}
CameraControl::~CameraControl()
{
    m_timer->stop();

    if (m_camera)
    {
        EdsUInt32 device = kEdsEvfOutputDevice_TFT;

        EdsSetPropertyData(
            m_camera,
            kEdsPropID_Evf_OutputDevice,
            0,
            sizeof(device),
            &device
            );

        EdsCloseSession(m_camera);
        EdsRelease(m_camera);
        m_camera = nullptr;
    }

    EdsTerminateSDK();

    qDebug() << ">>> [INFO] EDSDK terminated";
}
QString CameraControl::cameraStatus() const
{
    switch (m_status)
    {
    case 0:
        return "Loading";       // Đang kết nối

    case 1:
        return "Connected";     // Kết nối thành công

    case 2:
        return "Error";         // Lỗi camera

    case 3:
        return "Disconnected";  // Đã ngắt kết nối

    case 4:
        return "Reconnecting";  // Đang kết nối lại

    default:
        return "Unknown";
    }
}
void CameraControl::restoreSavedSettings()
{
    qDebug() << ">>> [SETTINGS] Restoring saved settings";

    // restore realtime settings
    m_liveSettings = m_savedSettings;

    // update UI
    updateSetting(
        m_currentAeMode,
        m_savedSettings.aeMode,
        &CameraControl::currentAeModeChanged
        );

    updateSetting(
        m_currentIso,
        m_savedSettings.iso,
        &CameraControl::currentIsoChanged
        );

    updateSetting(
        m_currentTv,
        m_savedSettings.tv,
        &CameraControl::currentTvChanged
        );

    updateSetting(
        m_currentAv,
        m_savedSettings.av,
        &CameraControl::currentAvChanged
        );

    updateSetting(
        m_currentWB,
        m_savedSettings.wb,
        &CameraControl::currentWBChanged
        );

    updateSetting(
        m_currentQuality,
        m_savedSettings.quality,
        &CameraControl::currentQualityChanged
        );

    updateSetting(
        m_currentFlash,
        m_savedSettings.flash,
        &CameraControl::currentFlashChanged
        );

    updateSetting(
        m_currentExposure,
        m_savedSettings.exposure,
        &CameraControl::currentExposureChanged
        );

    updateSetting(
        m_currentMetering,
        m_savedSettings.metering,
        &CameraControl::currentMeteringChanged
        );

    updateSetting(
        m_currentAFMode,
        m_savedSettings.afMode,
        &CameraControl::currentAFModeChanged
        );

    updateSetting(
        m_currentPictureStyle,
        m_savedSettings.pictureStyle,
        &CameraControl::currentPictureStyleChanged
        );

    // APPLY saved settings xuống camera
    applySavedSettingsToCamera();

    qDebug() << ">>> [SETTINGS] Restore completed";
}
