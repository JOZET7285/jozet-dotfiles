#include "Readers/AlarmManager.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QDateTime>
#include <QThread>
#include <QTimer>
#include <QSet>
#include <QtDBus/QDBusInterface>
#include <QtDBus/QDBusConnection>

namespace jozet {

static QString normalizeDays(const QVariant &days)
{
    if (days.isNull()) {
        return {};
    }

    if (days.typeId() == QMetaType::QVariantList || days.typeId() == QMetaType::QStringList) {
        QStringList parts;
        const QVariantList list = days.toList();
        for (const QVariant &value : list) {
            if (!value.toString().isEmpty()) {
                parts << value.toString();
            }
        }
        return parts.join(QLatin1Char(','));
    }

    return days.toString();
}

AlarmManager::AlarmManager(QObject *parent) : QObject(parent)
{
    m_filePath = QDir::homePath() + "/.local/share/jzt/config/alarms.json";
    load();

    m_timer = new QTimer(this);
    m_timer->setInterval(1000);
    connect(m_timer, &QTimer::timeout, this, &AlarmManager::checkAlarms);
    m_timer->start();
}

void AlarmManager::load()
{
    QDir().mkpath(QFileInfo(m_filePath).absolutePath());

    QFile file(m_filePath);
    if (!file.exists() || !file.open(QIODevice::ReadOnly)) {
        return;
    }

    QJsonDocument doc = QJsonDocument::fromJson(file.readAll());
    file.close();

    if (!doc.isArray()) {
        return;
    }

    m_alarms = doc.array().toVariantList();
}

void AlarmManager::save() const
{
    QThread *workerThread = QThread::create([filePath = m_filePath, alarms = m_alarms]() {
        QFile file(filePath);
        if (file.open(QIODevice::WriteOnly)) {
            QJsonDocument doc(QJsonArray::fromVariantList(alarms));
            file.write(doc.toJson(QJsonDocument::Indented));
        }
    });
    QObject::connect(workerThread, &QThread::finished, workerThread, &QObject::deleteLater);
    workerThread->start();
}

int AlarmManager::indexOfAlarm(const QVariant &id) const
{
    for (int i = 0; i < m_alarms.size(); ++i) {
        if (m_alarms[i].toMap().value("id").toString() == id.toString()) {
            return i;
        }
    }
    return -1;
}

void AlarmManager::addAlarm(const QVariant &id, const QVariant &hour, const QVariant &minute, const QVariant &days, const QVariant &repeat)
{
    if (id.toString().isEmpty()) {
        return;
    }

    QVariantMap alarm;
    alarm["id"] = id.toString();
    alarm["hour"] = hour.toInt();
    alarm["minute"] = minute.toInt();
    alarm["days"] = normalizeDays(days);
    alarm["repeat"] = repeat.toBool();
    alarm["enabled"] = true;

    m_alarms.append(alarm);
    save();
    emit alarmsChanged();
}

void AlarmManager::removeAlarm(const QVariant &id)
{
    const int index = indexOfAlarm(id);
    if (index < 0) {
        return;
    }

    m_alarms.removeAt(index);
    save();
    emit alarmsChanged();
}

void AlarmManager::toggleAlarm(const QVariant &id, const QVariant &on)
{
    const int index = indexOfAlarm(id);
    if (index < 0) {
        return;
    }

    QVariantMap alarm = m_alarms[index].toMap();
    alarm["enabled"] = on.toBool();
    m_alarms[index] = alarm;
    save();
    emit alarmsChanged();
}

void AlarmManager::editAlarm(const QVariant &id, const QVariant &hour, const QVariant &minute, const QVariant &days, const QVariant &repeat)
{
    const int index = indexOfAlarm(id);
    if (index < 0) {
        return;
    }

    QVariantMap alarm = m_alarms[index].toMap();
    alarm["hour"] = hour.toInt();
    alarm["minute"] = minute.toInt();
    alarm["days"] = normalizeDays(days);
    alarm["repeat"] = repeat.toBool();
    m_alarms[index] = alarm;
    save();
    emit alarmsChanged();
}

void AlarmManager::checkAlarms()
{
    const QTime now = QTime::currentTime();
    const int currentMinute = now.hour() * 60 + now.minute();

    if (currentMinute != m_firedMinute) {
        m_firedMinute = currentMinute;
        m_firedIds.clear();
    }

    const int dayOfWeek = QDate::currentDate().dayOfWeek(); // 1 = Monday ... 7 = Sunday

    for (const QVariant &value : m_alarms) {
        const QVariantMap alarm = value.toMap();

        if (!alarm.value("enabled").toBool()) {
            continue;
        }
        if (alarm.value("hour").toInt() != now.hour() || alarm.value("minute").toInt() != now.minute()) {
            continue;
        }

        const QString id = alarm.value("id").toString();
        if (m_firedIds.contains(id)) {
            continue;
        }

        const QString daysStr = alarm.value("days").toString();
        if (!daysStr.isEmpty()) {
            static const QStringList dayNames = {
                QStringLiteral("monday"), QStringLiteral("tuesday"), QStringLiteral("wednesday"),
                QStringLiteral("thursday"), QStringLiteral("friday"), QStringLiteral("saturday"),
                QStringLiteral("sunday")
            };
            const QString todayName = dayNames.value(dayOfWeek - 1);
            const QStringList dayList = daysStr.split(QLatin1Char(','), Qt::SkipEmptyParts);

            bool matches = false;
            for (const QString &day : dayList) {
                if (day.trimmed().compare(todayName, Qt::CaseInsensitive) == 0) {
                    matches = true;
                    break;
                }
            }
            if (!matches) {
                continue;
            }
        }

        m_firedIds.insert(id);

        if (!alarm.value("repeat").toBool()) {
            QVariantMap updated = alarm;
            updated["enabled"] = false;
            const int index = indexOfAlarm(id);
            if (index >= 0) {
                m_alarms[index] = updated;
            }
            save();
            emit alarmsChanged();
        }

        const QString hour = alarm.value("hour").toInt() < 10
                ? QStringLiteral("0%1").arg(alarm.value("hour").toInt())
                : QString::number(alarm.value("hour").toInt());
        const QString minute = alarm.value("minute").toInt() < 10
                ? QStringLiteral("0%1").arg(alarm.value("minute").toInt())
                : QString::number(alarm.value("minute").toInt());

        emit alarmTriggered(alarm);
        sendNotification(QStringLiteral("Alarm"),
                         QStringLiteral("It's %1:%2").arg(hour, minute));
    }
}

void AlarmManager::sendNotification(const QString &summary, const QString &body) const
{
    QDBusInterface iface(QStringLiteral("org.freedesktop.Notifications"),
                         QStringLiteral("/org/freedesktop/Notifications"),
                         QStringLiteral("org.freedesktop.Notifications"),
                         QDBusConnection::sessionBus());
    if (!iface.isValid()) {
        return;
    }

    iface.call(QStringLiteral("Notify"),
               QStringLiteral("jozet-alarm"),
               static_cast<uint>(0),
               QStringLiteral("alarm-clock"),
               summary,
               body,
               QStringList(),
               QVariantMap(),
               static_cast<int>(0));
}

}
