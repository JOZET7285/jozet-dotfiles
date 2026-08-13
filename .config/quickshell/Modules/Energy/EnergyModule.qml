import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Qt5Compat.GraphicalEffects
import "../../Components"

RowLayout {
    id: energyModule
    Layout.fillWidth: true
    Layout.fillHeight: false
    Layout.preferredHeight: 100
    spacing: 8

    property var batteryInfo: SystemManager.batteryInfo
    property int capacity: batteryInfo.percentage
    property string status: batteryInfo.status

    Item {
        id: batteryCircle
        Layout.preferredWidth: 100 * scaleFactor
        Layout.preferredHeight: 100 * scaleFactor
        Layout.fillHeight: false
        Layout.fillWidth: false

        property color fillColor: {
            if (energyModule.status === "Charging") return Theme.color_g;
            if (energyModule.status === "Full") return Theme.color_b;
            if (energyModule.capacity > 90) return Theme.color_b;
            if (energyModule.capacity > 60) return Theme.color_y;
            if (energyModule.capacity > 30) return Theme.color_o;
            return Theme.color_r;
        }

        Rectangle {
            id: bgCircle
            anchors.fill: parent
            radius: width / 2
            color: Theme.color_1
        }

        Item {
            id: fillSource
            anchors.fill: parent
            visible: false 

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: parent.height * (batteryCircle.capacity / 100)
                color: batteryCircle.fillColor

                Behavior on height { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 300; easing.type: Easing.Cubic } }
            }
        }

        Rectangle {
            id: circleMask
            anchors.fill: parent
            radius: width / 2
            visible: false
        }

        OpacityMask {
            anchors.fill: parent
            source: fillSource
            maskSource: circleMask
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.color: Theme.color_3
            border.width: 1
        }
        Text {
            color: Theme.text_color
            text: "\uf240"
            font.pixelSize: 40
            anchors.centerIn: parent
        }
    }

    Rectangle {
        color: Theme.color_1_solid
        radius: 10
        Layout.fillWidth: true
        Layout.fillHeight: true
        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 4
                Text {
                    text: "Battery"
                    color: Theme.text_color
                    font.pixelSize: 13
                    font.bold: true
                    Layout.fillWidth: true
                }
                Text {
                    text: capacity + "% - " + status
                    color: {
                        if(status === "Charging") return Theme.color_g_text
                        else if (status === "Full") return Theme.color_a_text
                        else{
                            if (capacity > 90) return Theme.text_color
                            if (capacity > 60) return Theme.color_y_text
                            if (capacity > 30) return Theme.color_o_text
                            return Theme.color_r_text
                        }
                    }
                    font.pixelSize: 11
                    Layout.fillWidth: true
                    font.bold: true
                }
                Text {
                    text: "Time remaining"
                    color: Theme.text_color
                    font.pixelSize: 13
                    font.bold: true
                    Layout.fillWidth: true
                }
                Text {
                    text: batteryInfo.timeRemaining
                    color: Theme.color_a_text
                    font.pixelSize: 11
                    Layout.fillWidth: true
                    font.bold: true
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 100
                Layout.fillHeight: true
                color: {
                    if(SystemManager.powerProfile === "performance"){
                        return changePowerProfileMa.containsMouse ? Theme.color_o : Theme.color_o_solid
                    }else if (SystemManager.powerProfile === "balanced"){
                        return changePowerProfileMa.containsMouse ? Theme.color_y : Theme.color_y_solid
                    }
                    return changePowerProfileMa.containsMouse ? Theme.color_g : Theme.color_g_solid
                }
                radius: 20
                Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad }}
                Column{
                    anchors.centerIn: parent
                    spacing: 1
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: SystemManager.powerProfile
                        font.capitalization: Font.AllUppercase
                        font.bold: true
                        font.pixelSize: 15 * scaleFactor
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "click to change"
                        font.pixelSize: 10 
                        color: Theme.dark_1
                    }
                }
                MouseArea {
                    id: changePowerProfileMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if(SystemManager.powerProfile === "performance") {
                            SystemManager.setPowerProfile("balanced");
                        } else if (SystemManager.powerProfile === "balanced") {
                            SystemManager.setPowerProfile("power-saver");
                        } else {
                            SystemManager.setPowerProfile("performance");
                        }
                    }
                }
            }
        }
    }
}