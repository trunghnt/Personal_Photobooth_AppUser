#include "vouchermanage.h"
#include <QUrlQuery>
#include <QNetworkRequest>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include <QDebug>

VoucherManage::VoucherManage(QObject *parent)
    : QObject(parent), m_networkManager(new QNetworkAccessManager(this)), m_isLoading(false)
{
}

void VoucherManage::setIsLoading(bool loading) {
    if (m_isLoading != loading) {
        m_isLoading = loading;
        emit isLoadingChanged();
    }
}

void VoucherManage::fetchVouchers(const QString &code)
{
    if (m_isLoading) return;
    setIsLoading(true);

    QString urlString = "http://localhost:5092/api/Voucher/" + code;
    //QString urlString = "http://10.0.1.159:5092/api/Voucher/" + code;

    QUrl url(urlString);
    QUrlQuery query;

    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");

    qDebug() << "Photobooth gọi API tìm Voucher với URL:" << url.toString();
    QNetworkReply *reply = m_networkManager->get(request);

    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        onReplyFinished(reply);
    });
}

void VoucherManage::onReplyFinished(QNetworkReply *reply)
{
    setIsLoading(false);
    reply->deleteLater();

    if (reply->error() != QNetworkReply::NoError) {
        emit errorOccurred(reply->errorString());
        qWarning() << "Lỗi kết nối mạng API Voucher:" << reply->errorString();
        return;
    }

    QByteArray responseData = reply->readAll();
    QJsonDocument jsonDoc = QJsonDocument::fromJson(responseData);

    if (!jsonDoc.isNull()) {
        QVariantList newList;
        QJsonArray jsonArray;

        if (jsonDoc.isArray()) {
            jsonArray = jsonDoc.array();
        } else if (jsonDoc.isObject()) {
            QJsonObject jsonObj = jsonDoc.object();

            // Tách mảng dữ liệu tùy thuộc cấu trúc bọc của Backend (data hoặc items)
            if (jsonObj.contains("data") && jsonObj["data"].isArray()) {
                jsonArray = jsonObj["data"].toArray();
            } else if (jsonObj.contains("items") && jsonObj["items"].isArray()) {
                jsonArray = jsonObj["items"].toArray();
            } else {
                // Nếu backend chỉ trả về 1 object voucher duy nhất khớp mã search
                newList.append(jsonObj.toVariantMap());
            }
        }

        // Đọc dữ liệu mảng trả về từ Backend.
        // Vấn đề số lượng: Backend đã tự động giới hạn tối đa bằng tham số `Take` bạn truyền lên.
        // Nếu số lượng thực tế ở Backend ít hơn `Take`, mảng trả về sẽ tự động chỉ chứa số lượng tối đa đang có.
        for (const QJsonValue &value : jsonArray) {
            if (value.isObject()) {
                newList.append(value.toObject().toVariantMap());
            }
        }

        m_vouchers = newList;
        emit vouchersChanged();

        if (m_vouchers.isEmpty()) {
            qDebug() << "API chạy thành công nhưng không tìm thấy voucher nào khớp.";
            emit voucherNotFound(); // Phát tín hiệu báo cho QML biết voucher nhập bị sai/không tồn tại
        } else {
            qDebug() << "Tìm thấy thành công" << m_vouchers.size() << "vouchers phù hợp.";
        }
    } else {
        // Trường hợp phản hồi trả về rỗng hoàn toàn hoặc sai định dạng JSON
        emit voucherNotFound();
    }
    qDebug() << "Tìm thấy thành công" << m_vouchers.size() << "vouchers phù hợp.";
}
