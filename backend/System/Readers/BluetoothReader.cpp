#include "BluetoothReader.h"
#include <QDebug>
#include <QProcess>
#include <QTimer>
#include <QRegularExpression>

namespace jozet {

BluetoothReader::BluetoothReader(QObject *parent) : QObject(parent) {
    m_scanUpdateTimer = new QTimer(this);
    m_scanUpdateTimer->setInterval(5000);
    connect(m_scanUpdateTimer, &QTimer::timeout, this, &BluetoothReader::updateDevices);
}

BluetoothReader::~BluetoothReader() {
    if (m_scanUpdateTimer) {
        m_scanUpdateTimer->stop();
    }
}

void BluetoothReader::setPower(bool on) {
    QProcess::startDetached("bluetoothctl", {"power", on ? "on" : "off"});
}

void BluetoothReader::scan(bool start) {
    if (start) {
        QProcess::execute("bluetoothctl", {"scan", "off"});

        if (m_scanProcess) {
            m_scanProcess->kill();
            m_scanProcess->deleteLater();
        }
        
        m_scanProcess = new QProcess(this);
        m_scanProcess->start("bluetoothctl"); 
        
        QTimer::singleShot(200, this, [this]() {
            if (m_scanProcess && m_scanProcess->state() == QProcess::Running) {
                m_scanProcess->write("scan on\n");
            }
        });

        if (!m_scanUpdateTimer->isActive()) {
            m_scanUpdateTimer->start();
        }
        updateDevices();
    } else {
        if (m_scanProcess) {
            m_scanProcess->write("scan off\n");
            QTimer::singleShot(500, this, [this]() {
                if (m_scanProcess) {
                    m_scanProcess->kill();
                    m_scanProcess->deleteLater();
                    m_scanProcess = nullptr;
                }
            });
        }
        m_scanUpdateTimer->stop();
    }
}

void BluetoothReader::connectDevice(const QString &address) {
    QProcess *stopScanProcess = new QProcess();
    stopScanProcess->setProcessChannelMode(QProcess::MergedChannels);
    stopScanProcess->start("bluetoothctl", {"scan", "off"});
    stopScanProcess->waitForFinished(1000);
    stopScanProcess->deleteLater();
    
    QTimer::singleShot(300, this, [this, address]() {
        QProcess *connectProcess = new QProcess(this);
        connectProcess->setProcessChannelMode(QProcess::MergedChannels);
        
        connect(connectProcess, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
                this, [this, connectProcess, address](int exitCode, QProcess::ExitStatus status) {
            QString output = connectProcess->readAllStandardOutput();
            qDebug() << "Bluetooth connect result:" << output;
            
            if (status == QProcess::NormalExit && (exitCode == 0 || output.contains("Connected"))) {
                qDebug() << "Bluetooth connection successful to:" << address;
            } else {
                qDebug() << "Bluetooth connect warning:" << output;
            }
            
            QTimer::singleShot(2000, this, [this]() {
                updateDevices();
                scan(true); 
            });
            
            connectProcess->deleteLater();
        });
        
        connectProcess->start("bluetoothctl", {"connect", address});
        
        QTimer::singleShot(8000, connectProcess, [connectProcess]() {
            if (connectProcess && connectProcess->state() == QProcess::Running) {
                qDebug() << "Tiempo de conexión agotado. El dispositivo parece estar apagado. Abortando.";
                connectProcess->kill();
            }
        });
    });
}

void BluetoothReader::disconnectDevice(const QString &address) {
    QProcess::startDetached("bluetoothctl", {"disconnect", address});
}

void BluetoothReader::forgetDevice(const QString &address) {
    QProcess::startDetached("bluetoothctl", {"remove", address});
}

void BluetoothReader::updateDevices() {
    QProcess *existingProcess = this->findChild<QProcess*>("DeviceUpdater");
    if (existingProcess && existingProcess->state() != QProcess::NotRunning) {
        return; 
    }
    
    QProcess *process = new QProcess(this);
    process->setObjectName("DeviceUpdater");
    
    connect(process, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), 
            this, [this, process](int exitCode, QProcess::ExitStatus status) {
        
        QString output = QString::fromUtf8(process->readAllStandardOutput());
        
        output.remove(QRegularExpression("\x1B\\[[0-9;]*[a-zA-Z]"));
        
        QStringList lines = output.split('\n', Qt::SkipEmptyParts);
        std::vector<BtDevice> newDevices;
        
        for (const QString &line : lines) {
            QStringList parts = line.split('|');
            if (parts.size() >= 4) {
                BtDevice dev;
                dev.address = parts[0].trimmed();
                dev.connected = (parts[1].trimmed() == "1");
                dev.paired = (parts[2].trimmed() == "1");
                dev.name = parts.mid(3).join('|').trimmed();
                dev.rssi = 0;
                newDevices.push_back(dev);
            }
        }
        
        m_devices = newDevices;
        emit devicesChanged();
        process->deleteLater();
    });

    process->start("/bin/sh", { "-c", 
        "bluetoothctl devices | while read -r dev raw_mac name; do "
        "  if echo \"$dev\" | grep -q \"Device\"; then "
        "    mac=$(echo \"$raw_mac\" | tr -cd 'a-fA-F0-9:'); "
        "    info=$(bluetoothctl info \"$mac\"); "
        "    conn=$(echo \"$info\" | grep -c \"Connected: yes\"); "
        "    pair=$(echo \"$info\" | grep -c \"Paired: yes\"); "
        "    echo \"$mac|$conn|$pair|$name\"; "
        "  fi; "
        "done"
    });
}

QString BluetoothReader::cleanQString(const QString& row) {
    return row.trimmed();
}

QString BluetoothReader::getConnectedDeviceData(const QString& deviceData, const QString& key) {
    QStringList lines = deviceData.split('\n');
    QString searched = key + ":";

    for (const QString& line : lines) {
        int pos = line.indexOf(searched);
        if (pos != -1) {
            QString value = line.mid(pos + searched.length());
            return cleanQString(value);
        }
    }
    return "";
}

QString BluetoothReader::getDeviceAddress(const QString& deviceData) {
    QStringList lines = deviceData.split('\n');
    for (const QString& line : lines) {
        if (line.contains("Device ")) {
            QStringList tokens = line.split(' ', Qt::SkipEmptyParts);
            if (tokens.size() >= 2) {
                return tokens[1];
            }
        }
    }
    return "";
}

QVariantList BluetoothReader::availableDevices() const {
    QVariantList list;
    for (const auto &dev : m_devices) {
        QVariantMap map;
        map["name"] = dev.name;
        map["address"] = dev.address;
        map["connected"] = dev.connected;
        map["paired"] = dev.paired;
        map["rssi"] = dev.rssi;
        list.append(map);
    }
    return list;
}

void BluetoothReader::handleScanOutput() {
    if(!m_scanProcess) return;
    while (m_scanProcess->canReadLine()) {
        QString line = QString::fromUtf8(m_scanProcess->readLine()).trimmed();
        if (line.startsWith("Device ")) {
            QStringList parts = line.split(' ', Qt::SkipEmptyParts);
            if (parts.size() >= 3) {
                QString address = parts[1];
                QString name = parts.mid(2).join(' ');
                bool exists = false;
                for (const auto &dev : m_devices) {
                    if (dev.address == address) {
                        exists = true;
                        break;
                    }
                }
                if (!exists) {
                    BtDevice dev;
                    dev.address = address;
                    dev.name = name;
                    dev.connected = false;
                    dev.paired = false;
                    dev.rssi = 0;
                    m_devices.push_back(dev);
                    emit devicesChanged();
                }
            }
        }
    }
}

void BluetoothReader::handleBluetoothOutput() {}
void BluetoothReader::parseCurrentStatus(const QString&) {}
void BluetoothReader::onConnectTimeout() {}

}
