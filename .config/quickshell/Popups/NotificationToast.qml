import QtQuick
import Quickshell
import Jozet.System 1.0
import "../Components"

Item {
    id: toastRoot

    property int toastWidth: 340
    property int toastDisplayTime: 5000
    property int maxToasts: 5

    width: toastWidth
    height: list.height

    ListModel { id: toastModel }

    Connections {
        target: SystemManager

        function onNotificationReceived() {
            if (SystemManager.doNotDisturb) return;

            if (toastModel.count >= maxToasts)
                toastModel.remove(toastModel.count - 1, 1);

            const notif = SystemManager.latestNotification;
            const imgs = (notif.images && notif.images.length) ? notif.images : [];
            const acts = (notif.actions && notif.actions.length) ? notif.actions : [];

            toastModel.append({
                "toastKey": Date.now().toString() + "-" + toastModel.count,
                "notifId": notif.id,
                "appName": notif.appName,
                "appIcon": notif.appIcon,
                "summary": notif.summary,
                "body": notif.body,
                "actionsJson": JSON.stringify(acts),
                "imagesJson": JSON.stringify(imgs)
            });
        }

        function onNotificationClosed(id) {
            for (let i = toastModel.count - 1; i >= 0; i--) {
                if (toastModel.get(i).notifId === id)
                    toastModel.remove(i, 1);
            }
        }

        function onDoNotDisturbChanged() {
            if (SystemManager.doNotDisturb)
                toastModel.clear();
        }
    }

    Column {
        id: list
        anchors.top: parent.top
        spacing: 8
        width: parent.width

        Repeater {
            model: toastModel

            delegate: Item {
                id: toastWrapper
                required property var model
                required property int index

                width: toastRoot.toastWidth
                height: toastCard.height

                property bool dismissing: false
                property bool hovered: false
                property int nid: model.notifId

                opacity: dismissing ? 0 : 1
                y: dismissing ? -8 : 0

                Behavior on opacity { NumberAnimation { duration: 180 } }
                Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.InCubic } }

                HoverHandler {
                    onHoveredChanged: toastWrapper.hovered = hovered
                }

                Timer {
                    id: dismissTimer
                    interval: toastRoot.toastDisplayTime
                    repeat: false
                    running: !toastWrapper.dismissing && !toastWrapper.hovered
                    onTriggered: toastWrapper.startDismiss(false)
                }

                Timer {
                    id: finishTimer
                    property bool manualClose: false
                    interval: 240
                    repeat: false
                    onTriggered: {
                        for (let i = toastModel.count - 1; i >= 0; i--) {
                            if (toastModel.get(i).toastKey === toastWrapper.model.toastKey) {
                                toastModel.remove(i, 1);
                                break;
                            }
                        }
                        // Spec: ✕ o acción = descarte real (reason 2);
                        // expiración automática = reason 1 (se conserva en el centro).
                        if (manualClose)
                            SystemManager.closeNotification(toastWrapper.nid);
                        else
                            SystemManager.expireNotification(toastWrapper.nid);
                    }
                }

                function startDismiss(manual) {
                    if (dismissing) return;
                    dismissing = true;
                    dismissTimer.stop();
                    finishTimer.manualClose = manual;
                    finishTimer.start();
                }

                Rectangle {
                    id: toastChrome
                    anchors.fill: parent
                    radius: 12
                    color: Theme.color_1_solid
                    border.color: Theme.color_3_solid
                    border.width: 1
                }

                NotificationCard {
                    id: toastCard
                    width: parent.width
                    color: "transparent"
                    radius: 0
                    collapsedHeight: 68
                    cardClickAction: "expand"

                    notifId: toastWrapper.model.notifId
                    appName: toastWrapper.model.appName
                    summary: toastWrapper.model.summary
                    body: toastWrapper.model.body
                    appIcon: toastWrapper.model.appIcon
                    actions: JSON.parse(toastWrapper.model.actionsJson || "[]")
                    imagesList: JSON.parse(toastWrapper.model.imagesJson || "[]")

                    onCloseRequested: toastWrapper.startDismiss(true)

                    onActionTriggered: (key) => {
                        SystemManager.invokeNotificationAction(toastWrapper.nid, key);
                        toastWrapper.startDismiss(true);
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.topMargin: 10
                    width: 3
                    height: 48
                    radius: 2
                    color: Theme.accent_object
                    z: 2
                }
            }
        }
    }
}
