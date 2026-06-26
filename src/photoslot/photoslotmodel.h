#ifndef PHOTOSLOTMODEL_H
#define PHOTOSLOTMODEL_H

#include <QVector>
#include <QString>
#include <QAbstractListModel>

struct PhotoSlot {
    QString imagePath;
    bool photoVisible = false;
};


class photoslotmodel : public QAbstractListModel {
    Q_OBJECT

    Q_PROPERTY(bool isFull READ isFull NOTIFY isFullChanged)
    Q_PROPERTY(int slotCount READ slotCount NOTIFY slotCountChanged)

public:
    explicit photoslotmodel(QObject *parent = nullptr);

    enum Roles{
        imageRole = Qt::UserRole + 1,
        visibleRole
    };

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;

    QVariant data(const QModelIndex &index, int role) const override;

    QHash<int, QByteArray> roleNames() const override;

    int slotCount() const;

    bool isFull() const;

    Q_INVOKABLE bool isSelected(const QString &path) const;

    Q_INVOKABLE void setupSlots(int count);

    Q_INVOKABLE void addPhoto(const QString &path);

    Q_INVOKABLE void removePhoto(int index);

    Q_INVOKABLE void clearAll();

signals:
    void slotCountChanged();
    void isFullChanged();
    void selectionChanged();

private:
    QVector<PhotoSlot> m_slots;
};

#endif // PHOTOSLOTMODEL_H
