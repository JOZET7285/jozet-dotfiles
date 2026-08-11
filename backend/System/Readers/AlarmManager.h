#pragma once

#include <QObject>
#include <QVariantList>
#include <QVariantMap>

class QTimer;

namespace jozet {

class AlarmManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QVariantList alarmsList READ alarmsList NOTIFY alarmsChanged)

public:
    explicit AlarmManager(QObject *parent = nullptr);

    QVariantList alarmsList() const { return m_alarms; }

    Q_INVOKABLE void addAlarm(const QVariant &id, const QVariant &hour, const QVariant &minute, const QVariant &days, const QVariant &repeat);
    Q_INVOKABLE void removeAlarm(const QVariant &id);
    Q_INVOKABLE void toggleAlarm(const QVariant &id, const QVariant &on);
    Q_INVOKABLE void editAlarm(const QVariant &id, const QVariant &hour, const QVariant &minute, const QVariant &days, const QVariant &repeat);

signals:
    void alarmsChanged();
    void alarmTriggered(const QVariantMap &alarm);

private slots:
    void checkAlarms();

private:
    void load();
    void save() const;
    void sendNotification(const QString &summary, const QString &body) const;
    int indexOfAlarm(const QVariant &id) const;

    QString m_filePath;
    QVariantList m_alarms;
    QTimer *m_timer = nullptr;
    int m_firedMinute = -1;
    QSet<QString> m_firedIds;
};

}
