#ifndef IMAGEPROCESSOR_H
#define IMAGEPROCESSOR_H

#include <QObject>
#include <QString>
#include <QImage>
#include <QPainter>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QJsonObject>
#include <QJsonDocument>
#include "photoslotmodel.h"

class ImageProcessor : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString finalImagePath READ finalImagePath NOTIFY finalImageReady)

    Q_PROPERTY(QString qrImagePath READ qrImagePath NOTIFY qrImageReady)

public:
    explicit ImageProcessor(QObject *parent = nullptr);

    // Truyền QObject model từ QML xuống để lấy mảng ảnh
    Q_INVOKABLE void generateAndUpload(QObject* slotModelObj, int framecut, const QString& bgPath, const QString& overlayPath);

    Q_INVOKABLE void resetData();
    Q_INVOKABLE void savePrintCopy();
    QString finalImagePath() const { return m_finalImagePath; }
    QString qrImagePath() const { return m_qrImagePath; }

signals:
    void finalImageReady();
    void uploadFinished(bool success, QString message);
    void qrImageReady();

private slots:
    void onUploadFinished(QNetworkReply* reply);

private:
    QString m_finalImagePath;
    QString m_qrImagePath;
    QNetworkAccessManager* m_networkManager;
    QImage m_currentFinalImage;
};

#endif // IMAGEPROCESSOR_H
