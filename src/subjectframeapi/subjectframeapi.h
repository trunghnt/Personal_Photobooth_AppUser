#ifndef SUBJECTFRAMEAPI_H
#define SUBJECTFRAMEAPI_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QVariantList>
#include <QVariantMap>

class subjectframeAPI : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList subjectframeData READ subjectframeData NOTIFY subjectframeDataChanged FINAL)
    Q_PROPERTY(int frame4cut READ frame4cut NOTIFY frameCountChanged FINAL)
    Q_PROPERTY(int frame8cut READ frame8cut NOTIFY frameCountChanged FINAL)
    Q_PROPERTY(int framemulticut READ framemulticut NOTIFY frameCountChanged FINAL)


public:
    explicit subjectframeAPI(QObject *parent = nullptr) : QObject(parent) {
        m_subjectframe_manager = new QNetworkAccessManager(this);
    }

    Q_INVOKABLE void fetchFrameSubject(QString urlString) {
        QNetworkRequest request((QUrl(urlString)));
        QNetworkReply *reply = m_subjectframe_manager->get(request);

        connect(reply, &QNetworkReply::finished, this, [this, reply]() {
            parseData(reply);
        });
    }

    QVariantList subjectframeData() const {return m_subjectframeData;}

    int frame4cut() const {return m_count4;}
    int frame8cut() const {return m_count8;}
    int framemulticut() const {return m_countmulti;}

signals:
    void subjectframeDataChanged();
    void framedataCountChanged();
    void frameCountChanged();

private:
    int m_count4 = 0;
    int m_count8 = 0;
    int m_countmulti = 0;
    QNetworkAccessManager *m_subjectframe_manager;
    QVariantList m_subjectframeData;
    int m_framedataCount;
    void setframedataCount();

    void parseData(QNetworkReply *reply);
};

#endif // SUBJECTFRAMEAPI_H
