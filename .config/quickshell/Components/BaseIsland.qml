import QtQuick
import QtQuick.Layouts

Item {
    id: islandRoot

    property var panelContext: ({
        edge: "top",
        orientation: Qt.Horizontal,
        screen: null,
        panelFill: true
    })

    property var islandConfig: ({
        id: "",
        behaviorMode: "static",
        popupKey: "",
        fill: true,
        items: []
    })

    property bool popupOpen: false
    property bool zoneHovered: false

    property color surfaceColor: Theme.color_1_solid
    property color hoverSurfaceColor: Theme.color_2_solid
    property color borderColor: Theme.accent_object
    property int borderWidth: 1
    property int cornerRadius: 5
    property int horizontalPadding: 10
    property int verticalPadding: 4
    property int itemSpacing: 6
    property int peekOffset: 48

    default property alias content: innerLayout.data

    readonly property bool isVertical: panelContext
        ? (panelContext.orientation === Qt.Vertical)
        : (edge === "left" || edge === "right")

    readonly property string edge: (panelContext && panelContext.edge) ? panelContext.edge : "top"
    readonly property bool panelFill: Boolean(panelContext && panelContext.panelFill)
    readonly property string behaviorMode: (islandConfig && islandConfig.behaviorMode)
        ? islandConfig.behaviorMode
        : "static"

    readonly property bool isHovered: islandHover.hovered
    readonly property bool isPeekMode: behaviorMode === "hover-peek"
    readonly property bool isReactiveMode: behaviorMode === "hover-reactive"

    readonly property bool keepVisible: !isPeekMode || isHovered || zoneHovered || popupOpen

    Layout.fillWidth: !isVertical && panelFill
    Layout.fillHeight: isVertical && panelFill

    implicitWidth: isVertical
        ? Math.max(36, innerLayout.implicitWidth + verticalPadding * 2)
        : Math.max(40, innerLayout.implicitWidth + horizontalPadding * 2)

    implicitHeight: isVertical
        ? Math.max(40, innerLayout.implicitHeight + horizontalPadding * 2)
        : Math.max(32, innerLayout.implicitHeight + verticalPadding * 2)

    Rectangle {
        id: visualBox
        anchors.fill: parent
        radius: Theme.roundedCorners ? islandRoot.cornerRadius : 0
        border.width: islandRoot.borderWidth
        border.color: Theme.shinyEdge ? islandRoot.borderColor : Theme.color_3_solid

        color: {
            if (islandRoot.isReactiveMode && islandRoot.isHovered) {
                return islandRoot.hoverSurfaceColor
            }
            return islandRoot.surfaceColor
        }

        opacity: islandRoot.keepVisible ? 1.0 : 0.0

        transform: Translate {
            x: {
                if (!islandRoot.isPeekMode || islandRoot.keepVisible) return 0
                if (islandRoot.edge === "left") return -islandRoot.peekOffset
                if (islandRoot.edge === "right") return islandRoot.peekOffset
                return 0
            }
            y: {
                if (!islandRoot.isPeekMode || islandRoot.keepVisible) return 0
                if (islandRoot.edge === "top") return -islandRoot.peekOffset
                if (islandRoot.edge === "bottom") return islandRoot.peekOffset
                return 0
            }
        }

        Behavior on color {
            ColorAnimation { duration: 250 }
        }

        Behavior on opacity {
            NumberAnimation { duration: 250 }
        }

        Behavior on border.color {
            ColorAnimation { duration: 250 }
        }

        Behavior on radius {
            ColorAnimation { duration: 250 }
        }

        Item {
            id: contentHost
            anchors.fill: parent
            anchors.leftMargin: islandRoot.isVertical ? islandRoot.verticalPadding : islandRoot.horizontalPadding
            anchors.rightMargin: islandRoot.isVertical ? islandRoot.verticalPadding : islandRoot.horizontalPadding
            anchors.topMargin: islandRoot.isVertical ? islandRoot.horizontalPadding : islandRoot.verticalPadding
            anchors.bottomMargin: islandRoot.isVertical ? islandRoot.horizontalPadding : islandRoot.verticalPadding

            RowLayout {
                id: innerLayout
                anchors.fill: parent
                spacing: islandRoot.itemSpacing
            }
            
        }
    }
    Item {
                id: hoverZone
                anchors.fill: parent
                z: -1                       // no importa visualmente, es invisible

                HoverHandler {
                    id: islandHover
                    acceptedDevices: PointerDevice.Mouse
                }
            }
}