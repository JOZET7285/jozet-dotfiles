import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "../Components"
import Jozet.System 1.0

Rectangle {
    property bool activeHover: false
    property real positionX: 0.0
    property int mediaWidth: SystemManager.mediaHasPlayer ? 300 * scaleFactor : 0

    x: {
        if (activeHover){
            if (positionX + ( width / 2 ) > modelData.width - mediaWidth) {
                return modelData.width - width - mediaWidth;
            }
            else if ((positionX + modelData.x) - ( width / 2 ) < modelData.x) {
                return 0;
            }
            else return positionX - (width / 2); 
        }
        return 0;
    } 

    height: activeHover ? 30 : 15
    color: Theme.color_1_solid
    
    border {
        width: 2
        color: shinyEdge ? Theme.color_a_text : Theme.color_3
    }
    topLeftRadius: roundedCorners ? 30 : 0
    topRightRadius: roundedCorners ? 30 : 0
    radius: floatingMode && roundedCorners ? 10 : 0
    Behavior on color { ColorAnimation { duration: 250 } }
    Behavior on height { NumberAnimation { duration: 250 } }
    Behavior on radius { NumberAnimation { duration: 250 } }
    Behavior on topLeftRadius { NumberAnimation { duration: 250 } }
    Behavior on topRightRadius { NumberAnimation { duration: 250 } }
    Behavior on border.color { ColorAnimation { duration: 250 } }
    Behavior on anchors.bottomMargin { NumberAnimation { duration: 250 } }

    ListModel {
        id: notificationModel
    }

    Connections {
        target: SystemManager

        function onNotificationReceived() {
            if (SystemManager.doNotDisturb) return;

            let notif = SystemManager.latestNotification;
            notificationModel.insert(0, {
                "notifId": notif.id,
                "appName": notif.appName,
                "summary": notif.summary,
                "body": notif.body,
                "appIcon": notif.appIcon
            });
        }

        function onNotificationClosed(id) {
            for (let i = 0; i < notificationModel.count; i++) {
                if (notificationModel.get(i).notifId === id) {
                    notificationModel.remove(i, 1);
                    break;
                }
            }
        }
    }


    Process {
        id: qsIpcCmd
    }

     function openPopupButton(popup) {
        if (!Hyprland.focusedMonitor) return;
        qsIpcCmd.running = false; 
        qsIpcCmd.command = ["qs", "ipc", "call", `${popup}-${Hyprland.focusedMonitor.name}`, "toggle"];
        qsIpcCmd.running = true;
    }

    RowLayout {
        id: bottomRowLayoutId
        anchors.fill: parent
        visible: activeHover
        anchors{
            margins: 1
            leftMargin: 15 * scaleFactor
            rightMargin: 15 * scaleFactor
        }
        Button {
            id: wallpaperButton
            text: "\uf03e"
            Layout.fillWidth: true
            hoverEnabled: false
            onClicked: {
                openPopupButton('wallpaperSelector')
            }
            background: Rectangle {
                color: "transparent"
            }
            contentItem: Text {
                text: wallpaperButton.text
                color: Theme.color_a_text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
        Button {
            id: clockButton
            Layout.fillWidth: true
            hoverEnabled: false
            onClicked: {
                openPopupButton('clockPopup') 
            }
            background: Rectangle {
                color: "transparent"
            }
            contentItem: Text {
                text: "\uf017"
                color: Theme.color_a_text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
        Button {
            id: clipboardButton
            text: "\uf0ea"
            Layout.fillWidth: true
            hoverEnabled: false
            onClicked: {
                openPopupButton('clipboardPopup')
            }
            background: Rectangle {
                color: "transparent"
            }
            contentItem: Text {
                text: clipboardButton.text
                color: Theme.color_a_text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
        Button {
            id: eventsButton
            Layout.fillWidth: true
            hoverEnabled: false
            onClicked: {
                openPopupButton('eventPopup') 
            }
            background: Rectangle {
                color: "transparent"
            }
            contentItem: Text {
                text: "\uf133"
                color: Theme.color_a_text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
        Button {
            id: agendaButton
            Layout.fillWidth: true
            hoverEnabled: false
            onClicked: {
                openPopupButton('agendaPopup') 
            }
            background: Rectangle {
                color: "transparent"
            }
            contentItem: Text {
                text: "\uf02d"
                color: Theme.color_a_text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
        Button {
            id: notificationsButton
            Layout.fillWidth: true
            hoverEnabled: false
            onClicked: { 
                openPopupButton('notificationPopup') 
            }
            background: Rectangle {
                color: "transparent"
            }
            contentItem: Text {
                text: "\uf0f3"
                color: Theme.color_a_text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            
            Rectangle {
                width: 8
                height: 8
                radius: 4
                color: Theme.color_a_text                
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 4
                anchors.rightMargin: 4
                visible: notificationModel.count > 0
            }
        }
        Button {
            id: settingsButton
            Layout.fillWidth: true
            hoverEnabled: false
            onClicked: {
                openPopupButton('settings') 
            }
            background: Rectangle {
                color: "transparent"
            }
            contentItem: Text {
                text: "\uf013"
                color: Theme.color_a_text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
    
}