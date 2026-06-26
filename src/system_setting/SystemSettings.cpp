#include "SystemSettings.h"
#include <QDebug>

// ===== CONSTRUCTOR =====

SystemSettings::SystemSettings(QObject *parent)
    : QObject(parent)
    , m_settings("PhotoBooth", "SystemSettings")
{
    qDebug() << ">>> [SystemSettings] Initializing...";
    loadSettings();
    // realtime = saved
    m_liveSettings = m_savedSettings;
    qDebug() << ">>> [SystemSettings] Ready";
}

// ===== HÀM LƯU CÀI ĐẶT =====

void SystemSettings::saveSettings()
{
    qDebug() << ">>> [SystemSettings] Saving settings...";

    // copy live -> saved
    m_savedSettings = m_liveSettings;

    // ===== CÀI ĐẶT MẶC ĐỊNH =====
    m_settings.setValue("language",  m_savedSettings.language);
    m_settings.setValue("country",   m_savedSettings.country);
    m_settings.setValue("runMode",   m_savedSettings.runMode);
    m_settings.setValue("server",    m_savedSettings.server);
    m_settings.setValue("serverUrl", m_savedSettings.serverUrl);

    // ===== BỘ HẸN GIỜ =====
    m_settings.setValue("previewTimer",       m_savedSettings.previewTimer);
    m_settings.setValue("selectScreenTimer",  m_savedSettings.selectScreenTimer);
    m_settings.setValue("photoSelectTimer",   m_savedSettings.photoSelectTimer);
    m_settings.setValue("waitPaymentTimer",   m_savedSettings.waitPaymentTimer);
    m_settings.setValue("errorScreenTimer",   m_savedSettings.errorScreenTimer);
    m_settings.setValue("filterTimer",        m_savedSettings.filterTimer);
    m_settings.setValue("paymentMethodTimer", m_savedSettings.paymentMethodTimer);
    m_settings.setValue("unitPaymentTimer",   m_savedSettings.unitPaymentTimer);
    m_settings.setValue("discountTimer",      m_savedSettings.discountTimer);
    m_settings.setValue("printWaitTimer",     m_savedSettings.printWaitTimer);

    // ===== MÁY ẢNH =====
    m_settings.setValue("totalShots",     m_savedSettings.totalShots);
    m_settings.setValue("autoCountdown",  m_savedSettings.autoCountdown);
    m_settings.setValue("shots4Cut", m_savedSettings.shots4Cut);
    m_settings.setValue("shots8Cut", m_savedSettings.shots8Cut);
    m_settings.setValue("maxThumbs",      m_savedSettings.maxThumbs);
    m_settings.setValue("evfGcInterval",  m_savedSettings.evfGcInterval);
    m_settings.setValue("evfOffInterval", m_savedSettings.evfOffInterval);

    // ===== NÂNG CAO =====
    m_settings.setValue("cardPrinterEnabled",  m_savedSettings.cardPrinterEnabled);
    m_settings.setValue("photoPrinterEnabled", m_savedSettings.photoPrinterEnabled);
    m_settings.setValue("powerCtrlEnabled",    m_savedSettings.powerCtrlEnabled);
    m_settings.setValue("pauseOpEnabled",      m_savedSettings.pauseOpEnabled);

    // ===== ÂM THANH =====
    m_settings.setValue("voiceGuideEnabled", m_savedSettings.voiceGuideEnabled);
    m_settings.setValue("bgmEnabled",        m_savedSettings.bgmEnabled);
    m_settings.setValue("printBgmEnabled",   m_savedSettings.printBgmEnabled);
    m_settings.setValue("volume",            m_savedSettings.volume);

    m_settings.sync();

    qDebug() << ">>> [SystemSettings] Settings saved successfully";

    emit settingsSaved();
}

// ===== HÀM ĐỌC CÀI ĐẶT =====

void SystemSettings::loadSettings()
{
    qDebug() << ">>> [SystemSettings] Loading settings...";

    // ===== CÀI ĐẶT MẶC ĐỊNH =====
    m_savedSettings.language =
        m_settings.value("language", m_savedSettings.language).toString();

    m_savedSettings.country =
        m_settings.value("country", m_savedSettings.country).toString();

    m_savedSettings.runMode =
        m_settings.value("runMode", m_savedSettings.runMode).toString();

    m_savedSettings.server =
        m_settings.value("server", m_savedSettings.server).toString();

    m_savedSettings.serverUrl =
        m_settings.value("serverUrl", m_savedSettings.serverUrl).toString();

    // ===== BỘ HẸN GIỜ =====
    m_savedSettings.previewTimer =
        m_settings.value("previewTimer", m_savedSettings.previewTimer).toInt();

    m_savedSettings.selectScreenTimer =
        m_settings.value("selectScreenTimer", m_savedSettings.selectScreenTimer).toInt();

    m_savedSettings.photoSelectTimer =
        m_settings.value("photoSelectTimer", m_savedSettings.photoSelectTimer).toInt();

    m_savedSettings.waitPaymentTimer =
        m_settings.value("waitPaymentTimer", m_savedSettings.waitPaymentTimer).toInt();

    m_savedSettings.errorScreenTimer =
        m_settings.value("errorScreenTimer", m_savedSettings.errorScreenTimer).toInt();

    m_savedSettings.filterTimer =
        m_settings.value("filterTimer", m_savedSettings.filterTimer).toInt();

    m_savedSettings.paymentMethodTimer =
        m_settings.value("paymentMethodTimer", m_savedSettings.paymentMethodTimer).toInt();

    m_savedSettings.unitPaymentTimer =
        m_settings.value("unitPaymentTimer", m_savedSettings.unitPaymentTimer).toInt();

    m_savedSettings.discountTimer =
        m_settings.value("discountTimer", m_savedSettings.discountTimer).toInt();

    m_savedSettings.printWaitTimer =
        m_settings.value("printWaitTimer", m_savedSettings.printWaitTimer).toInt();

    // ===== MÁY ẢNH =====
    m_savedSettings.totalShots =
        m_settings.value("totalShots", m_savedSettings.totalShots).toInt();

    m_savedSettings.autoCountdown =
        m_settings.value("autoCountdown", m_savedSettings.autoCountdown).toInt();

    m_savedSettings.shots4Cut =
        m_settings.value("shots4Cut", m_savedSettings.shots4Cut).toInt();

    m_savedSettings.shots8Cut =
        m_settings.value("shots8Cut", m_savedSettings.shots8Cut).toInt();

    m_savedSettings.maxThumbs =
        m_settings.value("maxThumbs", m_savedSettings.maxThumbs).toInt();

    m_savedSettings.evfGcInterval =
        m_settings.value("evfGcInterval", m_savedSettings.evfGcInterval).toInt();

    m_savedSettings.evfOffInterval =
        m_settings.value("evfOffInterval", m_savedSettings.evfOffInterval).toInt();

    // ===== NÂNG CAO =====
    m_savedSettings.cardPrinterEnabled =
        m_settings.value("cardPrinterEnabled", m_savedSettings.cardPrinterEnabled).toBool();

    m_savedSettings.photoPrinterEnabled =
        m_settings.value("photoPrinterEnabled", m_savedSettings.photoPrinterEnabled).toBool();

    m_savedSettings.powerCtrlEnabled =
        m_settings.value("powerCtrlEnabled", m_savedSettings.powerCtrlEnabled).toBool();

    m_savedSettings.pauseOpEnabled =
        m_settings.value("pauseOpEnabled", m_savedSettings.pauseOpEnabled).toBool();

    // ===== ÂM THANH =====
    m_savedSettings.voiceGuideEnabled =
        m_settings.value("voiceGuideEnabled", m_savedSettings.voiceGuideEnabled).toBool();

    m_savedSettings.bgmEnabled =
        m_settings.value("bgmEnabled", m_savedSettings.bgmEnabled).toBool();

    m_savedSettings.printBgmEnabled =
        m_settings.value("printBgmEnabled", m_savedSettings.printBgmEnabled).toBool();

    m_savedSettings.volume =
        m_settings.value("volume", m_savedSettings.volume).toReal();

    // saved -> live
    m_liveSettings = m_savedSettings;

    qDebug() << ">>> [SystemSettings] Settings loaded successfully";
}
void SystemSettings::restoreSavedSettings()
{
    qDebug() << ">>> [SystemSettings] Restoring saved settings...";

    m_liveSettings = m_savedSettings;

    emit languageChanged();
    emit countryChanged();
    emit runModeChanged();
    emit serverChanged();
    emit serverUrlChanged();

    emit previewTimerChanged();
    emit selectScreenTimerChanged();
    emit photoSelectTimerChanged();
    emit waitPaymentTimerChanged();
    emit errorScreenTimerChanged();
    emit filterTimerChanged();
    emit paymentMethodTimerChanged();
    emit unitPaymentTimerChanged();
    emit discountTimerChanged();
    emit printWaitTimerChanged();

    emit totalShotsChanged();
    emit autoCountdownChanged();
    emit shots4CutChanged();
    emit shots8CutChanged();
    emit maxThumbsChanged();
    emit evfGcIntervalChanged();
    emit evfOffIntervalChanged();

    emit cardPrinterEnabledChanged();
    emit photoPrinterEnabledChanged();
    emit powerCtrlEnabledChanged();
    emit pauseOpEnabledChanged();

    emit voiceGuideEnabledChanged();
    emit bgmEnabledChanged();
    emit printBgmEnabledChanged();
    emit volumeChanged();
}

// ===== HÀM XÓA HÀNG CHỜ =====

void SystemSettings::clearQueue()
{
    qDebug() << ">>> [SystemSettings] Clearing API queue...";
    // TODO: kết nối API thực để xóa hàng chờ
    qDebug() << ">>> [SystemSettings] API queue cleared";
    emit queueCleared();
}

// ===== SETTERS — CÀI ĐẶT MẶC ĐỊNH =====

void SystemSettings::setLanguage(const QString &value)
{
    if (m_liveSettings.language != value) {

        m_liveSettings.language = value;

        qDebug() << ">>> [SystemSettings] language changed to:" << value;

        emit languageChanged();
    }
}

void SystemSettings::setCountry(const QString &value)
{
    if (m_liveSettings.country != value) {

        m_liveSettings.country = value;

        qDebug() << ">>> [SystemSettings] country changed to:" << value;

        emit countryChanged();
    }
}

void SystemSettings::setRunMode(const QString &value)
{
    if (m_liveSettings.runMode != value) {

        m_liveSettings.runMode = value;

        qDebug() << ">>> [SystemSettings] runMode changed to:" << value;

        emit runModeChanged();
    }
}

void SystemSettings::setServer(const QString &value)
{
    if (m_liveSettings.server != value) {

        m_liveSettings.server = value;

        qDebug() << ">>> [SystemSettings] server changed to:" << value;

        emit serverChanged();
    }
}

void SystemSettings::setServerUrl(const QString &value)
{
    if (m_liveSettings.serverUrl != value) {

        m_liveSettings.serverUrl = value;

        qDebug() << ">>> [SystemSettings] serverUrl changed to:" << value;

        emit serverUrlChanged();
    }
}

// ===== SETTERS — BỘ HẸN GIỜ =====

void SystemSettings::setPreviewTimer(int value)
{
    if (m_liveSettings.previewTimer != value) {

        m_liveSettings.previewTimer = value;

        qDebug() << ">>> [SystemSettings] previewTimer changed to:" << value;

        emit previewTimerChanged();
    }
}

void SystemSettings::setSelectScreenTimer(int value)
{
    if (m_liveSettings.selectScreenTimer != value) {

        m_liveSettings.selectScreenTimer = value;

        qDebug() << ">>> [SystemSettings] selectScreenTimer changed to:" << value;

        emit selectScreenTimerChanged();
    }
}

void SystemSettings::setPhotoSelectTimer(int value)
{
    if (m_liveSettings.photoSelectTimer != value) {

        m_liveSettings.photoSelectTimer = value;

        qDebug() << ">>> [SystemSettings] photoSelectTimer changed to:" << value;

        emit photoSelectTimerChanged();
    }
}

void SystemSettings::setWaitPaymentTimer(int value)
{
    if (m_liveSettings.waitPaymentTimer != value) {

        m_liveSettings.waitPaymentTimer = value;

        qDebug() << ">>> [SystemSettings] waitPaymentTimer changed to:" << value;

        emit waitPaymentTimerChanged();
    }
}

void SystemSettings::setErrorScreenTimer(int value)
{
    if (m_liveSettings.errorScreenTimer != value) {

        m_liveSettings.errorScreenTimer = value;

        qDebug() << ">>> [SystemSettings] errorScreenTimer changed to:" << value;

        emit errorScreenTimerChanged();
    }
}

void SystemSettings::setFilterTimer(int value)
{
    if (m_liveSettings.filterTimer != value) {

        m_liveSettings.filterTimer = value;

        qDebug() << ">>> [SystemSettings] filterTimer changed to:" << value;

        emit filterTimerChanged();
    }
}

void SystemSettings::setPaymentMethodTimer(int value)
{
    if (m_liveSettings.paymentMethodTimer != value) {

        m_liveSettings.paymentMethodTimer = value;

        qDebug() << ">>> [SystemSettings] paymentMethodTimer changed to:" << value;

        emit paymentMethodTimerChanged();
    }
}

void SystemSettings::setUnitPaymentTimer(int value)
{
    if (m_liveSettings.unitPaymentTimer != value) {

        m_liveSettings.unitPaymentTimer = value;

        qDebug() << ">>> [SystemSettings] unitPaymentTimer changed to:" << value;

        emit unitPaymentTimerChanged();
    }
}

void SystemSettings::setDiscountTimer(int value)
{
    if (m_liveSettings.discountTimer != value) {

        m_liveSettings.discountTimer = value;

        qDebug() << ">>> [SystemSettings] discountTimer changed to:" << value;

        emit discountTimerChanged();
    }
}

void SystemSettings::setPrintWaitTimer(int value)
{
    if (m_liveSettings.printWaitTimer != value) {

        m_liveSettings.printWaitTimer = value;

        qDebug() << ">>> [SystemSettings] printWaitTimer changed to:" << value;

        emit printWaitTimerChanged();
    }
}

// ===== SETTERS — MÁY ẢNH =====

void SystemSettings::setTotalShots(int value)
{
    if (m_liveSettings.totalShots != value) {

        m_liveSettings.totalShots = value;

        qDebug() << ">>> [SystemSettings] totalShots changed to:" << value;

        emit totalShotsChanged();
    }
}

void SystemSettings::setAutoCountdown(int value)
{
    if (m_liveSettings.autoCountdown != value) {

        m_liveSettings.autoCountdown = value;

        qDebug() << ">>> [SystemSettings] autoCountdown changed to:" << value;

        emit autoCountdownChanged();
    }
}

void SystemSettings::setShots4Cut(int value)
{
    if (m_liveSettings.shots4Cut != value) {
        m_liveSettings.shots4Cut = value;
        qDebug() << ">>> [SystemSettings] shots4Cut changed to:" << value;
        emit shots4CutChanged();
    }
}

void SystemSettings::setShots8Cut(int value)
{
    if (m_liveSettings.shots8Cut != value) {
        m_liveSettings.shots8Cut = value;
        qDebug() << ">>> [SystemSettings] shots8Cut changed to:" << value;
        emit shots8CutChanged();
    }
}

void SystemSettings::setMaxThumbs(int value)
{
    if (m_liveSettings.maxThumbs != value) {

        m_liveSettings.maxThumbs = value;

        qDebug() << ">>> [SystemSettings] maxThumbs changed to:" << value;

        emit maxThumbsChanged();
    }
}

void SystemSettings::setEvfGcInterval(int value)
{
    if (m_liveSettings.evfGcInterval != value) {

        m_liveSettings.evfGcInterval = value;

        qDebug() << ">>> [SystemSettings] evfGcInterval changed to:" << value;

        emit evfGcIntervalChanged();
    }
}

void SystemSettings::setEvfOffInterval(int value)
{
    if (m_liveSettings.evfOffInterval != value) {

        m_liveSettings.evfOffInterval = value;

        qDebug() << ">>> [SystemSettings] evfOffInterval changed to:" << value;

        emit evfOffIntervalChanged();
    }
}

// ===== SETTERS — NÂNG CAO =====

void SystemSettings::setCardPrinterEnabled(bool value)
{
    if (m_liveSettings.cardPrinterEnabled != value) {

        m_liveSettings.cardPrinterEnabled = value;

        qDebug() << ">>> [SystemSettings] cardPrinterEnabled changed to:" << value;

        emit cardPrinterEnabledChanged();
    }
}

void SystemSettings::setPhotoPrinterEnabled(bool value)
{
    if (m_liveSettings.photoPrinterEnabled != value) {

        m_liveSettings.photoPrinterEnabled = value;

        qDebug() << ">>> [SystemSettings] photoPrinterEnabled changed to:" << value;

        emit photoPrinterEnabledChanged();
    }
}

void SystemSettings::setPowerCtrlEnabled(bool value)
{
    if (m_liveSettings.powerCtrlEnabled != value) {

        m_liveSettings.powerCtrlEnabled = value;

        qDebug() << ">>> [SystemSettings] powerCtrlEnabled changed to:" << value;

        emit powerCtrlEnabledChanged();
    }
}

void SystemSettings::setPauseOpEnabled(bool value)
{
    if (m_liveSettings.pauseOpEnabled != value) {

        m_liveSettings.pauseOpEnabled = value;

        qDebug() << ">>> [SystemSettings] pauseOpEnabled changed to:" << value;

        emit pauseOpEnabledChanged();
    }
}

// ===== SETTERS — ÂM THANH =====

void SystemSettings::setVoiceGuideEnabled(bool value)
{
    if (m_liveSettings.voiceGuideEnabled != value) {

        m_liveSettings.voiceGuideEnabled = value;

        qDebug() << ">>> [SystemSettings] voiceGuideEnabled changed to:" << value;

        emit voiceGuideEnabledChanged();
    }
}

void SystemSettings::setBgmEnabled(bool value)
{
    if (m_liveSettings.bgmEnabled != value) {

        m_liveSettings.bgmEnabled = value;

        qDebug() << ">>> [SystemSettings] bgmEnabled changed to:" << value;

        emit bgmEnabledChanged();
    }
}

void SystemSettings::setPrintBgmEnabled(bool value)
{
    if (m_liveSettings.printBgmEnabled != value) {

        m_liveSettings.printBgmEnabled = value;

        qDebug() << ">>> [SystemSettings] printBgmEnabled changed to:" << value;

        emit printBgmEnabledChanged();
    }
}

void SystemSettings::setVolume(qreal value)
{
    if (m_liveSettings.volume != value) {

        m_liveSettings.volume = value;

        qDebug() << ">>> [SystemSettings] volume changed to:" << value;

        emit volumeChanged();
    }
}