#include "NotifyReader.h"
#include <QDebug>
#include <QDBusArgument>
#include <QDBusVariant>
#include <QImage>
#include <QBuffer>
#include <QDir>
#include <QUrl> 
#include <QFileInfo>
#include <QIcon>
#include <QPixmap>
#include <QStandardPaths>
#include <QSettings>
#include <QImageReader>

namespace jozet {

static void initIconTheme() {
    static bool initialized = false;
    if (initialized) return;
    initialized = true;

    QString theme;
    const QString qtTheme = QIcon::themeName();
    if (!qtTheme.isEmpty() && qtTheme != "hicolor") {
        theme = qtTheme;
    } else {
        for (const QString &cfg : { QDir::home().filePath(".config/gtk-4.0/settings.ini"),
                                    QDir::home().filePath(".config/gtk-3.0/settings.ini") }) {
            if (!QFileInfo::exists(cfg)) continue;
            QSettings s(cfg, QSettings::IniFormat);
            const QString t = s.value("Settings/gtk-icon-theme-name").toString();
            if (!t.isEmpty()) { theme = t; break; }
        }
    }

    if (!theme.isEmpty()) {
        QIcon::setThemeName(theme);
        qDebug() << "[NotifyReader] Tema de iconos:" << theme;
    }
}
static QString iconToDataUrl(const QString &iconName) {
    if (iconName.isEmpty()) return QString();
    if (iconName.startsWith("/") || iconName.startsWith("file://") || iconName.startsWith("data:"))
        return iconName;

    QIcon icon = QIcon::fromTheme(iconName);
    if (icon.isNull()) return QString();

    QPixmap pixmap = icon.pixmap(48, 48);
    if (pixmap.isNull()) return QString();

    QByteArray ba;
    QBuffer buffer(&ba);
    buffer.open(QIODevice::WriteOnly);
    if (!pixmap.save(&buffer, "PNG")) return QString();
    return QString("data:image/png;base64,") + ba.toBase64();
}

NotifyReader::NotifyReader(QObject *parent) : QObject(parent), m_nextId(1)
{
    initIconTheme();

    QDBusConnection session = QDBusConnection::sessionBus();
    if (!session.registerService("org.freedesktop.Notifications")) {
        qWarning() << "[NotifyReader] No se pudo registrar el servicio.";
    }
    if (!session.registerObject("/org/freedesktop/Notifications", this,
                                QDBusConnection::ExportAllSlots | QDBusConnection::ExportAllSignals)) {
        qWarning() << "[NotifyReader] No se pudo registrar el objeto.";
    }
}

uint NotifyReader::Notify(const QString &app_name, uint replaces_id, const QString &app_icon,
                          const QString &summary, const QString &body, const QStringList &actions,
                          const QVariantMap &hints, int expire_timeout)
{
    uint id = (replaces_id == 0) ? m_nextId++ : replaces_id;

    QString finalIcon = app_icon;
    if (!finalIcon.isEmpty() && !QFile::exists(finalIcon) && !finalIcon.startsWith("data:")) {
        QString resolved = iconToDataUrl(finalIcon);
        if (!resolved.isEmpty()) {
            finalIcon = resolved;
        }
    }

    if (finalIcon.isEmpty() && hints.contains("desktop-entry")) {
        QVariant de = hints["desktop-entry"];
        if (de.canConvert<QDBusVariant>()) {
            de = de.value<QDBusVariant>().variant();
        }
        QString entry = de.toString();
        if (entry.endsWith(".desktop")) entry.chop(8);
        if (!entry.isEmpty()) {
            finalIcon = iconToDataUrl(entry);
        }
    }

    if (finalIcon.isEmpty() && !app_name.isEmpty()) {
        finalIcon = iconToDataUrl(app_name.toLower());
    }

    if (finalIcon.isEmpty()) {
        QVariant ip = hints.contains("image-path") ? hints["image-path"] : hints.value("image_path");
        if (ip.isValid() && ip.canConvert<QDBusVariant>()) {
            ip = ip.value<QDBusVariant>().variant();
        }
        const QString p = ip.toString();
        const bool looksLikeFile = p.startsWith("/") || p.startsWith("file://") ||
                                   p.startsWith("data:") || p.startsWith("~");
        if (!p.isEmpty() && !looksLikeFile) {
            finalIcon = iconToDataUrl(p);
        }
    }

    // Fallback 4: icono genérico
    bool usedGenericIcon = false;
    if (finalIcon.isEmpty()) {
        for (const QString &generic : { QStringLiteral("dialog-information"),
                                        QStringLiteral("application-x-executable") }) {
            finalIcon = iconToDataUrl(generic);
            if (!finalIcon.isEmpty()) {
                usedGenericIcon = true;
                break;
            }
        }
    }

    QVariantList parsedActions;
    for (int i = 0; i < actions.size() - 1; i += 2) {
        QVariantMap actionMap;
        actionMap["key"] = actions[i];
        actionMap["label"] = actions[i + 1];
        parsedActions.append(actionMap);
    }

    int urgency = 1;
    if (hints.contains("urgency")) {
        QVariant v = hints["urgency"];
        if (v.canConvert<QDBusVariant>()) {
            v = v.value<QDBusVariant>().variant();
        }
        urgency = v.value<uchar>();
    }
    
    QVariantList images;
    
    for (auto it = hints.constBegin(); it != hints.constEnd(); ++it) {
        const QString name = it.key();
        QVariant value = it.value();
    
        if (value.canConvert<QDBusVariant>()) {
            value = value.value<QDBusVariant>().variant();
        }
    
        if (name == "image-path" || name == "image_path") {
            QString path = value.toString();

            const bool isFile = path.startsWith("/") || path.startsWith("file://") || path.startsWith("~");
            if (!isFile) continue;

            if (path.startsWith("~")) {
                path.replace(0, 1, QDir::homePath());
            }
            QUrl url;
            if (path.startsWith("file://")) {
                url = QUrl(path);
            } else if (path.startsWith("/")) {
                url = QUrl::fromLocalFile(path);
            } else {
                QFileInfo fi(path);
                if (fi.isRelative()) {
                    QString absPath = QDir::current().absoluteFilePath(path);
                    if (!QFileInfo::exists(absPath)) {
                        absPath = QDir::home().absoluteFilePath(path);
                    }
                    path = absPath;
                }
                url = QUrl::fromLocalFile(path);
            }
            QVariantMap image;
            image["name"] = name;
            image["type"] = "path";
            image["source"] = url.toString();
            images.append(image);
            continue;
        }
    
        if (name == "image-data" || name == "image_data" || name == "icon_data") {
            if (value.userType() == qMetaTypeId<QDBusArgument>()) {
                const QDBusArgument arg = value.value<QDBusArgument>();
                if (arg.currentType() == QDBusArgument::StructureType) {
                    int width, height, rowstride;
                    bool hasAlpha;
                    int bitsPerSample, channels;
                    QByteArray pixelData;
                    arg.beginStructure();
                    arg >> width >> height >> rowstride >> hasAlpha
                        >> bitsPerSample >> channels >> pixelData;
                    arg.endStructure();
        
                    QImage::Format format = hasAlpha ? QImage::Format_RGBA8888 : QImage::Format_RGB888;
                    QImage img(reinterpret_cast<const uchar*>(pixelData.constData()),
                               width, height, rowstride, format);
                    if (!img.isNull()) {
                        QByteArray ba;
                        QBuffer buffer(&ba);
                        buffer.open(QIODevice::WriteOnly);
                        img.save(&buffer, "PNG");
                        QVariantMap image;
                        image["name"] = name;
                        image["type"] = "data";
                        image["source"] = QString("data:image/png;base64,") + ba.toBase64();
                        image["width"] = width;
                        image["height"] = height;
                        image["hasAlpha"] = hasAlpha;
                        images.append(image);
                    }
                }
            }
        }
    }

    if (usedGenericIcon && images.size() == 1) {
        const QVariantMap img = images.first().toMap();
        if (img.value("type") == "path") {
            const QString localFile = QUrl(img.value("source").toString()).toLocalFile();
            QImageReader reader(localFile);
            reader.setAutoTransform(false);
            const QSize sz = reader.size();
            if (sz.isValid() && sz.width() <= 128 && sz.height() <= 128
                && qAbs(sz.width() - sz.height()) <= qMax(2, qMax(sz.width(), sz.height()) / 8)) {
                finalIcon = QUrl::fromLocalFile(localFile).toString();
                images.clear();
            }
        } else if (img.value("type") == "data") {
            const int w = img.value("width").toInt();
            const int h = img.value("height").toInt();
            if (w > 0 && h > 0 && w <= 128 && h <= 128
                && qAbs(w - h) <= qMax(2, qMax(w, h) / 8)) {
                finalIcon = img.value("source").toString();
                images.clear();
            }
        }
    }

    QVariantMap notif;
    notif["id"] = id;
    notif["appName"] = app_name;
    notif["appIcon"] = finalIcon;
    notif["summary"] = summary;
    notif["body"] = body;
    notif["expireTimeout"] = expire_timeout;
    notif["actions"] = parsedActions;   
    notif["urgency"] = urgency;
    notif["images"] = images;

    qDebug() << "[NotifyReader] Notificación de" << app_name
             << "| icono:" << (finalIcon.isEmpty() ? "ninguno" : "ok")
             << "| imágenes:" << images.size();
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