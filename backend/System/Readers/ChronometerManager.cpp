#include "Readers/ChronometerManager.h"

#include <QDateTime>

namespace jozet {

ChronometerManager::ChronometerManager(QObject *parent) : QObject(parent)
{
    m_timer = new QTimer(this);
    m_timer->setInterval(50);
    connect(m_timer, &QTimer::timeout, this, &ChronometerManager::tick);
}

qint64 ChronometerManager::elapsedMs() const
{
    if (!m_running)
        return m_elapsedMs;
    return m_elapsedMs + (QDateTime::currentMSecsSinceEpoch() - m_startMs);
}

void ChronometerManager::chronoStart()
{
    if (m_running)
        return;
    m_startMs = QDateTime::currentMSecsSinceEpoch();
    m_running = true;
    m_timer->start();
    emit chronoChanged();
}

void ChronometerManager::chronoPause()
{
    if (!m_running)
        return;
    m_elapsedMs = elapsedMs();
    m_running = false;
    m_timer->stop();
    emit chronoChanged();
}

void ChronometerManager::chronoToggle()
{
    if (m_running)
        chronoPause();
    else
        chronoStart();
}

void ChronometerManager::chronoReset()
{
    m_timer->stop();
    m_running = false;
    m_elapsedMs = 0;
    m_laps.clear();
    emit chronoChanged();
    emit chronoLapsChanged();
}

void ChronometerManager::chronoLap()
{
    if (!m_running)
        return;
    m_laps.append(elapsedMs());
    emit chronoLapsChanged();
}

void ChronometerManager::tick()
{
    emit chronoChanged();
}

}
