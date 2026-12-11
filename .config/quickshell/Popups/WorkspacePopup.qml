import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Components/"
import "../Modules/Today"
import Jozet.System 1.0

BasePopup {
    id: workspacesPopup

    popupId: "workspace"

    property var allWorkspaces: {
        var result = []
        var monitors = SystemManager.workspaces || []
        for (var m = 0; m < monitors.length; m++) {
            var mon = monitors[m]
            var wss = mon.workspaces || []
            for (var w = 0; w < wss.length; w++) {
                var ws = wss[w]
                result.push({
                    "id": ws.id,
                    "name": ws.name,
                    "apps": ws.apps,
                    "monitorName": mon.name,
                    "monitorWidth": mon.width,
                    "monitorHeight": mon.height,
                    "monitorX": mon.x,
                    "monitorY": mon.y
                })
            }
        }
        return result
    }

    property int openWorkspaceCount: allWorkspaces.length
    property real popupScale: 1.0
    property int cardWidth: Math.round(300 * popupScale)

    property int logicalWidth: {
        var cols = Math.max(2, Math.min(5, openWorkspaceCount))
        return cols * cardWidth + (cols - 1) * Math.round(15 * popupScale) + 20
    }

    property string selectedWindowAddress: ""
    property var workspaceAppCounts: {
        var counts = {}
        var monitors = SystemManager.workspaces || []
        for (var m = 0; m < monitors.length; m++) {
            var wss = monitors[m].workspaces || []
            for (var w = 0; w < wss.length; w++) {
                var ws = wss[w]
                if (ws) counts[ws.id] = ws.apps ? ws.apps.length : 0
            }
        }
        return counts
    }

    onOpenChanged: if (open) selectedWindowAddress = ""

    function selectWindow(address) {
        selectedWindowAddress = (selectedWindowAddress === address) ? "" : address
    }
    function findByClass(className) {
        if (!className) return null
        var apps = DesktopEntries.applications.values || []
        for (var i = 0; i < apps.length; i++) {
            var e = apps[i]
            if (e && e.startupClass && e.startupClass === className) return e
        }
        return DesktopEntries.heuristicLookup(className) || null
    }
    function moveWindowToWorkspace(address, workspaceId) {
        var wsSelector = typeof workspaceId === "number" ? workspaceId : `'${workspaceId}'`
        Quickshell.execDetached(["hyprctl", "eval",
            `hl.dispatch(hl.dsp.window.move({ workspace = ${wsSelector}, follow = false, window = 'address:${address}' }))`])
        selectedWindowAddress = ""
    }
    function focusWorkspace(workspaceId) {
        Quickshell.execDetached(["hyprctl", "eval", `hl.dispatch(hl.dsp.focus({ workspace = ${workspaceId} }))`])
    }
    function onWorkspaceClicked(workspaceId) {
        if (selectedWindowAddress !== "") moveWindowToWorkspace(selectedWindowAddress, workspaceId)
        else focusWorkspace(workspaceId)
    }

    popupContent: Component {
        Item {
            implicitWidth:  workspacesPopup.logicalWidth
            implicitHeight: mainLayout.implicitHeight + 20

            ColumnLayout {
                id: mainLayout
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 10
                spacing: 10

                GridLayout {
                    Layout.fillWidth: true
                    columns: Math.max(2, Math.min(5, workspacesPopup.openWorkspaceCount))
                    rowSpacing: 15 * workspacesPopup.popupScale
                    columnSpacing: 15 * workspacesPopup.popupScale

                    Repeater {
                        model: workspacesPopup.allWorkspaces

                        delegate: Rectangle {
                            id: workspaceItem
                            Layout.preferredWidth: workspacesPopup.cardWidth
                            Layout.preferredHeight: workspaceContent.implicitHeight + Math.round(20 * workspacesPopup.popupScale)
                            color: Theme.color_2
                            radius: Math.round(12 * workspacesPopup.popupScale)

                            MouseArea {
                                anchors.fill: parent
                                onClicked: workspacesPopup.onWorkspaceClicked(modelData.id)
                            }

                            ColumnLayout {
                                id: workspaceContent
                                anchors.fill: parent
                                anchors.margins: 10 * workspacesPopup.popupScale
                                spacing: 8 * workspacesPopup.popupScale

                                Text {
                                    text: "Workspace " + modelData.id
                                    color: Theme.text_color
                                    font.bold: true
                                    font.pixelSize: 14 * workspacesPopup.popupScale
                                }

                                Rectangle {
                                    id: workspaceRepresent
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: width * (modelData.monitorHeight / modelData.monitorWidth)
                                    clip: true
                                    color: Theme.color_3
                                    radius: Math.round(12 * workspacesPopup.popupScale)
                                    readonly property real wsScaleFactor: width / modelData.monitorWidth
                                    readonly property int wsMonitorX: modelData.monitorX
                                    readonly property int wsMonitorY: modelData.monitorY

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: workspacesPopup.onWorkspaceClicked(modelData.id)
                                    }

                                    Repeater {
                                        model: modelData.apps
                                        delegate: Rectangle {
                                            id: windowRect
                                            color: Theme.color_1
                                            radius: Math.round(8 * workspacesPopup.popupScale)
                                            z: isSelected ? 100 : 0

                                            x: (modelData.x - workspaceRepresent.wsMonitorX) * workspaceRepresent.wsScaleFactor
                                            y: (modelData.y - workspaceRepresent.wsMonitorY) * workspaceRepresent.wsScaleFactor

                                            width:  modelData.w * workspaceRepresent.wsScaleFactor
                                            height: modelData.h * workspaceRepresent.wsScaleFactor

                                            property string windowAddress: modelData.address
                                            property bool isSelected: workspacesPopup.selectedWindowAddress === windowAddress

                                            border.width: isSelected ? 2 : 0
                                            border.color: isSelected ? Theme.accent_object : "transparent"

                                            Behavior on border.color { ColorAnimation { duration: 150 } }
                                            Behavior on border.width { NumberAnimation { duration: 150 } }

                                            Column {
                                                anchors.centerIn: parent
                                                spacing: Math.round(3 * workspacesPopup.popupScale)

                                                Image {
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    visible: windowRect.height > Math.round(30 * workspacesPopup.popupScale)
                                                    width:  Math.min(Math.round(18 * workspacesPopup.popupScale), Math.round(windowRect.height * 0.32))
                                                    height: width
                                                    source: {
                                                        var entry = workspacesPopup.findByClass(modelData.class)
                                                        return Quickshell.iconPath(entry && entry.icon ? entry.icon : "application-x-executable")
                                                    }
                                                    fillMode: Image.PreserveAspectFit
                                                    asynchronous: true
                                                }

                                                Text {
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    text: modelData.class
                                                    color: Theme.text_color
                                                    font.pixelSize: 13 * workspacesPopup.popupScale
                                                }
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                onClicked: workspacesPopup.selectWindow(windowAddress)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    spacing: 15
                    Layout.alignment: Qt.AlignHCenter

                    Row {
                        spacing: 10

                        Repeater {
                            model: [
                                { idName: "music",    label: "M" },
                                { idName: "terminal", label: "T" },
                                { idName: "special",  label: "S" }
                            ]

                            delegate: Rectangle {
                                width: 35
                                height: 35
                                color: Theme.color_2
                                radius: 10
                                border.color: workspacesPopup.selectedWindowAddress !== "" ? Theme.color_3 : Theme.color_1
                                border.width: workspacesPopup.selectedWindowAddress !== "" ? 2 : 1

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: Theme.text_color
                                    font.bold: true
                                    font.pixelSize: 14
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        if (workspacesPopup.selectedWindowAddress !== "") {
                                            workspacesPopup.moveWindowToWorkspace(workspacesPopup.selectedWindowAddress, "special:" + modelData.idName)
                                        } else {
                                            Quickshell.execDetached(["hyprctl", "eval", `hl.dispatch(hl.dsp.workspace.toggle_special("${modelData.idName}"))`])
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 2
                        Layout.preferredHeight: 25
                        color: Theme.color_3
                        radius: 1
                    }

                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 10

                        Repeater {
                            model: 9
                            delegate: Rectangle {
                                width: 35
                                height: 35
                                visible: !(workspacesPopup.workspaceAppCounts[index + 1] > 0)
                                color: Theme.color_2
                                radius: 10
                                border.color: workspacesPopup.selectedWindowAddress !== "" ? Theme.color_3 : Theme.color_1
                                border.width: workspacesPopup.selectedWindowAddress !== "" ? 2 : 1

                                Text {
                                    anchors.centerIn: parent
                                    text: index + 1
                                    color: Theme.text_color
                                    opacity: 0.6
                                    font.bold: true
                                    font.pixelSize: 14
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: workspacesPopup.onWorkspaceClicked(index + 1)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}