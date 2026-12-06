import QtQuick
import QtQuick.Layouts

Rectangle {
    id: pill

    property var panelContext: ({ edge: "top", orientation: Qt.Horizontal })
    readonly property bool isVertical: panelContext && panelContext.orientation === Qt.Vertical
    readonly property string edge: (panelContext && panelContext.edge) || "top"
    
    property int horizontalPadding: 10
    property int verticalPadding: 4
    property int pillSpacing: 6
    property color pillColor: "#24273a"
    property color hoverColor: "#363a4f"
    property color activeColor: "#494d64"
    property bool active: false
    property bool interactive: true

    default property alias content: contentContainer.data

    signal clicked()
    signal secondaryClicked()
    signal popupRequested(string popupKey, var anchorItem)

    radius: isVertical ? Math.min(width, height) / 2 : height / 2
    color: {
        if (active) return activeColor
        if (mouseArea.containsMouse && interactive) return hoverColor
        return pillColor
    }

    implicitWidth: isVertical
        ? Math.max(32, contentContainer.childrenRect.width + verticalPadding * 2)
        : Math.max(28, contentContainer.childrenRect.width + horizontalPadding * 2)

    implicitHeight: isVertical
        ? Math.max(28, contentContainer.childrenRect.height + horizontalPadding * 2)
        : Math.max(26, contentContainer.childrenRect.height + verticalPadding * 2)

    Behavior on color {
        ColorAnimation { duration: 120 }
    }

    Item {
        id: contentContainer
        anchors.centerIn: parent
        width: childrenRect.width
        height: childrenRect.height
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: pill.interactive
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onClicked: function(mouse) {
            if (mouse.button === Qt.LeftButton) {
                pill.clicked()
            } else if (mouse.button === Qt.RightButton) {
                pill.secondaryClicked()
            }
        }
    }
}