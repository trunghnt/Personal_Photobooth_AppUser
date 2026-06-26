#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <timeout.h>
#include <QQmlContext>
#include <QQuickImageProvider>
#include "cameracontrol.h"
#include <QTimer>
#include <QStandardPaths>
#include <QDir>
#include "subjectframeapi.h"
#include "photoslotmodel.h"
#include "SystemSettings.h"
#include "vouchermanage.h"
#include "imageprocessor.h"
#include "PrinterSettings.h"

class CameraImageProvider : public QQuickImageProvider {
public:
    CameraImageProvider(CameraControl *c) : QQuickImageProvider(QQuickImageProvider::Pixmap), controller(c) {}
    QPixmap requestPixmap(const QString &, QSize *, const QSize &) override {
        if (controller->currentPixmap.isNull()) {
            QPixmap empty(1, 1);
            empty.fill(Qt::black);
            return empty;
        }
        return controller->currentPixmap;
    }
private:
    CameraControl *controller;
};

int main(int argc, char *argv[])
{
    qputenv("QT_IM_MODULE", QByteArray("qtvirtualkeyboard"));

    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;

    qDebug() << "========= Current Qt Version:" << qVersion() << "=========";

    QString picturesLocation = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation);
    QString boothPath = picturesLocation + "/Photobooth";

    QDir dir(boothPath);
    if (!dir.exists()) {
        dir.mkpath(".");
    }

    QString qmlPath = "file:///" + boothPath;
    engine.rootContext()->setContextProperty("backendFolderPath", qmlPath);

    timeout timeout;
    ImageProcessor imageprocessor;
    CameraControl controller;
    SystemSettings systemSettings;
    subjectframeAPI subjectframeinput;
    photoslotmodel photoSlotModel;
    VoucherManage vouchermanage;
    PrinterSettings printerSettings;


    qmlRegisterSingletonInstance("ImageProcessor", 1, 0, "ImageProcessor", &imageprocessor);
    qmlRegisterSingletonInstance("SubjectFrameInput", 1, 0, "SubjectFrameInput", &subjectframeinput);
    qmlRegisterSingletonInstance("Countdown", 1, 0, "Countdown", &timeout);
    qmlRegisterSingletonInstance("PhotoSlotModel", 1, 0, "PhotoSlotModel", &photoSlotModel);
    qmlRegisterType<SystemSettings>("SystemConst", 1, 0, "SystemSettingsLogic");

    engine.addImageProvider("live", new CameraImageProvider(&controller));
    engine.rootContext()->setContextProperty("camController", &controller);
    engine.rootContext()->setContextProperty("systemSettings", &systemSettings);
    engine.rootContext()->setContextProperty("voucherManage",&vouchermanage);
    engine.rootContext()->setContextProperty("printer",  &printerSettings);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("Photobooth", "Main");



    QTimer::singleShot(100, &controller, &CameraControl::startCamera);

    return app.exec();
}
