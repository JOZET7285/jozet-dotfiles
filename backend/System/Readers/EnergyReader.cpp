#include "EnergyReader.h"
#include <QDir>
#include <QFile>
#include <QTextStream>
#include <QDebug>

namespace jozet {

EnergyReader::EnergyReader(QObject *parent) : QObject(parent) {
    updateBatteryStatus();
}

QString EnergyReader::findBatteryPath() const {
    QDir dir("/sys/class/power_supply/");
    QStringList entries = dir.entryList(QDir::Dirs | QDir::NoDotAndDotDot);
    for (const QString &entry : entries) {
        if (entry.startsWith("BAT")) {
            QString path = dir.absoluteFilePath(entry);
            if (QFile::exists(path + "/capacity")) {
                return path;
            }
        }
    }
    return QString();
}

QString EnergyReader::readSysFile(const QString &filePath) const {
    QFile file(filePath);
    if (file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QTextStream in(&file);
        return in.readLine().trimmed();
    }
    return QString();
}

void EnergyReader::updateBatteryStatus() {
    QString batPath = findBatteryPath();
    if (batPath.isEmpty()) {
        m_percentage = 0;
        m_status = "No battery";
        m_timeRemaining = "N/A";
        return;
    }

    bool ok;
    int cap = readSysFile(batPath + "/capacity").toInt(&ok);
    if (ok) m_percentage = cap;

    QString st = readSysFile(batPath + "/status");
    if (!st.isEmpty()) m_status = st;

    double chargeNow = readSysFile(batPath + "/charge_now").toDouble();
    double chargeFull = readSysFile(batPath + "/charge_full").toDouble();

    static double lastCharge = chargeNow;
    static qint64 lastTime = QDateTime::currentMSecsSinceEpoch();
    static double dischargeRatePerMs = 0;

    qint64 currentTime = QDateTime::currentMSecsSinceEpoch();
    qint64 elapsedMs = currentTime - lastTime;

    if (elapsedMs > 60000 && m_status == "Discharging" && chargeNow < lastCharge) {
        double chargeDiff = lastCharge - chargeNow;
        double currentRate = chargeDiff / elapsedMs; 

        if (dischargeRatePerMs == 0) {
            dischargeRatePerMs = currentRate;
        } else {
            dischargeRatePerMs = (dischargeRatePerMs * 0.7) + (currentRate * 0.3);
        }

        lastCharge = chargeNow;
        lastTime = currentTime;
    }

    if (m_status == "Discharging" && dischargeRatePerMs > 0) {
        double remainingMs = chargeNow / dischargeRatePerMs;
        double remainingMinutes = remainingMs / 60000.0;

        bool ok;
        int cap = readSysFile(batPath + "/capacity").toInt(&ok);
        if (ok) {
            static bool lowBatteryNotified = false;

            if (cap > 25) {
                lowBatteryNotified = false;
            }

            if (cap <= 20 && m_status == "Discharging" && !lowBatteryNotified) {
                lowBatteryNotified = true;
                emit lowBatteryWarning(cap);
            }

            m_percentage = cap;
        }

        int h = static_cast<int>(remainingMinutes / 60);
        int m = static_cast<int>(static_cast<int>(remainingMinutes) % 60);

        if (h >= 0 && h < 15 && m >= 0 && m < 60) {
            m_timeRemaining = QString("%1h %2m").arg(h).arg(m);
        } else {
            m_timeRemaining = "Calculating...";
        }
    } else if (m_status == "Full" || m_percentage >= 100) {
        m_timeRemaining = "Fully charged";
        dischargeRatePerMs = 0;
    } else if (m_status == "Charging") {
        m_timeRemaining = "Charging...";
        dischargeRatePerMs = 0;
    } else {
        m_timeRemaining = "Calculating...";
    }

    emit dataUpdated();
}

QVariantMap EnergyReader::batteryInfo() const {
    return {
        {"percentage", m_percentage},
        {"status", m_status},
        {"timeRemaining", m_timeRemaining}
    };
}

} // namespace jozet