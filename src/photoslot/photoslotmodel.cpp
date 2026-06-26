#include "photoslotmodel.h"

photoslotmodel::photoslotmodel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int photoslotmodel::rowCount(const QModelIndex &parent) const
{
    Q_UNUSED(parent)

    return m_slots.size();
}

QVariant photoslotmodel::data(const QModelIndex &index, int role) const
{
    if(!index.isValid())
        return QVariant();

    const PhotoSlot &slot = m_slots[index.row()];

    switch(role)
    {
    case imageRole:
        return slot.imagePath;

    case visibleRole:
        return slot.photoVisible;
    }

    return QVariant();
}

QHash<int, QByteArray> photoslotmodel::roleNames() const
{
    return {
        {imageRole, "imagePath"},
        {visibleRole, "visibleRole"}
    };
}

int photoslotmodel::slotCount() const
{
    return m_slots.size();
}

bool photoslotmodel::isFull() const
{
    if (m_slots.isEmpty()) return false;
    for (const auto& slot : m_slots) {
        if (!slot.photoVisible) return false;
    }
    return true;
}

bool photoslotmodel::isSelected(const QString &path) const
{
    for (const auto& slot : m_slots) {
        if (slot.photoVisible && slot.imagePath == path) {
            return true;
        }
    }
    return false;
}

void photoslotmodel::setupSlots(int count)
{
    beginResetModel();

    m_slots.clear();

    for(int i = 0; i < count; i++)
    {
        PhotoSlot slot;

        slot.imagePath = "";
        slot.photoVisible = false;

        m_slots.append(slot);
    }

    endResetModel();

    emit slotCountChanged();
    emit isFullChanged();
    emit selectionChanged();
}

void photoslotmodel::addPhoto(const QString &path)
{
    for(int i = 0; i < m_slots.size(); i++)
    {
        if(!m_slots[i].photoVisible)
        {
            m_slots[i].imagePath = path;
            m_slots[i].photoVisible = true;

            emit dataChanged(index(i), index(i));
            emit isFullChanged();
            emit selectionChanged();
            return;
        }
    }
}

void photoslotmodel::removePhoto(int indexValue)
{
    if(indexValue < 0 || indexValue >= m_slots.size())
        return;

    m_slots[indexValue].imagePath = "";
    m_slots[indexValue].photoVisible = false;

    emit dataChanged(index(indexValue), index(indexValue));
    emit isFullChanged();
    emit selectionChanged();
}

void photoslotmodel::clearAll()
{
    for(int i = 0; i < m_slots.size(); i++)
    {
        m_slots[i].imagePath = "";
        m_slots[i].photoVisible = false;

        emit dataChanged(index(i), index(i));
        emit isFullChanged();
        emit selectionChanged();
    }
}
