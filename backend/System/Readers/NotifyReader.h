#pragma once

#include <QObject>
#include <QVariantMap>
#include <QStringList>
#include <QtDBus/QDBusConnection>
#include <QDBusVariant>

namespace jozet {

class NotifyReader : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.freedesktop.Notifications")

public:
    explicit NotifyReader(QObject *parent = nullptr);

    void invokeAction(uint id, const QString &actionKey) {
        emit ActionInvoked(id, actionKey);
    }

    // Cierre por expiración (reason 1 según la spec); no expone CloseNotification de D-Bus.
    void expireNotification(uint id) {
        emit notificationClosed(id, 1);
    }

public slots:
    uint Notify(const QString &app_name, uint replaces_id, const QString &app_icon,
                const QString &summary, const QString &body, const QStringList &actions,
                const QVariantMap &hints, int expire_timeout);

    void CloseNotification(uint id);
    QStringList GetCapabilities();
    QString GetServerInformation(QString &vendor, QString &version, QString &spec_version);

signals:
    void ActionInvoked(uint id, const QString &action_key);
    
    void notificationReceived(const QVariantMap &notification);
    void notificationClosed(uint id, uint reason);

private:
    uint m_nextId = 1;
};

} // namespace jozet