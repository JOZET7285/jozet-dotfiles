import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Components"
import "../Popups"
import "../Modules/Panel"
import "../Settings"
import QtQuick.Shapes
import Jozet.System 1.0

Rectangle {
    property int marginScaled: 15 * scaleFactor
    property var popups: [appLauncher]
    property var activePopup: {
        for (var i = 0; i < popups.length; i++){
            var p = popups[i]
            if (p && (p.open || p.animating)) return p
        }
        return null
    }
    property var popupOpened: activePopup ? true : false
    property string currentMonitor: modelData.name

    width: (activePopup && (activePopup.open || activePopup.animating))
        ? Math.max(leftRowLayoutId.implicitWidth + 50, activePopup.width)
        : leftRowLayoutId.implicitWidth + 10
    height: ((activePopup && (activePopup.open || activePopup.animating))
        ? 38 + activePopup.height
        : 38 * scaleFactor )
    anchors {
        left: parent.left
        leftMargin: floatingMode ? 2 : -2
    }
    y: floatingMode ? 2 : -2
    color: Theme.color_1_solid

    bottomRightRadius: roundedCorners ? (popupOpened ? 10 : 38) : 0
    radius: floatingMode && roundedCorners ? 10 : 0
    
    border.color: {
        if(shinyEdge) return Theme.color_a_text
        else return popupOpened ? Theme.color_2 : Theme.color_1
    }
    border.width: 2
    clip: true
    property alias appLauncherOpen: appLauncher.open

    InverseCornerRadius {
        anchors {
            top: parent.top
            left: parent.right
            leftMargin: -2
        }
        customWidth: 35
        customHeight: 27 * scaleFactor
        xi: 0
        yi: 0
        x1: 35
        y1: 0
        x2: 0
        y2: 27 * scaleFactor
        transformOrigin: Item.TopLeft
        scale: !floatingMode && roundedCorners ? 1 : 0
        visible: scale > 0.3 && !floatingMode 
        Behavior on scale { NumberAnimation { duration: 400 } }
    }
    InverseCornerRadius {
        anchors {
            top: parent.bottom
            left: parent.left
            topMargin: -2
        }
        customWidth: 30
        customHeight: 30
        xi: 0
        yi: 0
        x1: 30
        y1: 0
        x2: 0
        y2: 30
        transformOrigin: Item.TopLeft
        scale: !floatingMode && roundedCorners ? 1 : 0
        visible: scale > 0.3 && !floatingMode 
        Behavior on scale { NumberAnimation { duration: 400 } }
    }
    
    Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 250 } }
    Behavior on border.color { ColorAnimation { duration: 250 } }
    Behavior on y { NumberAnimation { duration: 250 } }
    Behavior on anchors.leftMargin { NumberAnimation { duration: 250 } }
    Behavior on radius { NumberAnimation { duration: 250 } }
    Behavior on bottomRightRadius { NumberAnimation { duration: 250 } }

    RowLayout {
        id: leftRowLayoutId
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: marginScaled
            rightMargin: marginScaled
        }
        height: 38 * scaleFactor
        spacing: 8 * scaleFactor

        Rectangle {
            Layout.preferredHeight: parent.height - 5
            Layout.preferredWidth: btnAppLauncherContent.implicitWidth + 25
            
            color: "transparent"
            radius: 10 * scaleFactor
            RowLayout {
                id: btnAppLauncherContent
                anchors.fill: parent
                anchors.leftMargin: 10 * scaleFactor
                anchors.rightMargin: 10 * scaleFactor
                spacing: 5 * scaleFactor
                
                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: "\uf46d"
                    color: Theme.text_color
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: "Apps"
                    color: Theme.color_a_text
                    font.pixelSize: 12
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            MouseArea {
                id: maAppLauncherBtn
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    workspacesPopup.open = false
                    appLauncher.open = !appLauncher.open
                }
                cursorShape: Qt.PointingHandCursor
            }
        }
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: workspacesBtnPopup.implicitWidth + 25
            color: "transparent"
            Workspaces {
                id: workspacesBtnPopup
                anchors.centerIn: parent
            }
            MouseArea {
                id: maWorkspacesPopup
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    appLauncher.open = false
                    settingsPopup.open = false
                    workspacesPopup.open = !workspacesPopup.open    
                }
                cursorShape: Qt.PoitingHandCursor
            }
        }
    }
    AppLauncher {
        id: appLauncher
        anchors.top: leftRowLayoutId.bottom
        anchors.left: parent.left
    }
}