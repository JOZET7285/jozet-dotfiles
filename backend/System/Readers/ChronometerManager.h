#pragma once

#include <QObject>
#include <QTimer>
#include <QVariantList>

namespace jozet {

class ChronometerManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool chronoRunning READ isRunning NOTIFY chronoChanged)
    Q_PROPERTY(qint64 chronoElapsedMs READ elapsedMs NOTIFY chronoChanged)
    Q_PROPERTY(QVariantList chronoLaps READ laps NOTIFY chronoLapsChanged)

public:
    explicit ChronometerManager(QObject *parent = nullptr);

    bool isRunning() const { return m_running; }
    qint64 elapsedMs() const;
    QVariantList laps() const { return m_laps; }

    Q_INVOKABLE void chronoStart();
    Q_INVOKABLE void chronoPause();
    Q_INVOKABLE void chronoToggle();
    Q_INVOKABLE void chronoReset();
    Q_INVOKABLE void chronoLap();

signals:
    void chronoChanged();
    void chronoLapsChanged();

private slots:
    void tick();

private:
    QTimer *m_timer = nullptr;
    bool m_running = false;
    qint64 m_elapsedMs = 0;
    qint64 m_startMs = 0;
    QVariantList m_laps;
};

}
