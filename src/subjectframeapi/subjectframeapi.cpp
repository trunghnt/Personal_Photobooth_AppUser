#include "subjectframeapi.h"

void subjectframeAPI::parseData(QNetworkReply *reply) {
    if(reply -> error() == QNetworkReply::NoError) {
        QByteArray respone = reply->readAll();
        QJsonDocument doc = QJsonDocument::fromJson(respone);
        QJsonArray array = doc.array();

        m_subjectframeData.clear();

        m_count4 = 0;
        m_count8 = 0;
        m_countmulti = 0;

        for(const QJsonValue &value : array) {
            QJsonObject obj = value.toObject();
            int type = obj["framecut"].toInt();
            qDebug() << "Parsed Type:" << type;

            QVariantMap item;
            item.insert("name", obj["name"].toString());
            item.insert("image", obj["image"].toString());
            item.insert("framecut", obj["framecut"].toInt());

            m_subjectframeData.append(item);
            switch(type) {
            case 4: m_count4++; qDebug() << "Count4 increased to:" << m_count4; break;
            case 8: m_count8++; break;
            case 9: m_countmulti++; break;
            default: break;
            }
        }
        emit frameCountChanged();
        emit subjectframeDataChanged();
        }
    reply->deleteLater();
}
