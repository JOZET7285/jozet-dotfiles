import QtQuick
import QtQuick.Layouts
import ".."

Rectangle {
    id: root

    property string popupId: ""
    property string monitorName: ""
    property string text: ""
    property string icon: ""
    property color color_text: Theme.accent_text
    property color color_icon: Theme.text_color
    property bool fillWidth: false
    property real pillHeight: 28 * Theme.scaleFactor

    property bool active: popupId !== "" && PopupManager.isOpen(popupId, monitorName)
    property color activeColor: Theme.accent_object
    property color activeIconColor: Theme.color_1
    property color activeTextColor: Theme.color_1

    property real hoverOffsetX: 0
    property real hoverOffsetY: -1.5 * Theme.scaleFactor
    property real pressScale: 0.96
    property real hoverScale: 1.03

    signal clicked()
    signal entered()
    signal exited()

    default property alias content: pillContent.data
    readonly property bool isPressed: maPillBtn.pressed
    readonly property bool isHovered: maPillBtn.containsMouse

    Layout.fillWidth: root.fillWidth
    Layout.preferredHeight: root.pillHeight
    Layout.preferredWidth: root.fillWidth ? -1 : (pillContent.implicitWidth + 20 * Theme.scaleFactor)

    implicitWidth: pillContent.implicitWidth + 20 * Theme.scaleFactor
    implicitHeight: root.pillHeight

    radius: 5

    color: root.active ? root.activeColor : "transparent"

    scale: {
        if (root.isPressed) return root.pressScale
        if (root.isHovered) return root.hoverScale
        return 1.0
    }

    Behavior on scale {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    Behavior on color {
        ColorAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    Item {
        anchors.fill: parent

        RowLayout {
            id: pillContent
            anchors.centerIn: parent
            spacing: 6 * Theme.scaleFactor

            transform: Translate {
                x: root.isHovered ? root.hoverOffsetX : 0
                y: root.isHovered ? root.hoverOffsetY : 0

                Behavior on x {
                    NumberAnimation {
                        duration: 120
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on y {
                    NumberAnimation {
                        duration: 120
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                visible: root.icon.length > 0
                text: root.icon
                color: root.active ? root.activeIconColor : root.color_icon
                font.family: Theme.iconFont
                font.pixelSize: 16 * Theme.scaleFactor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                Behavior on color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                visible: root.text.length > 0 
                text: root.text
                color: root.active ? root.activeTextColor : root.color_text
                font.pixelSize: 14 * Theme.scaleFactor
                font.bold: true
                elide: Text.ElideRight
                horizontalAlignment: root.fillWidth ? Text.AlignLeft : Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                Behavior on color {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }
    }

    MouseArea {
        id: maPillBtn
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.clicked()
            if (root.popupId !== "") PopupManager.toggle(root.popupId, root.monitorName)
        }
        onEntered: root.entered()
        onExited: root.exited()
    }
}