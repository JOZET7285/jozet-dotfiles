#include "Readers/TimerManager.h"

#include <QDateTime>

namespace jozet {

TimerManager::TimerManager(QObject *parent) : QObject(parent)
{
    m_timer = new QTimer(this);
    m_timer->setInterval(200);
    connect(m_timer, &QTimer::timeout, this, &TimerManager::tick);
}

qint64 TimerManager::remainingMs() const
{
    if (!m_running)
        return m_remainingMs;
    const qint64 remaining = m_endEpoch - QDateTime::currentMSecsSinceEpoch();
    return remaining > 0 ? remaining : 0;
}

void TimerManager::timerSet(int ms)
{
    m_targetMs = ms > 1000 ? ms : 1000;
    m_remainingMs = m_targetMs;
    m_finished = false;
    if (m_running)
        m_endEpoch = QDateTime::currentMSecsSinceEpoch() + m_remainingMs;
    emit timerChanged();
}

void TimerManager::timerStart()
{
    if (m_targetMs <= 0)
        return;
    if (m_remainingMs <= 0)
        m_remainingMs = m_targetMs;
    m_endEpoch = QDateTime::currentMSecsSinceEpoch() + m_remainingMs;
    m_finished = false;
    m_running = true;
    m_timer->start();
    emit timerChanged();
}

void TimerManager::timerPause()
{
    if (!m_running)
        return;
    m_remainingMs = remainingMs();
    m_running = false;
    m_timer->stop();
    emit timerChanged();
}

void TimerManager::timerToggle()
{
    if (m_running)
        timerPause();
    else
        timerStart();
}

void TimerManager::timerReset()
{
    m_timer->stop();
    m_running = false;
    m_finished = false;
    m_remainingMs = m_targetMs;
    emit timerChanged();
}

void TimerManager::tick()
{
    if (!m_running)
        return;
    m_remainingMs = remainingMs();
    if (m_remainingMs <= 0) {
        m_running = false;
        m_finished = true;
        m_timer->stop();
    }
    emit timerChanged();
}

}
