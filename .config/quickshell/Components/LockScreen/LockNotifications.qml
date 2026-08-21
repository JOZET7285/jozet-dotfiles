import QtQuick
import Jozet.System 1.0
import ".."

Item {
    id: notifRoot

    ListModel { id: notificationModel }

    function seedNotifications() {
        notificationModel.clear();
        let list = SystemManager.notificationsList;
        for (let i = 0; i < list.length; i++) {
            let notif = list[i];
            const imgs = (notif.images && notif.images.length) ? notif.images : [];
            const acts = (notif.actions && notif.actions.length) ? notif.actions : [];
            notificationModel.append({
                "notifId": notif.id,
                "appName": notif.appName,
                "summary": notif.summary,
                "body": notif.body,
                "appIcon": notif.appIcon,
                "actionsJson": JSON.stringify(acts),
                "imagesJson": JSON.stringify(imgs)
            });
        }
    }

    Component.onCompleted: seedNotifications()

    Connections {
        target: SystemManager

        function onNotificationReceived() {
            if (SystemManager.doNotDisturb) return;

            let notif = SystemManager.latestNotification;
            const imgs = (notif.images && notif.images.length) ? notif.images : [];
            const acts = (notif.actions && notif.actions.length) ? notif.actions : [];

            notificationModel.insert(0, {
                "notifId": notif.id,
                "appName": notif.appName,
                "summary": notif.summary,
                "body": notif.body,
                "appIcon": notif.appIcon,
                "actionsJson": JSON.stringify(acts),
                "imagesJson": JSON.stringify(imgs)
            });
        }

        function onNotificationClosed(id, reason) {
            if (reason === 1) return; // expirada: se conserva en la lista

            for (let i = 0; i < notificationModel.count; i++) {
                if (notificationModel.get(i).notifId === id) {
                    notificationModel.remove(i, 1);
                    break;
                }
            }
        }
    }

    ListView {
        id: notifList
        anchors.fill: parent
        clip: true
        spacing: 8
        model: notificationModel

        delegate: NotificationCard {
            width: ListView.view ? ListView.view.width : 0
            cardColor: Theme.color_1
            radius: 10
            cardClickAction: "none"

            notifId: model.notifId
            appName: model.appName
            summary: model.summary
            body: model.body
            appIcon: model.appIcon
            actions: JSON.parse(model.actionsJson || "[]")
            imagesList: JSON.parse(model.imagesJson || "[]")

            onCloseRequested: SystemManager.closeNotification(model.notifId)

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
