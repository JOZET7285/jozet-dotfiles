import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../Components/"
import Jozet.System 1.0

Row {
    id: root
    spacing: 6
    property int workspaceCount: 10
    property string monitorName: ""
    property var focusedMonitor: {
        var name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
        var monitors = SystemManager.workspaces || []
        for (var i = 0; i < monitors.length; i++) {
            if (monitors[i].name === name) return monitors[i]
        }
        return monitors.length > 0 ? monitors[0] : null
    }
    property string focusedMonitorName: focusedMonitor ? focusedMonitor.name : ""

    property bool compactMode: SystemManager.getSetting("theme.panel.compact")

    property bool isSpecialActive: !!(focusedMonitor && focusedMonitor.specialWorkspace && focusedMonitor.specialWorkspace.active)
    property int activeWorkspaceId: focusedMonitor && focusedMonitor.activeWorkspace ? focusedMonitor.activeWorkspace.id : 1
    property string activeSpecialName: focusedMonitor && focusedMonitor.specialWorkspace ? focusedMonitor.specialWorkspace.name : ""

    Connections {
        target: SystemManager
        function onRiceSettingsChanged() {
            compactMode = SystemManager.getSetting("theme.panel.compact") === true
        }
    }

    function monitorOfWorkspaceIn(wsId, monitors) {
        for (var m = 0; m < monitors.length; m++) {
            var mon = monitors[m]
            var wss = mon.workspaces || []
            for (var w = 0; w < wss.length; w++) {
                if (wss[w].id === wsId) return mon
            }
            if (mon.activeWorkspace && mon.activeWorkspace.id === wsId) return mon
        }
        return null
    }

    function workspaceHasWindowsIn(wsId, monitors) {
        for (var m = 0; m < monitors.length; m++) {
            var wss = monitors[m].workspaces || []
            for (var w = 0; w < wss.length; w++) {
                if (wss[w].id === wsId) return true
            }
        }
        return false
    }

    function toRomanNumber (number){
        const romanNumerals = {
            1: "I", 2: "II", 3: "III", 4: "IV", 5: "V",
            6: "VI", 7: "VII", 8: "VIII", 9: "IX", 10: "X"
        };
        return romanNumerals[number] || number.toString();
    }

    Repeater {
        model: root.workspaceCount

        Rectangle {
            required property int index  
            property int wsId: index + 1

            property var ownerMonitor: {
                var monitors = SystemManager.workspaces || []
                return root.monitorOfWorkspaceIn(wsId, monitors)
            }
            property bool onOtherMonitor: ownerMonitor && ownerMonitor.name !== root.focusedMonitorName
            property bool hasWindows: {
                var monitors = SystemManager.workspaces || []
                return root.workspaceHasWindowsIn(wsId, monitors)
            }
            property bool isActive: wsId === root.activeWorkspaceId

            visible: !root.isSpecialActive && (root.compactMode ? (isActive || hasWindows) : true)

            width: isActive ? 25 : 10
            height: 10
            radius: 5
            color: onOtherMonitor
                ? Theme.color_3
                : (isActive ? Theme.color_a_text : (hasWindows ? Theme.light_4 : "transparent"))
            border {
                width: onOtherMonitor ? 1 : (hasWindows ? 0 : 1)
                color: onOtherMonitor ? Theme.color_3 : Theme.light_4
            }
            opacity: onOtherMonitor ? 0.45 : 1.0

            Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutQuad } }
            Behavior on color { ColorAnimation { duration: 250 } }
            Behavior on opacity { NumberAnimation { duration: 250 } }
            
            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: Quickshell.execDetached(["hyprctl", "dispatch", "workspace " + wsId])
            }

            Text {
                anchors.centerIn: parent
                text: toRomanNumber(wsId)
                font.pixelSize: 10
                color: Theme.isDark ? Theme.dark_1 : Theme.light_1
                font.bold: true
                visible: isActive
            }
        }
    }

    Repeater {
        model: [
            { cmdName: "music", label: "M" },
            { cmdName: "terminal", label: "T" },
            { cmdName: "special", label: "S" } 
        ]
        
        Rectangle {
            required property var modelData
            
            property bool isActive: root.activeSpecialName === "special:" + modelData.cmdName || root.activeSpecialName === modelData.cmdName
            
            visible: root.isSpecialActive && (root.compactMode ? isActive : true)
            
            width: isActive ? 25 : 10
            height: 10
            radius: 5
            color: isActive ? Theme.color_a_text : Theme.light_4
            border {
                width: isActive ? 0 : 1
                color: Theme.light_4
            }

            Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutQuad } }
            Behavior on color { ColorAnimation { duration: 250 } } 
            
            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: Quickshell.execDetached(["hyprctl", "dispatch", "togglespecialworkspace " + modelData.cmdName])
            }

            Text {
                anchors.centerIn: parent
                text: modelData.label
                font.pixelSize: 10
                color: Theme.isDark ? Theme.dark_1 : Theme.light_1
                font.bold: true
                visible: isActive
            }
        }
    }
}
