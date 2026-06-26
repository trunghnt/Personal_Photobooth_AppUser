#ifndef VOUCHERMANAGE_H
#define VOUCHERMANAGE_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QVariantList>

class VoucherManage : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList vouchers READ vouchers NOTIFY vouchersChanged)
    Q_PROPERTY(bool isLoading READ isLoading NOTIFY isLoadingChanged)

public:
    explicit VoucherManage(QObject *parent = nullptr);

    QVariantList vouchers() const { return m_vouchers; }
    bool isLoading() const { return m_isLoading; }

    // Chỉ giữ lại đúng 3 tham số theo yêu cầu logic mới
    Q_INVOKABLE void fetchVouchers(const QString &code);

signals:
    void vouchersChanged();
    void isLoadingChanged();
    void errorOccurred(const QString &errorMsg);
    void voucherNotFound();

private slots:
    void onReplyFinished(QNetworkReply *reply);

private:
    QNetworkAccessManager *m_networkManager;
    QVariantList m_vouchers;
    bool m_isLoading;

    void setIsLoading(bool loading);
};

#endif // VOUCHERMANAGE_H
