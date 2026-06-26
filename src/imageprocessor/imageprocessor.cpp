#include "imageprocessor.h"
#include <QBuffer>
#include <QDir>
#include <QUrl>
#include <QStandardPaths>
#include <QDateTime>
#include <QDebug>

ImageProcessor::ImageProcessor(QObject *parent)
    : QObject(parent), m_networkManager(new QNetworkAccessManager(this))
{
    connect(m_networkManager, &QNetworkAccessManager::finished, this, &ImageProcessor::onUploadFinished);
}

void ImageProcessor::generateAndUpload(QObject* slotModelObj, int framecut, const QString& bgPath, const QString& overlayPath)
{
    photoslotmodel* model = qobject_cast<photoslotmodel*>(slotModelObj);
    if (!model) {
        qWarning() << "Invalid model passed to ImageProcessor";
        return;
    }

    // Xử lý đường dẫn file (trường hợp path là URL từ QML bắt đầu bằng file://)
    QString cleanBgPath = bgPath;
    if (cleanBgPath.startsWith("qrc:/")) {
        cleanBgPath.replace("qrc:/", ":/"); // Đổi qrc:/ thành :/ cho C++ hiểu
    } else if (cleanBgPath.startsWith("file:///")) {
        cleanBgPath = QUrl(cleanBgPath).toLocalFile();
    }

    QString cleanOverlayPath = overlayPath;
    if (cleanOverlayPath.startsWith("qrc:/")) {
        cleanOverlayPath.replace("qrc:/", ":/");
    } else if (cleanOverlayPath.startsWith("file:///")) {
        cleanOverlayPath = QUrl(cleanOverlayPath).toLocalFile();
    }

    // Load background
    QImage finalImage(cleanBgPath);
    if (finalImage.isNull()) {
        // Fallback nếu không load được đường dẫn tương đối, tạo một ảnh trống
        // Theo tỷ lệ QML bạn đang dùng: khung 400x600 thu nhỏ 3 lần -> Ảnh gốc cỡ 1200x1800
        finalImage = QImage(1200, 1800, QImage::Format_ARGB32);
        finalImage.fill(Qt::white);
    }

    QPainter painter(&finalImage);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setRenderHint(QPainter::SmoothPixmapTransform);

    // Tính toán tỷ lệ dựa vào FrameRenderer.qml
    // Bên QML: w = 530/3, h = 354/3, x0 = 20, x1 = 610/3, y = 20 + index*374/3
    // Khôi phục kích thước thực (nhân 3)
    int realWidth = 530;
    int realHeight = 354;

    for (int i = 0; i < model->slotCount(); ++i) {
        QString rawPath = model->data(model->index(i), photoslotmodel::imageRole).toString();
        QString imgPath = QUrl(rawPath).toLocalFile();
        if(imgPath.isEmpty()) imgPath = rawPath;

        QImage userPhoto(imgPath);
        if (!userPhoto.isNull()) {
            int x = (i % 2 == 0) ? (20 * 3) : 610;
            int y = (20 * 3) + (i / 2) * 374;

            // Resize ảnh user crop theo aspect ratio
            QImage scaledPhoto = userPhoto.scaled(realWidth, realHeight, Qt::KeepAspectRatioByExpanding, Qt::SmoothTransformation);

            // Cắt phần thừa (crop giữa) để vừa khít kích thước
            QRect cropRect((scaledPhoto.width() - realWidth) / 2, (scaledPhoto.height() - realHeight) / 2, realWidth, realHeight);
            QImage croppedPhoto = scaledPhoto.copy(cropRect);

            painter.drawImage(x, y, croppedPhoto);
        }
    }

    // Vẽ Overlay
    QImage overlay(cleanOverlayPath);
    if (!overlay.isNull()) {
        painter.drawImage(0, 0, overlay);
    }
    painter.end();
    m_currentFinalImage = finalImage;

    // Lưu file ra máy cục bộ
    QString savePath = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation) + "/Photobooth";
    QDir().mkpath(savePath);
    QString fileName = savePath + "/Photo_" + QDateTime::currentDateTime().toString("yyyyMMdd_HHmmss") + ".jpg";

    finalImage.save(fileName, "JPG", 100);

    // Convert url cho QML sử dụng
    m_finalImagePath = "file:///" + fileName;
    emit finalImageReady();

    // CHUYỂN SANG BASE64 VÀ POST API
    QByteArray byteArray;
    QBuffer buffer(&byteArray);
    buffer.open(QIODevice::WriteOnly);
    finalImage.save(&buffer, "JPG", 85); // Nén nhẹ lại trước khi gửi
    QString base64Image = QString::fromLatin1(byteArray.toBase64());

    QNetworkRequest request(QUrl("http://localhost:5092/api/Photo"));
    //QNetworkRequest request(QUrl("http://10.0.1.159:5092/api/Photo"));
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");

    QString id = "54db5526-edfa-4595-8bdd-08debd3da32a";

    QJsonObject jsonPhoto;
    jsonPhoto["base64Image"] = base64Image;
    jsonPhoto["boothId"] = id;

    m_networkManager->post(request, QJsonDocument(jsonPhoto).toJson());
}

void ImageProcessor::onUploadFinished(QNetworkReply* reply)
{
    if (reply->error() == QNetworkReply::NoError) {
        QByteArray responseData = reply->readAll();

        // THÊM MỚI: Parse JSON để lấy Base64 QR code
        QJsonDocument jsonDoc = QJsonDocument::fromJson(responseData);
        if (!jsonDoc.isNull() && jsonDoc.isObject()) {
            QJsonObject jsonObj = jsonDoc.object();

            // LƯU Ý: Chỉnh sửa "qrCode" thành key chuẩn từ API của bạn
            if (jsonObj.contains("qrCode")) {
                QString base64String = jsonObj["qrCode"].toString();

                // Lọc bỏ chuỗi header nếu API có gửi kèm (vd: data:image/png;base64,...)
                if (base64String.contains(",")) {
                    base64String = base64String.split(",").last();
                }

                QByteArray imageData = QByteArray::fromBase64(base64String.toUtf8());
                QImage qrImage;

                if (qrImage.loadFromData(imageData)) {
                    QString savePath = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation) + "/Photobooth";
                    QDir().mkpath(savePath);
                    QString fileName = savePath + "/QR_" + QDateTime::currentDateTime().toString("yyyyMMdd_HHmmss") + ".png";

                    qrImage.save(fileName, "PNG");

                    m_qrImagePath = "file:///" + fileName;
                    emit qrImageReady();
                }
            }
        }

        emit uploadFinished(true, "Upload successful!");
    } else {
        emit uploadFinished(false, reply->errorString());
    }
    reply->deleteLater();
}

void ImageProcessor::savePrintCopy()
{
    if (m_currentFinalImage.isNull()) {
        qWarning() << "Chưa có ảnh nào được tạo để in/lưu!";
        return;
    }

    // Lấy đường dẫn chuẩn đến thư mục Pictures (thường là C:\Users\<Username>\Pictures)
    QString basePicturesPath = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation);
    QString shotsPath = basePicturesPath + "/Shots";

    // Khởi tạo thư mục nếu chưa có
    QDir dir;
    if (!dir.exists(shotsPath)) {
        dir.mkpath(shotsPath);
    }

    // Đặt tên file theo thời gian thực (tránh trùng lặp)
    QString fileName = shotsPath + "/Print_" + QDateTime::currentDateTime().toString("yyyyMMdd_HHmmss") + ".png";

    // Lưu ảnh dưới định dạng PNG
    // PNG là chuẩn nén lossless nên chất lượng giữ nguyên tỉ lệ gốc 100%
    bool success = m_currentFinalImage.save(fileName, "PNG");

    if (success) {
        qDebug() << "Đã lưu ảnh chuẩn in ấn (PNG) thành công tại:" << fileName;
        // Ghi chú: Tại đây sau này bạn có thể thêm các lệnh system call (ví dụ QProcess)
        // để đẩy file này trực tiếp ra máy in qua command line của Windows.
    } else {
        qDebug() << "Lỗi: Không thể lưu ảnh in!";
    }
}

void ImageProcessor::resetData()
{
    m_qrImagePath.clear();
    emit qrImageReady();
}
