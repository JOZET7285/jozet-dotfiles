import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "Components"
import "Popups"
import "Panels"
import Jozet.System 1.0

PanelWindow {
    id: mainWin

    property var targetScreen: null
    readonly property string screenName: targetScreen ? targetScreen.name : ""
    screen: targetScreen

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 40
    exclusiveZone: 42
    color: "transparent"

    PanelUp {
        id: topPanelContent
        anchors.fill: parent
        anchors.margins: Theme.floating ? 4 : -4
        monitorName: mainWin.screenName
        Behavior on anchors.margins { NumberAnimation { duration: 250 } }
    }

    PopupWindow {
        id: launcherPopupWin
        visible: appLauncher.open || appLauncher.animating
        implicitWidth: appLauncher.contentWidth
        implicitHeight: Math.max(1, appLauncher.height)
        color: "transparent"

        mask: Region {
            item: appLauncher
        }

        anchor {
            window: mainWin
            rect: Qt.rect(-mainWin.width, mainWin.height, 1, 1)
            edges: Edges.Bottom | Edges.Right
            gravity: Edges.Bottom | Edges.Left
            margins.left: 8
        }

        AppLauncher {
            id: appLauncher
            height: 600
            slideFrom: "left"
            monitorName: mainWin.screenName
        }
    }

    PopupWindow {
        id: workspacePopupWin
        visible: workspacePopup.open || workspacePopup.animating
        implicitWidth: workspacePopup.contentWidth
        implicitHeight: Math.max(1, workspacePopup.contentHeight)
        color: "transparent"

        mask: Region {
            item: workspacePopup
        }

        anchor {
            window: mainWin
            rect: Qt.rect(
                mainWin.width / 2 + workspacePopup.logicalWidth / 2,
                mainWin.height,
                1, 1
            )
            edges: Edges.Bottom | Edges.Left
            gravity: Edges.Bottom | Edges.Left
            margins.left: 8
        }

        WorkspacePopup {
            id: workspacePopup
            slideFrom: "top"
            monitorName: mainWin.screenName
        }
    }

    PopupWindow {
        id: todayPopupWin
        visible: todayPopup.open || todayPopup.animating
        implicitWidth: todayPopup.contentWidth
        implicitHeight: Math.max(1, todayPopup.contentHeight)
        color: "transparent"

        mask: Region {
            item: todayPopup
        }

        anchor {
            window: mainWin
            rect: Qt.rect(
                mainWin.width / 2 + todayPopup.width / 2,
                mainWin.height,
                1, 1
            )
            edges: Edges.Bottom | Edges.Left
            gravity: Edges.Bottom | Edges.Left
            margins.left: 8
        }

        TodayPopup {
            id: todayPopup
            slideFrom: "top"
            monitorName: mainWin.screenName
        }
    }

    PopupWindow {
        id: networkPopupWin
        visible: networkPopup.open || networkPopup.animating
        implicitWidth: networkPopup.contentWidth
        implicitHeight: Math.max(1, networkPopup.contentHeight)
        color: "transparent"

        mask: Region {
            item: networkPopup
        }

        anchor {
            window: mainWin
            rect: Qt.rect(mainWin.width, mainWin.height, 1, 1)
            edges: Edges.Bottom | Edges.Right
            gravity: Edges.Bottom | Edges.Right
            margins.right: 8
        }

        NetworkPopup {
            id: networkPopup
            slideFrom: "right"
            monitorName: mainWin.screenName
        }
    }

    PopupWindow {
        id: bluetoothPopupWin
        visible: bluetoothPopup.open || bluetoothPopup.animating
        implicitWidth: bluetoothPopup.contentWidth
        implicitHeight: Math.max(1, bluetoothPopup.contentHeight)
        color: "transparent"

        mask: Region {
            item: bluetoothPopup
        }

        anchor {
            window: mainWin
            rect: Qt.rect(mainWin.width, mainWin.height, 1, 1)
            edges: Edges.Bottom | Edges.Right
            gravity: Edges.Bottom | Edges.Right
            margins.right: 8
        }

        BluetoothPopup {
            id: bluetoothPopup
            slideFrom: "right"
            monitorName: mainWin.screenName
        }
    }

    PopupWindow {
        id: volumePopupWin
        visible: volumePopup.open || volumePopup.animating
        implicitWidth: volumePopup.contentWidth
        implicitHeight: Math.max(1, volumePopup.contentHeight)
        color: "transparent"

        mask: Region {
            item: volumePopup
        }

        anchor {
            window: mainWin
            rect: Qt.rect(mainWin.width, mainWin.height, 1, 1)
            edges: Edges.Bottom | Edges.Right
            gravity: Edges.Bottom | Edges.Right
            margins.right: 8
        }

        VolumePopup {
            id: volumePopup
            slideFrom: "right"
            monitorName: mainWin.screenName
        }
    }
    
    PopupWindow {
        id: energyPopupWin
        visible: energyPopup.open || energyPopup.animating
        implicitWidth: energyPopup.contentWidth
        implicitHeight: Math.max(1, energyPopup.contentHeight)
        color: "transparent"

        mask: Region {
            item: energyPopup
        }

        anchor {
            window: mainWin
            rect: Qt.rect(mainWin.width, mainWin.height, 1, 1)
            edges: Edges.Bottom | Edges.Right
            gravity: Edges.Bottom | Edges.Right
            margins.right: 8
        }

        EnergyPopup {
            id: energyPopup
            slideFrom: "right"
            monitorName: mainWin.screenName
        }
    }

    PopupWindow {
        id: powerPopupWin
        visible: powerPopup.open || powerPopup.animating
        implicitWidth: powerPopup.contentWidth
        implicitHeight: Math.max(1, powerPopup.contentHeight)
        color: "transparent"

        mask: Region {
            item: powerPopup
        }

        anchor {
            window: mainWin
            rect: Qt.rect(mainWin.width, mainWin.height, 1, 1)
            edges: Edges.Bottom | Edges.Right
            gravity: Edges.Bottom | Edges.Right
            margins.right: 8
        }

        PowerPopup {
            id: powerPopup
            slideFrom: "right"
            monitorName: mainWin.screenName
        }
    }

    PopupWindow {
        id: settingsPopupWin
        visible: settingsPopup.open || settingsPopup.animating
        implicitWidth: settingsPopup.contentWidth
        implicitHeight: Math.max(1, settingsPopup.contentHeight)
        color: "transparent"

        mask: Region {
            item: settingsPopup
        }

        anchor {
            window: mainWin
            rect: Qt.rect(mainWin.width/2 - settingsPopup.width/2, mainWin.height, 1, 1)
            edges: Edges.Bottom | Edges.Right
            gravity: Edges.Bottom | Edges.Right
            margins.right: 8
        }

        SettingsPopup {
            id: settingsPopup
            slideFrom: "top"
            monitorName: mainWin.screenName
        }
    }

    PopupWindow {
        id: wallpapersPopupWin
        visible: wallpapersPopup.open || wallpapersPopup.animating
        implicitWidth: wallpapersPopup.contentWidth
        implicitHeight: Math.max(1, wallpapersPopup.contentHeight)
        color: "transparent"

        mask: Region {
            item: wallpapersPopup
        }

        anchor {
            window: mainWin
            rect: Qt.rect(mainWin.width/2 - wallpapersPopup.width/2, mainWin.height, 1, 1)
            edges: Edges.Bottom | Edges.Right
            gravity: Edges.Bottom | Edges.Right
            margins.right: 8
        }

        WallpapersPopup {
            id: wallpapersPopup
            slideFrom: "top"
            monitorName: mainWin.screenName
        }
    }

}