import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import QtQuick.Effects 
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
    property bool customMode: SystemManager.getSetting("energy.power_profiles.custom") === true
    Connections {
        target: SystemManager
        function onRiceSettingsChanged() {
            energyModule.customMode = SystemManager.getSetting("energy.power_profiles.custom") === true
        }
    }

    visible: status !== "No battery"

    Item {
        id: batteryCircle
        Layout.preferredWidth: 100
        Layout.preferredHeight: 100

        property color fillColor: {
            if (status === "Charging") return Theme.color_g;
            if (status === "Full") return Theme.color_b;
            if (capacity > 90) return Theme.color_b;
            if (capacity > 60) return Theme.color_y;
            if (capacity > 30) return Theme.color_o;
            return Theme.color_r;
        }

        Canvas {
            id: canvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                var w = canvas.width;
                var h = canvas.height;
                var centerX = w / 2;
                var centerY = h / 2;
                var radius = Math.min(w, h) / 2 - 1;

                ctx.clearRect(0, 0, w, h);

                ctx.beginPath();
                ctx.arc(centerX, centerY, radius, 0, Math.PI * 2);
                ctx.fillStyle = Theme.color_1;
                ctx.fill();

                ctx.save();
                ctx.beginPath();
                ctx.arc(centerX, centerY, radius, 0, Math.PI * 2);
                ctx.clip();

                var fillHeight = h * (capacity / 100);
                var yStart = h - fillHeight;
                ctx.fillStyle = batteryCircle.fillColor;
                ctx.fillRect(0, yStart, w, fillHeight);

                ctx.restore();

                ctx.beginPath();
                ctx.arc(centerX, centerY, radius, 0, Math.PI * 2);
                ctx.lineWidth = 2;
                ctx.strokeStyle = Theme.color_3;
                ctx.stroke();
            }
        }

        Text {
            color: Theme.text_color
            text: capacity + "%"
            font.pixelSize: 20
            font.bold: true
            anchors.centerIn: parent
            z: 1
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
                    text: "Status"
                    color: Theme.text_color
                    font.pixelSize: 13
                    font.bold: true
                    Layout.fillWidth: true
                }
                Text {
                    text: status
                    color: {
                        if(status === "Charging") return Theme.color_g_text
                        else if (status === "Full") return Theme.color_a_text
                        else{
                            if (capacity > 90) return Theme.color_a_text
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
                color: Theme.color_2 
                radius: 10
                Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad }}
                Column{
                    anchors.centerIn: parent
                    spacing: 1
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: SystemManager.powerProfile
                        font.capitalization: Font.AllUppercase
                        font.bold: true
                        font.pixelSize: 14
                        color: {
                            if(SystemManager.powerProfile === "performance"){
                                return Theme.color_o_text
                            }else if (SystemManager.powerProfile === "balanced"){
                                return Theme.color_y_text
                            }
                            return Theme.color_g_text
                        }
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: energyModule.customMode ? "manual / %1".arg("\uf013") : "click to change"
                        font.pixelSize: 10 
                        color: energyModule.customMode ? Theme.color_y_text : (changePowerProfileMa.containsMouse ? Theme.text_color : Theme.text_color_secondary)
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }
                }
                MouseArea {
                    id: changePowerProfileMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        var current = SystemManager.getSetting("energy.active_profile") || "balanced"
                        var next = current === "perform" ? "balanced"
                                 : current === "balanced" ? "saver"
                                 : "perform"
                        SystemManager.setSetting("energy.active_profile", next)
                    }
                }
            }
        }
    }
}