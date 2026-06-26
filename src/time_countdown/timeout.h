#ifndef TIMEOUT_H
#define TIMEOUT_H

#include <QObject>
#include <QTimer>

class timeout : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int timeleft READ timeleft WRITE settimeleft NOTIFY timeleftChanged)
    Q_PROPERTY(bool countdown_running READ countdown_running WRITE setcountdown_running NOTIFY countdown_runningChanged)

public:
    explicit timeout(QObject *parent = nullptr);

    bool countdown_running() const;
    void setcountdown_running(bool newCountdown_running);

    int timeleft() const;
    Q_INVOKABLE void settimeleft(int newTimeleft);
    Q_INVOKABLE void startcount(int seconds);
    Q_INVOKABLE void stopcount();

signals:
    void countdown_runningChanged();
    void timeleftChanged();
    void countdown_finished();

private slots:
    void updatetime();

private:
    QTimer *m_timer;
    bool m_countdown_running = false;
    int m_timeleft;
};

#endif // TIMEOUT_H
