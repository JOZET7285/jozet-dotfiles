import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick.Effects
import "../Components"
import "../Popups"
import "../Modules/Network"
import "../Modules/Panel"
import QtQuick.Shapes
import Jozet.System 1.0

Rectangle {
    id: rightLand

    InverseCornerRadius {
        anchors {
            top: parent.top
            right: parent.left
            rightMargin: -2
        }
        customWidth: 40
        customHeight: 20
        xi: 40
        yi: 0
        x1: 40
        y1: 20
        x2: 0
        y2: 0
        transformOrigin: Item.TopRight
        scale: !floatingMode && roundedCorners ? 1 : 0
        visible: scale > 0.3 && !floatingMode
        Behavior on scale { NumberAnimation { duration: 400 } }
    }
    InverseCornerRadius {
        anchors {
            top: parent.bottom
            right: parent.right
            topMargin: -2
        }
        customWidth: 30
        customHeight: 30
        xi: 30
        yi: 0
        x1: 30
        y1: 30
        x2: 0
        y2: 0
        transformOrigin: Item.TopRight
        scale: !floatingMode && roundedCorners ? 1 : 0
        visible: scale > 0.3 && !floatingMode 
        Behavior on scale { NumberAnimation { duration: 400 } }
    }

    property int marginScaled: 15 * scaleFactor
    property bool compactMode: SystemManager.getSetting("theme.panel.compact") === true
    property var popups: [networkPopup, bluetoothPopup, energyPopup, volumePopup, powerPopup]

    Connections {
        target: SystemManager
        function onRiceSettingsChanged() {
            compactMode = SystemManager.getSetting("theme.panel.compact") === true
        }
    }
    property var connection:
    SystemManager.ethernetInfo.status == "up"
        ? SystemManager.ethernetInfo
        : SystemManager.wifiInfo

    property bool networkPopupOpen: networkPopup.open

    property var activePopup: {
        for (var i = 0; i < popups.length; i++) {
            var p = popups[i]
            if (p && (p.open || p.animating)) return p
        }
        return null
    }

    property bool popupOpened: activePopup ? true : false

    width: activePopup ? Math.max(
        activePopup === networkPopup ? 400 :
        activePopup === powerPopup ? 200  :
        activePopup === bluetoothPopup ? 400 :
        activePopup === energyPopup ? 470 :
        activePopup === volumePopup ? 420 : 0
        ) * (scaleFactor + 0.1)  : rightRowLayoutId.implicitWidth + 30
    height: activePopup ? 38 * scaleFactor + activePopup.height : 38 * scaleFactor 

    Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
    Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 250 } }

    anchors { 
        right: parent.right 
        rightMargin: floatingMode ? 2 : -2
    }
    y: floatingMode ? 2 : -2
    color: Theme.color_1_solid
    bottomLeftRadius: roundedCorners ? (popupOpened ? 10 : 38) : 0
    radius: floatingMode && roundedCorners ? 10 : 0
    border.color: {
        if(shinyEdge) return Theme.color_a_text
        else return popupOpened ? Theme.color_2 : Theme.color_1
    }
    border.width: 2
    clip: true

    Behavior on border.color { ColorAnimation { duration: 250; easing.type: Easing.OutCubic } }
    Behavior on y { NumberAnimation { duration: 250 } }
    Behavior on anchors.rightMargin { NumberAnimation { duration: 250 } }
    Behavior on radius { NumberAnimation { duration: 250 } }
    Behavior on bottomLeftRadius { NumberAnimation { duration: 250 } }

    RowLayout {
        id: rightRowLayoutId
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: marginScaled
            rightMargin: marginScaled
        }
        height: 38 * scaleFactor
        spacing: 8 * scaleFactor

        NetworkPanelBtn {
            visible: activePopup == null || activePopup == networkPopup
        }
        BluetoothPanelBtn {
            visible: activePopup == null || activePopup == bluetoothPopup
        }
        Rectangle {
            id: volumeBtn
            implicitWidth: volumePopup.open ? parent.width : contentvolRow.implicitWidth+20
            implicitHeight: (Theme.height - 5) * scaleFactor
            color: "transparent"
            radius: 8
            visible: activePopup == null || activePopup == volumePopup
            Behavior on color { ColorAnimation { duration: 350; easing.type: Easing.InOutQuad } }
            
            MouseArea {
                id: volumeBtnArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: volumePopup.open = !volumePopup.open
            }
            Row {
                id: contentvolRow
                anchors.centerIn: parent
                spacing: 6
                Text {
                    text: {
                        if(SystemManager.playbackDeviceInfo && SystemManager.playbackDeviceInfo.isMuted) return "\uf026"
                        if(SystemManager.playbackDeviceInfo && SystemManager.playbackDeviceInfo.volume > 75.0) return "\uf028"
                        if(SystemManager.playbackDeviceInfo && SystemManager.playbackDeviceInfo.volume > 25.0) return "\uf027"
                        return "\uf026"
                    }
                    color: SystemManager.playbackDeviceInfo && SystemManager.playbackDeviceInfo.isMuted ? Theme.color_r_text : Theme.text_color
                    font.pixelSize: 14

                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Text {
                    visible: compactMode ? volumeBtnArea.containsMouse : true
                    text: SystemManager.playbackDeviceInfo ? SystemManager.playbackDeviceInfo.volume + "%" : "0%"
                    color: Theme.color_a_text
                    font.pixelSize: 12
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
        Rectangle {
            id: batteryBtn
            implicitWidth: energyPopup.open ? parent.width : contentbatRow.implicitWidth+20
            implicitHeight: (Theme.height - 6) * scaleFactor
            color: "transparent"
            visible: activePopup == null || activePopup == energyPopup

            property string batStatus: SystemManager.batteryInfo.status
            property int batPercent: SystemManager.batteryInfo.percentage
            
            Row {
                id: contentbatRow
                anchors.centerIn: parent
                spacing: 8
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    color: {
                        if(batteryBtn.batStatus === "Charging") return Theme.color_g_text
                        else if (batteryBtn.batStatus === "Full") return Theme.text_color
                        else{
                            if (batteryBtn.batPercent > 90) return Theme.text_color
                            if (batteryBtn.batPercent > 60) return Theme.color_y_text
                            if (batteryBtn.batPercent > 30) return Theme.color_o_text
                            return Theme.color_r_text
                        }
                    }
                    font.pixelSize: 14
                    text: {
                        if (batteryBtn.batStatus === "Charging") return "\uf0e7"
                        else if (batteryBtn.batStatus === "Full") return "\uf240"
                        else {
                            if (batteryBtn.batPercent > 80) return "\uf240"
                            if (batteryBtn.batPercent > 60) return "\uf241"
                            if (batteryBtn.batPercent > 40) return "\uf242"
                            if (batteryBtn.batPercent > 20) return "\uf243"
                            return "\uf244"
                        }
                    }
                    Behavior on color { ColorAnimation { duration: 250; easing.type: Easing.InOutQuad } }
                }   
                Text {
                    visible: compactMode ? batteryBtnArea.containsMouse : true
                    color: {
                        if(batteryBtn.batStatus === "Charging") return Theme.color_g_text
                        else if (batteryBtn.batStatus === "Full") return Theme.color_a_text
                        else{
                            if (batteryBtn.batPercent > 90) return Theme.color_a_text
                            if (batteryBtn.batPercent > 60) return Theme.color_y_text
                            if (batteryBtn.batPercent > 30) return Theme.color_o_text
                            return Theme.color_r_text
                        }
                    }
                    text: batteryBtn.batPercent + "%"
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                    font.bold: true
                    Behavior on color { ColorAnimation { duration: 250; easing.type: Easing.InOutQuad } }
                }
            }
            MouseArea {
                id: batteryBtnArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: energyPopup.open = !energyPopup.open
            }
        }
        Rectangle {
            id: powerBtn
            implicitWidth: powerPopup.open ? parent.width : contentpowerRow.implicitWidth+20
            implicitHeight: (Theme.height - 5) * scaleFactor
            color: "transparent"
            visible: activePopup == null || activePopup == powerPopup
            Behavior on color { ColorAnimation { duration: 250; easing.type: Easing.InOutQuad } }
            
            MouseArea {
                id: powerBtnArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: powerPopup.open = !powerPopup.open
            }
            Row {
                id: contentpowerRow
                anchors.centerIn: parent
                spacing: 6
                Text {
                    text: "\uf011"
                    color: Theme.color_o_text
                    font.pixelSize: 13
                }
            }
        }
    }
    
    NetworkPopup { 
        id: networkPopup 
        anchors.top: rightRowLayoutId.bottom
        connection: rightLand.connection
    }
    BluetoothPopup { 
        id: bluetoothPopup
        anchors.top: rightRowLayoutId.bottom 
        anchors.right: parent.right 
    }
    VolumePopup {
        id: volumePopup
        anchors.top: rightRowLayoutId.bottom
        anchors.right: parent.right
    }
    EnergyPopup {
        id: energyPopup
        anchors.top: rightRowLayoutId.bottom
        anchors.right: parent.right
    }
    PowerPopup {
        id: powerPopup
        anchors.top: rightRowLayoutId.bottom
    }
}