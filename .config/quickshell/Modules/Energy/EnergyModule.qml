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
    property string activeProfile: SystemManager.getSetting("energy.active_profile");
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
        color: Theme.color_2_solid
        radius: 10
        Layout.fillWidth: true
        Layout.fillHeight: true
        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10
            ColumnLayout {
                Layout.fillHeight: true
                Layout.preferredWidth: 175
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
                        if(status === "Charging") return Theme.accentText(g)
                        else if (status === "Full") return Theme.color_a_text
                        else{
                            if (capacity > 90) return Theme.color_a_text
                            if (capacity > 60) return Theme.accentText("y")
                            if (capacity > 30) return Theme.accentText("o")
                            return Theme.accentText("r")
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
                    color: Theme.accent_text
                    font.pixelSize: 11
                    Layout.fillWidth: true
                    font.bold: true
                }
            }
            ColumnLayout {
                Layout.fillHeight: true
                Layout.preferredWidth: 300
                Rectangle {
                    id: saverProfileBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: activeProfile === "saver" ? 48 : 12
                    color: activeProfile !== "saver" ? Theme.color_3 : Theme.color_4
                    radius: 4
                    border.color: activeProfile === "saver" ? Theme.accent_object : Theme.color_1
                    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.InCubic } }
                    Behavior on Layout.preferredHeight { NumberAnimation { duration: 150; easing.type: Easing.InOutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 250; easing.type: Easing.InCubic } }
                    Text {
                        anchors.centerIn: parent
                        text: "SAVER"
                        font.bold: true
                        font.pixelSize: activeProfile === "saver" ? 14 : 10
                        color: Theme.accentText("g")
                    }
                    MouseArea {
                        id: saverProfileMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            SystemManager.setSetting("energy.active_profile", "saver")
                            energyModule.activeProfile = "saver"
                        }
                    }
                }
                Rectangle {
                    id: balancedProfileBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: activeProfile === "balanced" ? 48 : 12
                    color: activeProfile !== "balanced" ? Theme.color_3 : Theme.color_4
                    radius: 4
                    border.color: activeProfile === "balanced" ? Theme.accent_object : Theme.color_1
                    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.InCubic } }
                    Behavior on Layout.preferredHeight { NumberAnimation { duration: 150; easing.type: Easing.InOutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 250; easing.type: Easing.InCubic } }
                    Text {
                        anchors.centerIn: parent
                        text: "BALANCED"
                        font.bold: true
                        font.pixelSize: activeProfile === "balanced" ? 14 : 10
                        color: Theme.accentText("y")
                    }
                    MouseArea {
                        id: balancedProfileMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            SystemManager.setSetting("energy.active_profile", "balanced")
                            energyModule.activeProfile = "balanced"
                        }
                    }
                }
                Rectangle {
                    id: performProfileBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: activeProfile === "perform" ? 48 : 12
                    color: activeProfile !== "perform" ? Theme.color_3 : Theme.color_4
                    radius: 4
                    border.color: activeProfile === "perform" ? Theme.accent_object : Theme.color_1
                    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.InCubic } }
                    Behavior on Layout.preferredHeight { NumberAnimation { duration: 150; easing.type: Easing.InOutCubic } }
                    Behavior on border.color { ColorAnimation { duration: 250; easing.type: Easing.InCubic } }
                    Text {
                        anchors.centerIn: parent
                        text: "PERFORMANCE"
                        font.bold: true
                        font.pixelSize: activeProfile === "perform" ? 14 : 10
                        color: Theme.accentText("o")
                    }
                    MouseArea {
                        id: performProfileMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            SystemManager.setSetting("energy.active_profile", "perform")
                            energyModule.activeProfile = "perform"
                        }
                    }
                }
            }
        }
    }
}