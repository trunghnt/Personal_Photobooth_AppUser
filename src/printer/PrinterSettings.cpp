#include "PrinterSettings.h"
#include <QSettings>
#include <QDateTime>
#include <QDebug>
#include <QFileInfo>
#include <QImage>
#include <QUrl>

#ifdef Q_OS_WIN
#  ifndef WIN32_LEAN_AND_MEAN
#    define WIN32_LEAN_AND_MEAN
#  endif
#  include <windows.h>
#endif
#include "CspStat.h"

// ════════════════════════════════════════════════════════════════
//  CONSTRUCTOR / DESTRUCTOR
// ════════════════════════════════════════════════════════════════

PrinterSettings::PrinterSettings(QObject *parent)
    : QObject(parent)
{
    loadSettings();

    m_pollTimer = new QTimer(this);
    m_pollTimer->setInterval(3000);
    connect(m_pollTimer, &QTimer::timeout,
            this, &PrinterSettings::pollPrinterStatus);

    if (connectToDnp())
        m_pollTimer->start();
}

PrinterSettings::~PrinterSettings()
{
    m_pollTimer->stop();
    disconnectDnp();
}

// ════════════════════════════════════════════════════════════════
//  KẾT NỐI / NGẮT KẾT NỐI
// ════════════════════════════════════════════════════════════════

bool PrinterSettings::connectToDnp()
{
    if (m_connected)
        return true;

    // GetPrinterPortNum() tìm tất cả máy in DNP đang kết nối.
    // portArray nhận danh sách port numbers phân cách bởi '\0',
    // hàm trả về số lượng máy in tìm được.
    char portArray[256] = {};
    long found = GetPrinterPortNum(portArray, sizeof(portArray));

    if (found <= 0)
    {
        appendLog(QString("[%1] Không tìm thấy máy in DNP QW-410")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss")));
        m_printerStatus = "Không tìm thấy máy in";
        emit printerStatusChanged();
        return false;
    }

    // Lấy port đầu tiên tìm được
    m_portNum = static_cast<long>(static_cast<unsigned char>(portArray[0]));

    m_connected     = true;
    m_printerName   = "DNP QW-410";
    m_printerStatus = "Đã kết nối";
    emit printerStatusChanged();

    appendLog(QString("[%1] Tìm thấy %2 máy in – kết nối port %3")
                  .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                  .arg(found)
                  .arg(m_portNum));

    // Đọc thông tin lần đầu ngay sau khi kết nối
    readStatusFromSdk();
    return true;
}

void PrinterSettings::disconnectDnp()
{
    if (!m_connected)
        return;

    // SDK DNP không có hàm Close riêng cho từng port,
    m_portNum       = -1;
    m_connected     = false;
    m_printerStatus = "Đã ngắt kết nối";
    emit printerStatusChanged();
    appendLog(QString("[%1] Đã ngắt kết nối máy in")
                  .arg(QDateTime::currentDateTime().toString("hh:mm:ss")));
}

// ════════════════════════════════════════════════════════════════
//  ĐỌC TRẠNG THÁI TỪ SDK
// ════════════════════════════════════════════════════════════════

QString PrinterSettings::statusCodeToString(long code)
{
    // Nhóm USUALLY
    if (code & GROUP_USUALLY)
    {
        long sub = code & 0x0000FFFF;
        if (sub & 0x0001) return "Sẵn sàng";
        if (sub & 0x0002) return "Đang in...";
        if (sub & 0x0004) return "Dừng";
        if (sub & 0x0008) return "Hết giấy";
        if (sub & 0x0010) return "Hết ribbon";
        if (sub & 0x0020) return "Đang làm mát đầu in";
        if (sub & 0x0040) return "Đang làm mát motor";
        if (sub & 0x0080) return "Chế độ chờ";
    }
    // Nhóm SETTING (lỗi vật lý)
    if (code & GROUP_SETTING)
    {
        long sub = code & 0x0000FFFF;
        if (sub & 0x0001) return "Lỗi: Nắp máy mở";
        if (sub & 0x0002) return "Lỗi: Kẹt giấy";
        if (sub & 0x0004) return "Lỗi: Ribbon";
        if (sub & 0x0008) return "Lỗi: Giấy";
        if (sub & 0x0010) return "Lỗi: Dữ liệu";
        if (sub & 0x0020) return "Lỗi: Hộp giấy vụn";
    }
    // Nhóm HARDWARE
    if (code & GROUP_HARDWARE)
        return QString("Lỗi phần cứng: 0x%1").arg(code, 8, 16, QChar('0'));
    // Nhóm SYSTEM
    if (code & GROUP_SYSTEM)
        return QString("Lỗi hệ thống: 0x%1").arg(code, 8, 16, QChar('0'));

    if (code == STATUS_ERROR)    return "Lỗi không xác định";
    if (code == CSPSTATUS_TIMEOUT) return "Timeout";

    return QString("Trạng thái: 0x%1").arg(code, 8, 16, QChar('0'));
}

void PrinterSettings::readStatusFromSdk()
{
    if (!m_connected || m_portNum < 0)
        return;

    // ── 1. Trạng thái tổng quan ──
    long status = GetStatus(m_portNum);
    m_printStatus = statusCodeToString(status);

    bool hasError = (status & STATUS_ERROR) ||
                    (status & GROUP_SETTING) ||
                    (status & GROUP_HARDWARE);

    if (status & GROUP_USUALLY)
    {
        long sub = status & 0x0000FFFF;
        if (sub & 0x0002)
            m_printerStatus = "Đang in...";
        else if (sub & 0x0001)
            m_printerStatus = "Sẵn sàng";
        else
            m_printerStatus = m_printStatus;
    }
    else if (hasError)
    {
        m_printerStatus = m_printStatus;
        m_errorCode     = QString("0x%1").arg(status, 8, 16, QChar('0'));
    }

    // ── 2. Firmware version ──
    {
        char buf[128] = {};
        if (GetFirmwVersion(m_portNum, buf) > 0)
            m_firmwareVersion = QString::fromLatin1(buf).trimmed();
    }

    // ── 3. Serial number ──
    {
        char buf[64] = {};
        if (GetSerialNo(m_portNum, buf) > 0)
            m_serialNumber = QString::fromLatin1(buf).trimmed();
    }

    // ── 4. Thông tin ribbon / media ──
    // GetMedia() trả về chuỗi mô tả ribbon hiện tại
    {
        char buf[128] = {};
        if (GetMedia(m_portNum, buf) > 0)
        {
            QString mediaStr = QString::fromLatin1(buf).trimmed();
            // Chuỗi thường có dạng "4x6", "4.5x6", v.v.
            m_ribbonType = mediaStr.isEmpty() ? "-" : mediaStr;
        }
    }

    // ── 5. Số lượng ribbon còn lại ──
    // GetMediaCounter() trả về số lượng còn lại trong cuộn ribbon
    {
        long remain = GetMediaCounter(m_portNum);
        if (remain >= 0)
        {
            m_ribbonRemain    = static_cast<int>(remain);
            m_remainingPrints = static_cast<int>(remain);
            m_paperCount      = static_cast<int>(remain);
        }
    }

    // ── 6. Tổng số bản đã in (lifetime counter) ──
    {
        long total = GetCounterL(m_portNum);
        if (total >= 0)
            m_totalPrints = static_cast<int>(total);
    }

    // ── 7. Số bản đã in kể từ lần thay ribbon (counter A) ──
    {
        long headCnt = GetCounterA(m_portNum);
        if (headCnt >= 0)
            m_headCount = static_cast<int>(headCnt);
    }

    // ── 8. Sensor info (thông báo in) ──
    {
        char buf[256] = {};
        if (GetSensorInfo(m_portNum, buf) > 0)
        {
            QString info = QString::fromLatin1(buf).trimmed();
            m_printMessage = info.isEmpty() ? "-" : info;
        }
    }

    // ── 9. Xóa lỗi nếu trạng thái tốt ──
    if (!hasError)
        m_errorCode = "None";

    emit printerStatusChanged();
}

void PrinterSettings::pollPrinterStatus()
{
    if (!m_connected)
        return;
    readStatusFromSdk();
}

// ════════════════════════════════════════════════════════════════
//  LÀM MỚI MÁY IN
// ════════════════════════════════════════════════════════════════

void PrinterSettings::refreshPrinter()
{
    appendLog(QString("[%1] Đang làm mới máy in...")
                  .arg(QDateTime::currentDateTime().toString("hh:mm:ss")));

    m_pollTimer->stop();
    disconnectDnp();

    if (connectToDnp())
    {
        m_pollTimer->start();
        appendLog(QString("[%1] Làm mới thành công: %2")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                      .arg(m_printerName));
    }
    else
    {
        appendLog(QString("[%1] Làm mới thất bại – không tìm thấy máy in")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss")));
    }
}

// ════════════════════════════════════════════════════════════════
//  IN THỬ
// ════════════════════════════════════════════════════════════════

void PrinterSettings::testPrint(const QString &imagePath)
{
    if (!m_connected || m_portNum < 0)
    {
        appendLog(QString("[%1] In thử thất bại – chưa kết nối máy in")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss")));
        return;
    }

    QString path = imagePath;
    // QML có thể truyền dạng "file:///C:/..." → chuyển về đường dẫn thực
    if (path.startsWith("file:///"))
        path = QUrl(path).toLocalFile();

    if (path.isEmpty() || !QFileInfo::exists(path))
    {
        appendLog(QString("[%1] In thử thất bại – không tìm thấy file: %2")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                      .arg(path));
        return;
    }

    appendLog(QString("[%1] Bắt đầu in thử: %2")
                  .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                  .arg(QFileInfo(path).fileName()));
    appendLog(QString("  Chỉnh màu=%1  Xoay=%2  Không viền=%3  HalfCut=%4")
                  .arg(m_colorCorrection ? "Bật" : "Tắt")
                  .arg(m_autoRotate      ? "Bật" : "Tắt")
                  .arg(m_borderless      ? "Bật" : "Tắt")
                  .arg(m_halfCut         ? "Bật" : "Tắt"));

    // ── Tải ảnh vào QImage ──
    QImage img(path);
    if (img.isNull())
    {
        appendLog(QString("[%1] Không đọc được file ảnh: %2")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                      .arg(path));
        return;
    }

    // ── Tự động xoay nếu cần ──
    if (m_autoRotate && img.width() < img.height())
        img = img.transformed(QTransform().rotate(90));

    // Chuyển sang RGB888 (24-bit, không alpha) để SDK nhận
    img = img.convertToFormat(QImage::Format_RGB888);

    long width  = img.width();
    long height = img.height();

    // ── Chọn media size phù hợp với QW-410 ──
    // QW-410 hỗ trợ 4x6 (CSP_4x6=55) và half-cut 2x6x2 (CSP_4x3x2=64)
    int mediaSize = m_halfCut ? CSP_4x3x2   // Half Cut: 2 tờ 2x6
                              : CSP_4x6;    // Chuẩn: 1 tờ 4x6

    // ── Cutter mode ──
    // Half cut dùng CUT_MODE_STICKER (1), còn lại dùng STANDARD (0)
    DWORD cutterMode = m_halfCut
                           ? CUT_MODE_STICKER
                           : CUT_MODE_STANDARD;

    // ── Gửi lệnh tới SDK ──

    // 1. Bắt đầu layout trang
    long ret = StartPageLayout(m_portNum);
    if (ret != 0)
    {
        appendLog(QString("[%1] StartPageLayout thất bại: %2")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                      .arg(ret));
        return;
    }

    // 2. Chọn kích thước media
    ret = SetMediaSize(m_portNum, mediaSize);
    if (ret != 0)
    {
        appendLog(QString("[%1] SetMediaSize thất bại: %2")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                      .arg(ret));
        EndPageLayout(m_portNum);
        return;
    }

    // 3. Chế độ cắt giấy
    SetCutterMode(m_portNum, cutterMode);

    // 4. Số lượng bản in = 1 (in thử)
    SetPQTY(m_portNum, 1);

    // 5. Gửi dữ liệu ảnh
    // SendImageData nhận RGB raw bytes, vị trí (0,0), kích thước đầy đủ
    LPSTR imgData = reinterpret_cast<LPSTR>(img.bits());
    ret = SendImageData(m_portNum, imgData, 0, 0, width, height);
    if (ret != 0)
    {
        appendLog(QString("[%1] SendImageData thất bại: %2")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                      .arg(ret));
        EndPageLayout(m_portNum);
        return;
    }

    // 6. Kết thúc layout
    ret = EndPageLayout(m_portNum);
    if (ret != 0)
    {
        appendLog(QString("[%1] EndPageLayout thất bại: %2")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                      .arg(ret));
        return;
    }

    // 7. Thực hiện in
    ret = PrintImageData(m_portNum);
    if (ret == 0)
    {
        appendLog(QString("[%1] Lệnh in thử đã gửi thành công")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss")));
        // Cập nhật lại trạng thái sau khi in
        QTimer::singleShot(1000, this, &PrinterSettings::readStatusFromSdk);
    }
    else
    {
        appendLog(QString("[%1] PrintImageData thất bại: %2")
                      .arg(QDateTime::currentDateTime().toString("hh:mm:ss"))
                      .arg(ret));
    }
}

// ════════════════════════════════════════════════════════════════
//  SETTERS
// ════════════════════════════════════════════════════════════════

void PrinterSettings::setColorCorrection(bool value)
{
    if (m_colorCorrection == value) return;
    m_colorCorrection = value;
    emit colorCorrectionChanged();
}

void PrinterSettings::setAutoRotate(bool value)
{
    if (m_autoRotate == value) return;
    m_autoRotate = value;
    emit autoRotateChanged();
}

void PrinterSettings::setBorderless(bool value)
{
    if (m_borderless == value) return;
    m_borderless = value;
    emit borderlessChanged();
}

void PrinterSettings::setHalfCut(bool value)
{
    if (m_halfCut == value) return;
    m_halfCut = value;
    emit halfCutChanged();
}

// ════════════════════════════════════════════════════════════════
//  LƯU / TẢI CÀI ĐẶT
// ════════════════════════════════════════════════════════════════

void PrinterSettings::saveSettings()
{
    QSettings settings("VAS", "PhotoBooth");
    settings.beginGroup("Printer");
    settings.setValue("ColorCorrection", m_colorCorrection);
    settings.setValue("AutoRotate",      m_autoRotate);
    settings.setValue("Borderless",      m_borderless);
    settings.setValue("HalfCut",         m_halfCut);
    settings.endGroup();

    appendLog(QString("[%1] Đã lưu cài đặt")
                  .arg(QDateTime::currentDateTime().toString("hh:mm:ss")));
}

void PrinterSettings::loadSettings()
{
    QSettings settings("VAS", "PhotoBooth");
    settings.beginGroup("Printer");
    setColorCorrection(settings.value("ColorCorrection", false).toBool());
    setAutoRotate     (settings.value("AutoRotate",      false).toBool());
    setBorderless     (settings.value("Borderless",      true ).toBool());
    setHalfCut        (settings.value("HalfCut",         false).toBool());
    settings.endGroup();
}

// ════════════════════════════════════════════════════════════════
//  LOG
// ════════════════════════════════════════════════════════════════

void PrinterSettings::appendLog(const QString &msg)
{
    if (!m_printLog.isEmpty())
        m_printLog += "\n";
    m_printLog += msg;

    // Giới hạn 200 dòng
    QStringList lines = m_printLog.split('\n');
    if (lines.size() > 200)
    {
        lines = lines.mid(lines.size() - 200);
        m_printLog = lines.join('\n');
    }

    emit printLogChanged();
    qDebug() << ">>> [PRINTER]" << msg;
}
