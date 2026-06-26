#ifndef CameraControl_H
#define CameraControl_H

#include <QObject>
#include <QPixmap>
#include <QString>
#include <QUrl>
#include <QTimer>
#ifdef _WIN32
#include <windows.h>
#endif
#include "EDSDK.h"

class CameraControl : public QObject {
    Q_OBJECT

    Q_PROPERTY(int connectionStatus READ connectionStatus NOTIFY connectionStatusChanged)
    Q_PROPERTY(QString liveViewImage READ liveViewImage NOTIFY liveViewImageChanged)
    Q_PROPERTY(QString lastPhotoPath READ lastPhotoPath NOTIFY lastPhotoPathChanged)
    Q_PROPERTY(qreal downloadProgress READ getDownloadProgress NOTIFY downloadProgressChanged)
    Q_PROPERTY(QString cameraStatus READ cameraStatus NOTIFY connectionStatusChanged)

    // Các property cho từng setting để giao diện bind
    Q_PROPERTY(QString currentAeMode READ currentAeMode NOTIFY currentAeModeChanged)
    Q_PROPERTY(QString currentTv READ currentTv NOTIFY currentTvChanged)
    Q_PROPERTY(QString currentAv READ currentAv NOTIFY currentAvChanged)
    Q_PROPERTY(QString currentIso READ currentIso NOTIFY currentIsoChanged)
    Q_PROPERTY(QString currentExposure READ currentExposure NOTIFY currentExposureChanged)
    Q_PROPERTY(QString currentWB READ currentWB NOTIFY currentWBChanged)
    Q_PROPERTY(QString currentMetering READ currentMetering NOTIFY currentMeteringChanged)
    Q_PROPERTY(QString currentQuality READ currentQuality NOTIFY currentQualityChanged)
    Q_PROPERTY(QString currentFlash READ currentFlash NOTIFY currentFlashChanged)
    Q_PROPERTY(QString currentAFMode READ currentAFMode NOTIFY currentAFModeChanged)
    Q_PROPERTY(QString currentPictureStyle READ currentPictureStyle NOTIFY currentPictureStyleChanged)

public:
    explicit CameraControl(QObject *parent = nullptr);
    ~CameraControl();

    bool setProperty(EdsPropertyID propID, EdsUInt32 value);
    int connectionStatus() const { return m_status; }
    QString liveViewImage() const { return QString::number(m_refreshCount); }
    QString lastPhotoPath() const { return m_lastPhotoPath; }
    qreal getDownloadProgress() const { return m_downloadProgress; }

    // Getter
    QString currentAeMode() const { return m_currentAeMode; }
    QString currentTv() const { return m_currentTv; }
    QString currentAv() const { return m_currentAv; }
    QString currentIso() const { return m_currentIso; }
    QString currentExposure() const { return m_currentExposure; }
    QString currentWB() const { return m_currentWB; }
    QString currentMetering() const { return m_currentMetering; }
    QString currentQuality() const { return m_currentQuality; }
    QString currentFlash() const { return m_currentFlash; }
    QString currentAFMode() const { return m_currentAFMode; }
    QString currentPictureStyle() const { return m_currentPictureStyle; }

    QString cameraStatus() const;

    Q_INVOKABLE void startCamera();
    Q_INVOKABLE void stopCamera();
    Q_INVOKABLE void restartCamera();
    Q_INVOKABLE void applySavedSettingsToCamera();
    Q_INVOKABLE void restoreSavedSettings();


    Q_INVOKABLE void takePhoto();
    Q_INVOKABLE void halfPress();
    Q_INVOKABLE void fullPress();
    Q_INVOKABLE void releaseShutter();

    Q_INVOKABLE void setSetting(const QString &settingName,
                                const QString &value);

    Q_INVOKABLE void saveSettings();

    Q_INVOKABLE void moveFocus(const QString &direction);

    // THÊM DÒNG NÀY
    Q_INVOKABLE void driveLens(int driveCommand);

    QPixmap currentPixmap;

signals:
    void connectionStatusChanged();
    void liveViewImageChanged();
    void lastPhotoPathChanged();
    void downloadProgressChanged();

    // Signals cho từng setting
    void currentAeModeChanged();
    void currentTvChanged();
    void currentAvChanged();
    void currentIsoChanged();
    void currentExposureChanged();
    void currentWBChanged();
    void currentMeteringChanged();
    void currentQualityChanged();
    void currentFlashChanged();
    void currentAFModeChanged();
    void currentPictureStyleChanged();
    void cameraStopped();

private slots:
    void updateLiveView();

private:

    QJsonObject settingsToJson() const;
    void jsonToSettings(const QJsonObject &obj);

    struct CameraSettings
    {
        QString aeMode;
        QString tv;
        QString av;
        QString iso;
        QString exposure;
        QString wb;
        QString metering;
        QString quality;
        QString flash;
        QString afMode;
        QString pictureStyle;
    };
    bool m_isReconnecting = false;
    bool m_isUpdatingLiveView = false;
    bool m_isCapturing = false;
    static EdsError EDSCALLBACK handleObjectEvent(
        EdsObjectEvent event,
        EdsBaseRef object,
        EdsVoid* context
        );

    static EdsError EDSCALLBACK handleProgressEvent(
        EdsUInt32 inPercent,
        EdsVoid* inContext,
        EdsBool* outCancel
        );

    static EdsError EDSCALLBACK handleStateEvent(
        EdsStateEvent event,
        EdsUInt32 parameter,
        EdsVoid* context
        );

    void downloadImage(EdsDirectoryItemRef item);

    void readCameraSettings();

    // load settings từ file json
    void loadSettings();

    // Helper để cập nhật setting
    template<typename T>
    void updateSetting(
        QString &member,
        const T &value,
        void (CameraControl::*signal)()
        );

    EdsCameraRef m_camera = nullptr;

    QTimer* m_timer = nullptr;

    // 0 = connecting
    // 1 = connected
    // 2 = error
    // 3 = disconnected
    // 4 = reconnecting
    int m_status = 2;    int m_refreshCount = 0;

    qreal m_downloadProgress = 0;

    QString m_lastPhotoPath = "";

    QString m_currentAeMode = "P";
    QString m_currentTv = "125";
    QString m_currentAv = "4.0";
    QString m_currentIso = "Auto";
    QString m_currentExposure = "0";
    QString m_currentWB = "Auto";
    QString m_currentMetering = "Evaluative";
    QString m_currentQuality = "LJF";
    QString m_currentFlash = "0xFFFFFFFF";
    QString m_currentAFMode = "1-point AF";
    QString m_currentPictureStyle = "Standard";
    CameraSettings m_liveSettings;
    CameraSettings m_savedSettings;
};

#endif
