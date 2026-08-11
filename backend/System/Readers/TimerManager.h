#pragma once

#include <QObject>
#include <QTimer>

namespace jozet {

class TimerManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool timerRunning READ isRunning NOTIFY timerChanged)
    Q_PROPERTY(qint64 timerRemainingMs READ remainingMs NOTIFY timerChanged)
    Q_PROPERTY(bool timerFinished READ isFinished NOTIFY timerChanged)

public:
    explicit TimerManager(QObject *parent = nullptr);

    bool isRunning() const { return m_running; }
    qint64 remainingMs() const;
    bool isFinished() const { return m_finished; }

    Q_INVOKABLE void timerSet(int ms);
    Q_INVOKABLE void timerStart();
    Q_INVOKABLE void timerPause();
    Q_INVOKABLE void timerToggle();
    Q_INVOKABLE void timerReset();

signals:
    void timerChanged();

private slots:
    void tick();

private:
    QTimer *m_timer = nullptr;
    bool m_running = false;
    bool m_finished = false;
    qint64 m_targetMs = 0;
    qint64 m_remainingMs = 0;
    qint64 m_endEpoch = 0;
};

}
