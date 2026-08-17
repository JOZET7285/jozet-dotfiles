#include "NotifyReader.h"
#include <QDebug>
#include <QDBusArgument>
#include <QImage>
#include <QBuffer>
#include <QDir>
#include <QUrl> 

namespace jozet {

NotifyReader::NotifyReader(QObject *parent) : QObject(parent)
{
    QDBusConnection session = QDBusConnection::sessionBus();
    
    if (!session.registerService("org.freedesktop.Notifications")) {
        qWarning() << "[NotifyReader] No se pudo registrar el servicio. ¿Hay otro demonio de notificaciones activo?";
    }
    
    if (!session.registerObject("/org/freedesktop/Notifications", this,
                                QDBusConnection::ExportAllSlots | QDBusConnection::ExportAllSignals)) {
        qWarning() << "[NotifyReader] No se pudo registrar el objeto D-Bus.";
    }
}

uint NotifyReader::Notify(const QString &app_name, uint replaces_id, const QString &app_icon,
                          const QString &summary, const QString &body, const QStringList &actions,
                          const QVariantMap &hints, int expire_timeout)
{
    uint id = (replaces_id == 0) ? m_nextId++ : replaces_id;

    QVariantList parsedActions;
    for (int i = 0; i < actions.size() - 1; i += 2) {
        QVariantMap actionMap;
        actionMap["key"] = actions[i];
        actionMap["label"] = actions[i + 1];
        parsedActions.append(actionMap);
    }

    QString imagePath = "";
    QString imageBase64 = "";
    int urgency = 1;

    if (hints.contains("urgency")) {
        urgency = hints["urgency"].value<uchar>();
    }

    if (hints.contains("image-path")) {
        imagePath = hints["image-path"].toString();
    } else if (hints.contains("image_path")) {
        imagePath = hints["image_path"].toString();
    }

    QVariant rawImageData;
    if (hints.contains("image-data")) {
        rawImageData = hints["image-data"];
    } else if (hints.contains("image_data")) {
        rawImageData = hints["image_data"];
    } else if (hints.contains("icon_data")) {
        rawImageData = hints["icon_data"];
    }

    if (rawImageData.isValid() && rawImageData.canConvert<QDBusArgument>()) {
        QDBusArgument arg = rawImageData.value<QDBusArgument>();
        
        int width, height, rowstride;
        bool hasAlpha;
        int bitsPerSample, channels;
        QByteArray pixelData;

        arg.beginStructure();
        arg >> width >> height >> rowstride >> hasAlpha >> bitsPerSample >> channels >> pixelData;
        arg.endStructure();

        QImage::Format format = hasAlpha ? QImage::Format_RGBA8888 : QImage::Format_RGB888;
        QImage img(reinterpret_cast<const uchar*>(pixelData.constData()), width, height, rowstride, format);
        
        if (!img.isNull()) {
            QByteArray ba;
            QBuffer buffer(&ba);
            buffer.open(QIODevice::WriteOnly);
            img.save(&buffer, "PNG");
            imageBase64 = QString("data:image/png;base64,") + ba.toBase64();
        }
    }

    QVariantMap notif;
    notif["id"] = id;
    notif["appName"] = app_name;
    notif["appIcon"] = app_icon;
    notif["summary"] = summary;
    notif["body"] = body;
    notif["expireTimeout"] = expire_timeout;
    notif["actions"] = parsedActions;

    if (imagePath.startsWith("~")) {
        imagePath.replace(0, 1, QDir::homePath());
    }
    
    notif["urgency"] = urgency;
    notif["imageData"] = imageBase64;
    notif["imagePath"] = QUrl::fromLocalFile(imagePath).toString();
    
    emit notificationReceived(notif);

    return id;
}

void NotifyReader::CloseNotification(uint id)
{
    emit notificationClosed(id, 2);
}

QStringList NotifyReader::GetCapabilities()
{
    return QStringList() << "body" << "actions" << "icon-static";
}

QString NotifyReader::GetServerInformation(QString &vendor, QString &version, QString &spec_version)
{
    vendor = "jozet";
    version = "1.0";
    spec_version = "1.2";
    return "Jozet Notification Server";
}

} // namespace jozet