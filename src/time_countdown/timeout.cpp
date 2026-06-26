#include "timeout.h"

timeout::timeout(QObject *parent) : QObject(parent),m_timer(new QTimer(this)),m_timeleft(0),m_countdown_running(false) {
    connect(m_timer,&QTimer::timeout,this,&timeout::updatetime);
}

bool timeout::countdown_running() const
{
    return m_countdown_running;
}

void timeout::setcountdown_running(bool newCountdown_running)
{
    if (m_countdown_running == newCountdown_running)
        return;
    m_countdown_running = newCountdown_running;
    emit countdown_runningChanged();
}

int timeout::timeleft() const
{
    return m_timeleft;
}

void timeout::settimeleft(int newTimeleft)
{
    if (m_timeleft == newTimeleft)
        return;
    m_timeleft = newTimeleft;
    emit timeleftChanged();
}

void timeout::updatetime() {
    if(m_timeleft > 0) {
        m_timeleft--;
        emit timeleftChanged();
    } else if(m_timeleft == 0) {
        m_timer->stop();
        m_countdown_running = false;
        emit countdown_runningChanged();
        emit countdown_finished();
    }

}

void timeout::startcount(int seconds) {
    if(seconds <= 0) {
        return;
    }

    m_timeleft = seconds;
    emit timeleftChanged();

    m_timer->start(1000);
    m_countdown_running = true;
    emit countdown_runningChanged();
}

void timeout::stopcount() {
    if(!m_countdown_running) {
        return;
    }

    m_timer->stop();
    m_countdown_running = false;
    emit countdown_runningChanged();
}

