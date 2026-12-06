#include "Readers/HyprlandWriter.h"
#include "Readers/SettingsReader.h"
#include "Readers/MatugenReader.h"
#include <QDebug>
#include <QProcess>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QStandardPaths>
#include <QTextStream>
#include <QStringList>

namespace jozet {

static QString escapeLua(const QString &s) {
    QString out = s;
    return out.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n");
}

static const QHash<QString, QString> SETTING_MAP = {
    {"theme.hyprland.gaps_in", "general:gaps_in"},
    {"theme.hyprland.gaps_out", "general:gaps_out"},
    {"theme.hyprland.border_radius", "decoration:rounding"},
    {"theme.hyprland.border_size", "general:border_size"},
    {"system.keyboard_layout", "input:kb_layout"},
    {"theme.cursor.speed", "input:sensitivity"},
    {"theme.wallpaper_path", "general:wallpaper"}
};

static const QHash<QString, QString> APP_ENV_MAP = {
    {"browser",       "BROWSER"},
    {"file_manager",  "FILEMANAGER"},
    {"music_player",  "MUSICPLAYER"},
    {"terminal",      "TERMINAL"},
    {"editor",        "EDITOR"},
    {"video_player",  "VIDEOPLAYER"},
    {"document_viewer", "DOCUMENTVIEWER"},
    {"image_viewer",  "IMAGEVIEWER"},
};

static const QHash<QString, QStringList> MIME_APP_MAP = {
    {"image_viewer", {
        "image/png", "image/jpeg", "image/gif", "image/webp",
        "image/bmp", "image/tiff", "image/avif", "image/svg+xml",
        "image/x-pcx", "image/x-tga", "image/x-ico"
    }},
    {"document_viewer", {
        "application/pdf", "application/x-pdf", "application/epub+zip",
        "application/postscript", "image/vnd.djvu"
    }},
};

void HyprlandWriter::applyEnvVar(const QString &envName, const QString &value)
{
    if (envName.isEmpty() || value.isEmpty())
        return;

    qputenv(envName.toUtf8().constData(), value.toUtf8());

    QProcess proc;
    proc.start("systemctl", {"--user", "set-environment",
                              QString("%1=%2").arg(envName, value)});
    proc.waitForFinished(3000);
}

static QString execBinary(const QString &exec) {
    QString c = exec.simplified();
    int sp = c.indexOf(' ');
    QString bin = (sp > 0) ? c.left(sp) : c;
    bin = QFileInfo(bin).fileName().toLower();
    return bin;
}

static QString findDesktopForExec(const QString &exec) {
    const QString target = execBinary(exec);
    if (target.isEmpty())
        return "";

    const QStringList dirs = QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation);
    for (const QString &dir : dirs) {
        QDir d(dir);
        const QFileInfoList files = d.entryInfoList({"*.desktop"}, QDir::Files);
        for (const QFileInfo &fi : files) {
            QFile f(fi.absoluteFilePath());
            if (!f.open(QIODevice::ReadOnly | QIODevice::Text))
                continue;
            QTextStream in(&f);
            QString line;
            while (in.readLineInto(&line)) {
                if (line.startsWith("Exec=")) {
                    QString fileExec = line.mid(5);
                    if (execBinary(fileExec) == target) {
                        f.close();
                        return fi.fileName();
                    }
                    break;
                }
            }
            f.close();
        }
    }
    return "";
}

void HyprlandWriter::applyMimeDefaults(const QString &appKey, const QString &exec) {
    const QStringList mimes = MIME_APP_MAP.value(appKey);
    if (mimes.isEmpty())
        return;

    QString desktopId = findDesktopForExec(exec);
    if (desktopId.isEmpty())
        return;

    QStringList args;
    args << "default";
    for (const QString &raw : mimes) {
        QString mime = raw;
        args << mime;
    }
    args << desktopId;
    QProcess proc;
    proc.start("xdg-mime", args);
    proc.waitForFinished(5000);
}


void HyprlandWriter::applyEnvVars()
{
    auto s = m_reader->settings();
    auto apps = s.value("system").toMap().value("apps").toMap();

    for (auto it = apps.constBegin(); it != apps.constEnd(); ++it) {
        if (!APP_ENV_MAP.contains(it.key()))
            continue;

        QVariantMap entry = it.value().toMap();
        QString execValue = entry.value("exec").toString().trimmed();

        QString envName = APP_ENV_MAP.value(it.key());
        applyEnvVar(envName, execValue);
    }
}

HyprlandWriter::HyprlandWriter(SettingsReader *reader, MatugenReader *matugen, QObject *parent)
    : QObject(parent), m_reader(reader), m_matugen(matugen) {
    applyAll();
    connect(m_reader, &SettingsReader::settingChanged, this, [this](const QString &key, const QVariant &value) {
        applySetting(key, value);
    });
}

void HyprlandWriter::applyAll() {
    auto s = m_reader->settings();

    auto theme = s.value("theme").toMap();
    auto hyprland = theme.value("hyprland").toMap();
    auto cursor = theme.value("cursor").toMap();
    auto system = s.value("system").toMap();
    auto apps = system.value("apps").toMap();

    for (auto it = MIME_APP_MAP.constBegin(); it != MIME_APP_MAP.constEnd(); ++it) {
        QVariantMap entry = apps.value(it.key()).toMap();
        applyMimeDefaults(it.key(), entry.value("exec").toString());
    }

    double speed = cursor.value("speed", 1.0).toDouble();
    if (speed <= 0.0)
        speed = 1.0;

    QString lua = QString("hl.config({general={gaps_in=%1,gaps_out=%2,border_size=%3},decoration={rounding=%4},input={kb_layout=\"%5\",sensitivity=%6}})")
        .arg(hyprland.value("gaps_in", 5).toInt())
        .arg(hyprland.value("gaps_out", 10).toInt())
        .arg(hyprland.value("border_size", 2).toInt())
        .arg(hyprland.value("border_radius", 8).toInt())
        .arg(escapeLua(system.value("keyboard_layout", "latam").toString()))
        .arg(speed);

    QProcess proc;
    proc.start("hyprctl", {"eval", lua});
    proc.waitForFinished(3000);

    applyCursorTheme();
    applyBorderColors();
    applyEnvVars();
    writeLuaDataFile();
    restartHypridle();
}

void HyprlandWriter::applyCursorTheme()
{
    auto cursor = m_reader->settings().value("theme").toMap().value("cursor").toMap();

    QString theme = cursor.value("theme").toString().trimmed();
    if (theme.isEmpty())
        return;

    int size = cursor.value("size", 24).toInt();
    if (size < 4)
        size = 4;
    if (size > 128)
        size = 128;

    QProcess proc;
    proc.start("hyprctl", {"setcursor", theme, QString::number(size)});
    proc.waitForFinished(3000);
}

QString HyprlandWriter::accentColor() const
{
    return m_matugen ? m_matugen->colors().value("accent").toString() : QString();
}

QString HyprlandWriter::toHyprColor(const QString &hex, const QString &alpha) const
{
    QString c = hex.trimmed();
    if (c.startsWith('#'))
        c = c.mid(1);
    return "0x" + alpha + c;
}

void HyprlandWriter::applyBorderColors()
{
    QString accent = accentColor();
    if (accent.isEmpty())
        return;

    QString active = toHyprColor(accent);
    QString inactive = toHyprColor(accent, "40");

    QString lua = QString("hl.config({general={[\"col.active_border\"]=\"%1\",[\"col.inactive_border\"]=\"%2\"}})")
        .arg(active, inactive);

    QProcess proc;
    proc.start("hyprctl", {"eval", lua});
    proc.waitForFinished(3000);
}

void HyprlandWriter::applyColorScheme()
{
    applyBorderColors();
    writeLuaDataFile();
}

void HyprlandWriter::applySetting(const QString &key, const QVariant &value) {
    if (key == "theme.cursor.theme" || key == "theme.cursor.size") {
        applyCursorTheme();
    }

    if (key.startsWith("system.apps.")) {
        QString appKey = key.section('.', 2);
        if (APP_ENV_MAP.contains(appKey)) {
            QVariantMap entry = value.toMap();
            QString execValue = entry.value("exec").toString().trimmed();
            applyEnvVar(APP_ENV_MAP.value(appKey), execValue);
        }
        if (MIME_APP_MAP.contains(appKey)) {
            QVariantMap entry = value.toMap();
            applyMimeDefaults(appKey, entry.value("exec").toString().trimmed());
        }
    }

    if (SETTING_MAP.contains(key)) {
        QString kw = SETTING_MAP[key];
        QStringList parts = kw.split(':');
        if (parts.size() == 2) {
            QString valStr = value.toString();
            if (value.typeId() == QMetaType::QString || value.typeId() == QMetaType::QByteArray)
                valStr = "\"" + escapeLua(valStr) + "\"";
            QString lua = QString("hl.config({%1={%2=%3}})")
                .arg(parts[0], parts[1], valStr);
            QProcess proc;
            proc.start("hyprctl", {"eval", lua});
            proc.waitForFinished(3000);
        }
    }

    if (key == "energy.active_profile") {
        restartHypridle();
    }

    writeLuaDataFile();
}

void HyprlandWriter::restartHypridle() {
    auto s = m_reader->settings();
    auto energy = s.value("energy").toMap();
    auto profiles = energy.value("profiles").toMap();
    auto activeKey = energy.value("active_profile", "balanced").toString();
    auto profile = profiles.value(activeKey).toMap();

    int screenSec = profile.value("screen_timeout_min", 5).toInt() * 60;
    int suspendSec = profile.value("suspend_timeout_min", 15).toInt() * 60;

    QString hypridlePath = QDir::homePath() + "/.config/hypr/hypridle.conf";
    QFile file(hypridlePath);
    if (file.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        QTextStream out(&file);
        out << "general {\n";
        out << "    lock_cmd = qs ipc call session lock\n";
        out << "    before_sleep_cmd = qs ipc call session lock\n";
        out << "    after_sleep_cmd = hyprctl dispatch dpms on\n";
        out << "}\n\n";
        out << "listener {\n";
        out << "    timeout = " << screenSec << "\n";
        out << "    on-timeout = qs ipc call session lock\n";
        out << "}\n\n";
        out << "listener {\n";
        out << "    timeout = " << suspendSec << "\n";
        out << "    on-timeout = systemctl suspend\n";
        out << "}\n";
        file.close();
    }

    QProcess::execute("killall", {"hypridle"});
    QProcess::startDetached("hypridle");
}

QString HyprlandWriter::luaDataPath() const {
    return QDir::homePath() + "/.local/share/jzt/config/datos.lua";
}

void HyprlandWriter::writeLuaDataFile() {
    auto s = m_reader->settings();
    auto theme = s.value("theme").toMap();
    auto hyprland = theme.value("hyprland").toMap();
    auto cursor = theme.value("cursor").toMap();
    auto system = s.value("system").toMap();
    auto apps = system.value("apps").toMap();

    double speed = cursor.value("speed", 1.0).toDouble();
    if (speed <= 0.0)
        speed = 1.0;

    QString accent = accentColor();
    QString active = toHyprColor(accent);
    QString inactive = toHyprColor(accent, "40");
    QString activeLine, inactiveLine;
    if (!accent.isEmpty()) {
        activeLine = QString("    active_border = \"%1\",\n").arg(active);
        inactiveLine = QString("    inactive_border = \"%1\",\n").arg(inactive);
    }

    QFile file(luaDataPath());
    if (file.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        QTextStream out(&file);
        out << "-- Generado por HyprlandWriter\n";
        out << "return {\n";
        out << "    gaps_in = " << hyprland.value("gaps_in", 5).toInt() << ",\n";
        out << "    gaps_out = " << hyprland.value("gaps_out", 10).toInt() << ",\n";
        out << "    border_radius = " << hyprland.value("border_radius", 8).toInt() << ",\n";
        out << "    border_size = " << hyprland.value("border_size", 2).toInt() << ",\n";
        out << activeLine;
        out << inactiveLine;
        out << "    kb_layout = \"" << system.value("keyboard_layout", "latam").toString() << "\",\n";
        out << "    cursor_theme = \"" << cursor.value("theme", "").toString() << "\",\n";
        out << "    cursor_size = " << cursor.value("size", 24).toInt() << ",\n";
        out << "    cursor_speed = " << speed << ",\n";
        out << "    wallpapers = { \"" << escapeLua(theme.value("wallpaper_path").toString()) << "\" },\n";
        out << "    apps = {\n";
        for (auto it = APP_ENV_MAP.constBegin(); it != APP_ENV_MAP.constEnd(); ++it) {
            QVariantMap entry = apps.value(it.key()).toMap();
            QString execVal = entry.value("exec").toString();
            QString wmClassVal = entry.value("wm_class").toString();
            out << "        " << it.key() << " = {\n";
            out << "            exec = \"" << escapeLua(execVal) << "\",\n";
            out << "            wm_class = \"" << escapeLua(wmClassVal) << "\",\n";
            out << "        },\n";
        }
        out << "    },\n";
        out << "}\n";
        file.close();
    }
}

}