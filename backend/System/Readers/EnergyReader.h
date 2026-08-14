#pragma once

#include <QString>
#include <QVariantMap>
#include <QObject>

namespace jozet {

class EnergyReader : public QObject {
    Q_OBJECT
public:
    explicit EnergyReader(QObject *parent = nullptr);

    Q_INVOKABLE QVariantMap batteryInfo() const;
    void updateBatteryStatus();

signals:
    void dataUpdated();
    void lowBatteryWarning(int percentage);

private:
    QString findBatteryPath() const;
    QString readSysFile(const QString &filePath) const;

    int m_percentage = 0;
    QString m_status = "Unknown";
    QString m_timeRemaining = "Calculating...";
};

} // namespace jozet