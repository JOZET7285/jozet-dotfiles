import QtQuick
import Quickshell
import Quickshell.Io
import "../Components/"

Item {
    id: baseRoot

    signal opened()
    signal closed()

    property bool open: PopupManager.isOpen(popupId, monitorName)
    property bool animating: false
    property string popupId: ""
    property string monitorName: ""
    property string slideFrom: "top" // "top" | "left" | "right"
    property int fallbackWidth: 420
    property int fallbackHeight: 560
    property Component popupContent: null
    readonly property var slotTable: ({
        appLauncher: "left",
        clock: "bottom", event: "bottom", agenda: "bottom",
        clipboard: "bottom", notification: "bottom", wallpaper: "bottom"
    })
    function slotOf(id) { return slotTable[id] || "main" }

    readonly property string ipcTarget: popupId !== "" ? popupId + "Popup-" + monitorName : ""
    readonly property bool isHorizontal: baseRoot.slideFrom === "left" || baseRoot.slideFrom === "right"

    readonly property int contentWidth: (contentLoader.item && contentLoader.item.popupWidth > 0)
        ? contentLoader.item.popupWidth
        : fallbackWidth

    readonly property int contentHeight: (contentLoader.item && contentLoader.item.popupHeight > 0)
        ? contentLoader.item.popupHeight
        : fallbackHeight

    width: {
        if (!isHorizontal) return parent ? parent.width : contentWidth
        return (open || animating) ? contentWidth : 0
    }

    height: {
        if (isHorizontal) return parent ? parent.height : contentHeight
        return (open || animating) ? contentHeight : 0
    }

    clip: true
    visible: open || animating

    onOpenChanged: {
        if (open) {
            contentLoader.active = true
        } else if (contentLoader.item) {
            contentLoader.item.startCloseAnimation()
        }
    }

    IpcHandler {
        target: baseRoot.ipcTarget
        enabled: baseRoot.ipcTarget !== ""
        function toggle(): void { PopupManager.toggle(baseRoot.popupId, baseRoot.monitorName) }
        function show(): void   { PopupManager.open(baseRoot.popupId, baseRoot.monitorName) }
        function hide(): void   { PopupManager.close(baseRoot.popupId, baseRoot.monitorName) }
    }

    Loader {
        id: contentLoader
        anchors.fill: parent
        active: false
        sourceComponent: wrapperComponent
    }

    Component {
        id: wrapperComponent
        Item {
            id: internalRoot
            anchors.fill: parent

            readonly property int popupWidth: loaderForContent.item
                ? (loaderForContent.item.width > 0 ? loaderForContent.item.width : loaderForContent.implicitWidth)
                : baseRoot.fallbackWidth

            readonly property int popupHeight: loaderForContent.item
                ? (loaderForContent.item.height > 0 ? loaderForContent.item.height : loaderForContent.implicitHeight)
                : baseRoot.fallbackHeight

            function closedX() {
                if (baseRoot.slideFrom === "left") return -popupWidth
                if (baseRoot.slideFrom === "right") return popupWidth
                return 0
            }

            function closedY() {
                if (baseRoot.slideFrom === "top") return -popupHeight
                return 0
            }

            Component.onCompleted: {
                container.x = closedX()
                container.y = closedY()
                baseRoot.animating = true
                openAnim.start()
            }

            function startCloseAnimation() {
                openAnim.stop()
                baseRoot.animating = true
                closeAnim.start()
            }

            Rectangle {
                id: container
                width: internalRoot.popupWidth
                height: internalRoot.popupHeight
                color: Theme.color_1_solid
                border.color: Theme.shinyEdge ? Theme.accent_object : Theme.color_3_solid
                radius: Theme.roundedCorners ? 5 : 0
                clip: true

                Behavior on border.color { ColorAnimation { duration: 250 } }
                Behavior on radius{ ColorAnimation { duration: 250 } }
                
                Loader {
                    id: loaderForContent
                    sourceComponent: baseRoot.popupContent
                }
            }

            ParallelAnimation {
                id: openAnim
                SpringAnimation {
                    target: container
                    property: "x"
                    to: 0
                    spring: 2.5
                    damping: 0.25
                }
                SpringAnimation {
                    target: container
                    property: "y"
                    to: 0
                    spring: 2.5
                    damping: 0.25
                }
                onStopped: {
                    baseRoot.animating = false
                    baseRoot.opened()
                }
            }

            ParallelAnimation {
                id: closeAnim
                PropertyAnimation {
                    target: container
                    property: "x"
                    to: internalRoot.closedX()
                    duration: 220
                    easing.type: Easing.InCubic
                }
                PropertyAnimation {
                    target: container
                    property: "y"
                    to: internalRoot.closedY()
                    duration: 220
                    easing.type: Easing.InCubic
                }
                onStopped: {
                    baseRoot.animating = false
                    contentLoader.active = false
                    baseRoot.closed()
                }
            }
        }
    }
}