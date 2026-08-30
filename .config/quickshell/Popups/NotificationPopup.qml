import QtQuick
import Quickshell
import QtQuick.Controls
import QtQuick.Layouts
import "../Components"
import Jozet.System 1.0

BasePopupBottom {
    id: notifPopup
    customWidth: 350
    customHeight: 500
    ipcTarget: "notificationPopup-" + modelData.name

    ListModel {
        id: notificationModel
    }

    Connections {
        target: SystemManager

        function onNotificationReceived() {
            if (SystemManager.doNotDisturb) return;

            let notif = SystemManager.latestNotification;

            const imgs = (notif.images && notif.images.length) ? notif.images : [];
            const acts = (notif.actions && notif.actions.length) ? notif.actions : [];

            // Los arrays se guardan como JSON para que ListModel no los
            // convierta en sub-modelos ilegibles desde el delegate.
            notificationModel.insert(0, {
                "notifId": notif.id,
                "appName": notif.appName,
                "summary": notif.summary,
                "body": notif.body,
                "actionsJson": JSON.stringify(acts),
                "imagesJson": JSON.stringify(imgs),
                "appIcon": notif.appIcon
            });
        }

        function onNotificationClosed(id, reason) {
            if (reason === 1) return; // expirada: se conserva en el centro

            for (let i = 0; i < notificationModel.count; i++) {
                if (notificationModel.get(i).notifId === id) {
                    notificationModel.remove(i, 1);
                    break;
                }
            }
        }
    }

    popupContent: Component {
        Item {
            id: content
            width: parent.width
            height: 420

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "Notifications"
                        color: Theme.text_color
                        font.pixelSize: 15
                        font.bold: true
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        width: 70
                        height: 26
                        radius: 13
                        color: Theme.color_3
                        border {
                            width: 1
                            color: SystemManager.doNotDisturb ? Theme.accent_object : Theme.color_3
                        }
                        Behavior on border.color { ColorAnimation { duration: 250 } }

                        Text {
                            anchors.centerIn: parent
                            text: SystemManager.doNotDisturb ? "DND On" : "DND Off"
                            color: SystemManager.doNotDisturb ? Theme.accent_text : Theme.text_color
                            font.pixelSize: 11
                            font.bold: true
                            Behavior on color { ColorAnimation { duration: 250 } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SystemManager.doNotDisturb = !SystemManager.doNotDisturb
                        }
                    }

                    Rectangle {
                        width: 70
                        height: 26
                        radius: 13
                        color: Theme.color_3

                        Text {
                            anchors.centerIn: parent
                            text: "Clear"
                            color: Theme.text_color
                            font.pixelSize: 11
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: notificationModel.clear()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: Theme.color_3
                }

                ListView {
                    id: notifList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    model: notificationModel

                    delegate: NotificationCard {
                        width: notifList.width

                        notifId: model.notifId
                        appName: model.appName
                        summary: model.summary
                        body: model.body
                        appIcon: model.appIcon
                        actions: JSON.parse(model.actionsJson || "[]")
                        imagesList: JSON.parse(model.imagesJson || "[]")

                        onCloseRequested: SystemManager.closeNotification(model.notifId)

                        onActivateRequested: (key) => {
                            SystemManager.invokeNotificationAction(model.notifId, key);
                            SystemManager.closeNotification(model.notifId);
                        }

                        onActionTriggered: (key) => {
                            SystemManager.invokeNotificationAction(model.notifId, key);
                            SystemManager.closeNotification(model.notifId);
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "No notifications"
                        color: Theme.text_color_secondary
                        font.pixelSize: 13
                        font.italic: true
                        visible: notifList.count === 0
                    }
                }
            }
        }
    }
}