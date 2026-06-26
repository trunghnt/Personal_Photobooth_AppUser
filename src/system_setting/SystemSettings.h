#ifndef SYSTEMSETTINGS_H
#define SYSTEMSETTINGS_H

#include <QObject>
#include <QString>
#include <QSettings>

class SystemSettings : public QObject
{
    Q_OBJECT

    // ===== CÀI ĐẶT MẶC ĐỊNH =====
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY languageChanged)
    Q_PROPERTY(QString country READ country WRITE setCountry NOTIFY countryChanged)
    Q_PROPERTY(QString runMode READ runMode WRITE setRunMode NOTIFY runModeChanged)
    Q_PROPERTY(QString server READ server WRITE setServer NOTIFY serverChanged)
    Q_PROPERTY(QString serverUrl READ serverUrl WRITE setServerUrl NOTIFY serverUrlChanged)

    // ===== BỘ HẸN GIỜ =====
    Q_PROPERTY(int previewTimer READ previewTimer WRITE setPreviewTimer NOTIFY previewTimerChanged)
    Q_PROPERTY(int selectScreenTimer READ selectScreenTimer WRITE setSelectScreenTimer NOTIFY selectScreenTimerChanged)
    Q_PROPERTY(int photoSelectTimer READ photoSelectTimer WRITE setPhotoSelectTimer NOTIFY photoSelectTimerChanged)
    Q_PROPERTY(int waitPaymentTimer READ waitPaymentTimer WRITE setWaitPaymentTimer NOTIFY waitPaymentTimerChanged)
    Q_PROPERTY(int errorScreenTimer READ errorScreenTimer WRITE setErrorScreenTimer NOTIFY errorScreenTimerChanged)
    Q_PROPERTY(int filterTimer READ filterTimer WRITE setFilterTimer NOTIFY filterTimerChanged)
    Q_PROPERTY(int paymentMethodTimer READ paymentMethodTimer WRITE setPaymentMethodTimer NOTIFY paymentMethodTimerChanged)
    Q_PROPERTY(int unitPaymentTimer READ unitPaymentTimer WRITE setUnitPaymentTimer NOTIFY unitPaymentTimerChanged)
    Q_PROPERTY(int discountTimer READ discountTimer WRITE setDiscountTimer NOTIFY discountTimerChanged)
    Q_PROPERTY(int printWaitTimer READ printWaitTimer WRITE setPrintWaitTimer NOTIFY printWaitTimerChanged)

    // ===== CÀI ĐẶT MÁY ẢNH =====
    Q_PROPERTY(int totalShots READ totalShots WRITE setTotalShots NOTIFY totalShotsChanged)
    Q_PROPERTY(int autoCountdown READ autoCountdown WRITE setAutoCountdown NOTIFY autoCountdownChanged)
    Q_PROPERTY(int shots4Cut READ shots4Cut WRITE setShots4Cut NOTIFY shots4CutChanged)
    Q_PROPERTY(int shots8Cut READ shots8Cut WRITE setShots8Cut NOTIFY shots8CutChanged)
    Q_PROPERTY(int maxThumbs READ maxThumbs WRITE setMaxThumbs NOTIFY maxThumbsChanged)
    Q_PROPERTY(int evfGcInterval READ evfGcInterval WRITE setEvfGcInterval NOTIFY evfGcIntervalChanged)
    Q_PROPERTY(int evfOffInterval READ evfOffInterval WRITE setEvfOffInterval NOTIFY evfOffIntervalChanged)

    // ===== CÀI ĐẶT NÂNG CAO =====
    Q_PROPERTY(bool cardPrinterEnabled READ cardPrinterEnabled WRITE setCardPrinterEnabled NOTIFY cardPrinterEnabledChanged)
    Q_PROPERTY(bool photoPrinterEnabled READ photoPrinterEnabled WRITE setPhotoPrinterEnabled NOTIFY photoPrinterEnabledChanged)
    Q_PROPERTY(bool powerCtrlEnabled READ powerCtrlEnabled WRITE setPowerCtrlEnabled NOTIFY powerCtrlEnabledChanged)
    Q_PROPERTY(bool pauseOpEnabled READ pauseOpEnabled WRITE setPauseOpEnabled NOTIFY pauseOpEnabledChanged)

    // ===== CÀI ĐẶT ÂM THANH =====
    Q_PROPERTY(bool voiceGuideEnabled READ voiceGuideEnabled WRITE setVoiceGuideEnabled NOTIFY voiceGuideEnabledChanged)
    Q_PROPERTY(bool bgmEnabled READ bgmEnabled WRITE setBgmEnabled NOTIFY bgmEnabledChanged)
    Q_PROPERTY(bool printBgmEnabled READ printBgmEnabled WRITE setPrintBgmEnabled NOTIFY printBgmEnabledChanged)
    Q_PROPERTY(qreal volume READ volume WRITE setVolume NOTIFY volumeChanged)

public:
    explicit SystemSettings(QObject *parent = nullptr);

    // =====================================================
    // STRUCT SETTINGS
    // =====================================================

    struct SettingsData
    {
        // ===== CÀI ĐẶT MẶC ĐỊNH =====
        QString language  = "Tiếng Việt";
        QString country   = "Việt Nam (VNM)";
        QString runMode   = "Chế độ sản xuất";
        QString server    = "Sản xuất";
        QString serverUrl = "https://prism.hingom.com";

        // ===== BỘ HẸN GIỜ =====
        int previewTimer       = 30;
        int selectScreenTimer  = 60;
        int photoSelectTimer   = 180;
        int waitPaymentTimer   = 120;
        int errorScreenTimer   = 10;
        int filterTimer        = 90;
        int paymentMethodTimer = 60;
        int unitPaymentTimer   = 60;
        int discountTimer      = 120;
        int printWaitTimer     = 60;

        // ===== MÁY ẢNH =====
        int totalShots     = 8;
        int autoCountdown  = 15;
        int maxThumbs      = 4;
        int evfGcInterval  = 300;
        int evfOffInterval = 500;
        int shots4Cut = 4;
        int shots8Cut = 8;

        // ===== NÂNG CAO =====
        bool cardPrinterEnabled  = false;
        bool photoPrinterEnabled = true;
        bool powerCtrlEnabled    = false;
        bool pauseOpEnabled      = false;

        // ===== ÂM THANH =====
        bool  voiceGuideEnabled = true;
        bool  bgmEnabled        = true;
        bool  printBgmEnabled   = true;
        qreal volume            = 0.7;
    };

    // =====================================================
    // GETTERS -> ĐỌC realtimeSettings
    // =====================================================

    QString language() const { return m_liveSettings.language; }
    QString country() const { return m_liveSettings.country; }
    QString runMode() const { return m_liveSettings.runMode; }
    QString server() const { return m_liveSettings.server; }
    QString serverUrl() const { return m_liveSettings.serverUrl; }

    int previewTimer() const { return m_liveSettings.previewTimer; }
    int selectScreenTimer() const { return m_liveSettings.selectScreenTimer; }
    int photoSelectTimer() const { return m_liveSettings.photoSelectTimer; }
    int waitPaymentTimer() const { return m_liveSettings.waitPaymentTimer; }
    int errorScreenTimer() const { return m_liveSettings.errorScreenTimer; }
    int filterTimer() const { return m_liveSettings.filterTimer; }
    int paymentMethodTimer() const { return m_liveSettings.paymentMethodTimer; }
    int unitPaymentTimer() const { return m_liveSettings.unitPaymentTimer; }
    int discountTimer() const { return m_liveSettings.discountTimer; }
    int printWaitTimer() const { return m_liveSettings.printWaitTimer; }

    int totalShots() const { return m_liveSettings.totalShots; }
    int autoCountdown() const { return m_liveSettings.autoCountdown; }
    int shots4Cut() const { return m_liveSettings.shots4Cut; }
    int shots8Cut() const { return m_liveSettings.shots8Cut; }
    int maxThumbs() const { return m_liveSettings.maxThumbs; }
    int evfGcInterval() const { return m_liveSettings.evfGcInterval; }
    int evfOffInterval() const { return m_liveSettings.evfOffInterval; }

    bool cardPrinterEnabled() const { return m_liveSettings.cardPrinterEnabled; }
    bool photoPrinterEnabled() const { return m_liveSettings.photoPrinterEnabled; }
    bool powerCtrlEnabled() const { return m_liveSettings.powerCtrlEnabled; }
    bool pauseOpEnabled() const { return m_liveSettings.pauseOpEnabled; }

    bool voiceGuideEnabled() const { return m_liveSettings.voiceGuideEnabled; }
    bool bgmEnabled() const { return m_liveSettings.bgmEnabled; }
    bool printBgmEnabled() const { return m_liveSettings.printBgmEnabled; }
    qreal volume() const { return m_liveSettings.volume; }

    // ===== SETTERS =====

    void setLanguage(const QString &value);
    void setCountry(const QString &value);
    void setRunMode(const QString &value);
    void setServer(const QString &value);
    void setServerUrl(const QString &value);

    void setPreviewTimer(int value);
    void setSelectScreenTimer(int value);
    void setPhotoSelectTimer(int value);
    void setWaitPaymentTimer(int value);
    void setErrorScreenTimer(int value);
    void setFilterTimer(int value);
    void setPaymentMethodTimer(int value);
    void setUnitPaymentTimer(int value);
    void setDiscountTimer(int value);
    void setPrintWaitTimer(int value);

    void setTotalShots(int value);
    void setAutoCountdown(int value);
    void setShots4Cut(int value);
    void setShots8Cut(int value);
    void setMaxThumbs(int value);
    void setEvfGcInterval(int value);
    void setEvfOffInterval(int value);

    void setCardPrinterEnabled(bool value);
    void setPhotoPrinterEnabled(bool value);
    void setPowerCtrlEnabled(bool value);
    void setPauseOpEnabled(bool value);

    void setVoiceGuideEnabled(bool value);
    void setBgmEnabled(bool value);
    void setPrintBgmEnabled(bool value);
    void setVolume(qreal value);

    // ===== HÀM GỌI TỪ QML =====

    Q_INVOKABLE void saveSettings();
    Q_INVOKABLE void loadSettings();
    Q_INVOKABLE void clearQueue();

    // Restore lại giá trị đã lưu nếu user bấm Back
    Q_INVOKABLE void restoreSavedSettings();

signals:

    // ===== SIGNALS — CÀI ĐẶT MẶC ĐỊNH =====
    void languageChanged();
    void countryChanged();
    void runModeChanged();
    void serverChanged();
    void serverUrlChanged();

    // ===== SIGNALS — BỘ HẸN GIỜ =====
    void previewTimerChanged();
    void selectScreenTimerChanged();
    void photoSelectTimerChanged();
    void waitPaymentTimerChanged();
    void errorScreenTimerChanged();
    void filterTimerChanged();
    void paymentMethodTimerChanged();
    void unitPaymentTimerChanged();
    void discountTimerChanged();
    void printWaitTimerChanged();

    // ===== SIGNALS — MÁY ẢNH =====
    void totalShotsChanged();
    void autoCountdownChanged();
    void shots4CutChanged();
    void shots8CutChanged();
    void maxThumbsChanged();
    void evfGcIntervalChanged();
    void evfOffIntervalChanged();

    // ===== SIGNALS — NÂNG CAO =====
    void cardPrinterEnabledChanged();
    void photoPrinterEnabledChanged();
    void powerCtrlEnabledChanged();
    void pauseOpEnabledChanged();

    // ===== SIGNALS — ÂM THANH =====
    void voiceGuideEnabledChanged();
    void bgmEnabledChanged();
    void printBgmEnabledChanged();
    void volumeChanged();

    // ===== SIGNALS — CHUNG =====
    void settingsSaved();
    void queueCleared();

private:

    QSettings m_settings;

    // =====================================================
    // realtime settings
    // đổi trên UI 
    // =====================================================

    SettingsData m_liveSettings;

    // =====================================================
    // saved settings
    // chỉ cập nhật khi bấm Save
    // =====================================================

    SettingsData m_savedSettings;
};

#endif