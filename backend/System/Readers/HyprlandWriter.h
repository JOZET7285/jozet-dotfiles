#pragma once
#include <QObject>
#include <QVariantMap>
#include <QProcess>
#include <QFile>
#include <QDir>

namespace jozet {

class SettingsReader;
class MatugenReader;

class HyprlandWriter : public QObject {
    Q_OBJECT
public:
    explicit HyprlandWriter(SettingsReader *reader, MatugenReader *matugen = nullptr, QObject *parent = nullptr);

public slots:
    void applyAll();
    void applyBorderColors();
    void applyColorScheme();
    void applySetting(const QString &key, const QVariant &value);

private:
    void applyEnvVars();
    void applyEnvVar(const QString &envName, const QString &value);
    void applyMimeDefaults(const QString &appKey, const QString &exec);
    QString accentColor() const;
    QString toHyprColor(const QString &hex, const QString &alpha = "ff") const;
    void applyCursorTheme();
    void runHyprctl(const QString &keyword, const QString &value);
    void restartHypridle();
    QString luaDataPath() const;
    void writeLuaDataFile();

    SettingsReader *m_reader;
    MatugenReader *m_matugen;
};

}
