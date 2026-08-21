import QtQuick
import QtQuick.Layouts
import Quickshell
import Jozet.System 1.0
import ".."

ColumnLayout {
    id: statsRoot

    property var ethernet: SystemManager.ethernetInfo
    property var wifi: SystemManager.wifiInfo

    Item { Layout.fillWidth: true; Layout.fillHeight: true }

    Repeater {
        model: [
            { "key": "RAM", "icon": "\uf233", "data": SystemManager.ramInfo.usagePercent,  "type": "%", "controls": [25, 50, 75, 100] },
            { "key": "CPU", "icon": "\uf2db", "data": SystemManager.cpuUsage, "type": "%", "controls": [25, 50, 75, 100] },
            { "key": "Temp", "icon": "\uf2c9", "data": SystemManager.maxTemp, "type": "°C", "controls": [70, 80, 90, 100] }
        ]
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 100
            ColumnLayout {
                anchors.fill: parent
                spacing: 5
                Text {
                    Layout.leftMargin: 40
                    Layout.topMargin: 20
                    text: modelData.key
                    font.pixelSize: 18
                    color: Theme.color_a_text
                    font.bold: true
                }
                RowLayout {
                    Text {
                        text: modelData.icon
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.text_color
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 10
                        color: Theme.color_3
                        radius: 5
                        Rectangle {
                            anchors {
                                top: parent.top
                                bottom: parent.bottom
                                left: parent.left
                            }
                            width: Math.min((parent.width / 100) * modelData.data, parent.width)
                            radius: 5
                            color: {
                                if (modelData.data < modelData.controls[0]) return Theme.color_a_text
                                else if (modelData.data < modelData.controls[1]) return Theme.color_y_text
                                else if (modelData.data < modelData.controls[2]) return Theme.color_o_text
                                return Theme.color_r_text
                            }
                        }
                    }
                    Text {
                        text: modelData.data + modelData.type
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.text_color
                    }
                }
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: Theme.color_4 }
            }
        }
    }

    Item {
        visible: SystemManager.batteryInfo.status !== "No battery"
        Layout.fillWidth: true
        Layout.preferredHeight: 100
        ColumnLayout {
            anchors.fill: parent
            spacing: 5
            Text {
                Layout.leftMargin: 40
                Layout.topMargin: 20
                text: "Battery"
                font.pixelSize: 18
                color: Theme.color_a_text
                font.bold: true
            }
            RowLayout {
                Text {
                    text: {
                        if (SystemManager.batteryInfo.batStatus === "Charging") return "\uf0e7"
                        else if (SystemManager.batteryInfo.batStatus === "Full") return "\uf240"
                        else {
                            if (SystemManager.batteryInfo.percentage > 80) return "\uf240"
                            if (SystemManager.batteryInfo.percentage > 60) return "\uf241"
                            if (SystemManager.batteryInfo.percentage > 40) return "\uf242"
                            if (SystemManager.batteryInfo.percentage > 20) return "\uf243"
                            return "\uf244"
                        }
                    }
                    font.pixelSize: 12
                    font.bold: true
                    color: {
                        if (SystemManager.batteryInfo.batStatus === "Charging") return Theme.color_g_text
                        else if (SystemManager.batteryInfo.batStatus === "Full") return Theme.text_color
                        else {
                            if (SystemManager.batteryInfo.percentage > 90) return Theme.text_color
                            if (SystemManager.batteryInfo.percentage > 60) return Theme.color_y_text
                            if (SystemManager.batteryInfo.percentage > 30) return Theme.color_o_text
                            return Theme.color_r_text
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 10
                    color: Theme.color_3
                    radius: 5
                    Rectangle {
                        anchors {
                            top: parent.top
                            bottom: parent.bottom
                            left: parent.left
                        }
                        width: (parent.width / 100) * SystemManager.batteryInfo.percentage
                        radius: 5
                        color: {
                            if (SystemManager.batteryInfo.percentage > 90) return Theme.color_a_text
                            else if (SystemManager.batteryInfo.percentage > 60) return Theme.color_y_text
                            else if (SystemManager.batteryInfo.percentage > 30) return Theme.color_o_text
                            return Theme.color_r_text
                        }
                    }
                }
                Text {
                    text: SystemManager.batteryInfo.percentage + "%"
                    font.pixelSize: 12
                    font.bold: true
                    color: Theme.text_color
                }
            }
            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: Theme.color_4 }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 100
        ColumnLayout {
            anchors.fill: parent
            spacing: 5
            Text {
                Layout.leftMargin: 40
                Layout.topMargin: 20
                text: "Network"
                font.pixelSize: 18
                color: Theme.color_a_text
                font.bold: true
            }
            RowLayout {
                Text {
                    text: "\uf0e8"
                    color: Theme.color_a_text
                    font.pixelSize: 18
                }
                Text {
                    text: statsRoot.ethernet.status == "up" ? statsRoot.ethernet.name : "Disconnected"
                    color: statsRoot.ethernet.status == "down" ? Theme.color_o : Theme.text_color
                    font.bold: true
                    font.pixelSize: 15
                }
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Rectangle {
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 2
                        color: Theme.color_3
                    }
                }
                Text {
                    text: "\uf1eb"
                    color: Theme.color_a_text
                    font.pixelSize: 18
                }
                Text {
                    text: statsRoot.wifi.status == "up" ? statsRoot.wifi.name : "No connection"
                    color: statsRoot.wifi.status == "down" ? Theme.color_o : Theme.text_color
                    font.bold: true
                    font.pixelSize: 15
                }
            }
            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: Theme.color_4 }
        }
    }

    Item { Layout.fillWidth: true; Layout.fillHeight: true }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 50
        RowLayout {
            anchors.fill: parent
            spacing: 10
            Repeater {
                model: [
                    { label: "Power Off", icon: "\uf011", executable: "/usr/bin/systemctl", args: ["poweroff"], color: "#fca5a5" },
                    { label: "Reboot", icon: "\uf021", executable: "/usr/bin/systemctl", args: ["reboot"], color: "#fde68a" },
                    { label: "Suspend", icon: "\uf186", executable: "/usr/bin/systemctl", args: ["suspend"], color: "#93c5fd" },
                    { label: "Log Out", icon: "\uf2f5", executable: "/usr/bin/hyprctl", args: ["dispatch", "hl.dsp.exit()"], color: "#c4b5fd" }
                ]
                Rectangle {
                    id: buttonEnergyOp
                    Layout.fillWidth: true
                    Layout.preferredHeight: 45
                    color: Theme.color_1
                    radius: 10

                    Rectangle {
                        color: modelData.color
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: mouseArea.pressed ? parent.width : 10
                        opacity: holdEnergyTimer.running ? 1 : 0
                        topRightRadius: 5
                        bottomRightRadius: 5
                        topLeftRadius: mouseArea.pressed ? 5 : 0
                        bottomLeftRadius: mouseArea.pressed ? 5 : 0
                        Behavior on radius { NumberAnimation { duration: 1500; easing.type: Easing.InOutQuad } }
                        Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.InOutSine } }
                        Behavior on width { NumberAnimation { duration: 1500; easing.type: Easing.InOutQuad } }
                    }
                    Timer {
                        id: holdEnergyTimer
                        interval: 1500
                        onTriggered: {
                            if (mouseArea.pressed) {
                                if (modelData.label === "Suspend")
                                    SystemManager.lockSession()
                                Quickshell.execDetached([
                                    modelData.executable,
                                    ...modelData.args
                                ])
                            }
                        }
                    }
                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent

                        onPressed: {
                            holdEnergyTimer.start()
                        }
                        onReleased: {
                            holdEnergyTimer.stop()
                        }
                    }
                    ColumnLayout {
                        anchors.centerIn: parent
                        anchors.leftMargin: 15
                        spacing: 5

                        Text {
                            text: modelData.icon
                            font.family: Theme.iconFont
                            color: mouseArea.pressed ? Theme.dark_1_solid : Theme.text_color
                            Layout.alignment: Qt.AlignHCenter

                            Behavior on color { ColorAnimation { duration: 1500; easing.type: Easing.InOutQuad } }
                        }

                        Text {
                            text: modelData.label
                            font.pixelSize: 13
                            color: mouseArea.pressed ? Theme.dark_1_solid : Theme.text_color
                            Layout.alignment: Qt.AlignVCenter

                            Behavior on color { ColorAnimation { duration: 1500; easing.type: Easing.InOutQuad } }
                            Behavior on opacity { ColorAnimation { duration: 1500; easing.type: Easing.InOutQuad } }
                        }
                    }
                }
            }
        }
    }
}
