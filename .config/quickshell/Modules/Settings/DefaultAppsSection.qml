import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../../Components/"

Component {
    id: applicationsSection

    ScrollView { 
        id: control
        padding: 5 
        clip: true
        ColumnLayout {
            id: content
            width: control.availableWidth
            spacing: 8

            readonly property var wmClassOverrides: ({
                "nautilus": "org.gnome.Nautilus",
                "gnome-text-editor": "org.gnome.TextEditor",
                "gnome-calculator": "org.gnome.Calculator",
                "gnome-terminal": "org.gnome.Terminal"
            })

            function resolveWmClass(app, cleanExec) {
                let binary = cleanExec.split(" ")[0]
                if (content.wmClassOverrides[binary]) {
                    return content.wmClassOverrides[binary]
                }
                return app.startupWMClass || binary
            }

            readonly property var appTypes: [
                {
                    key: "system.apps.browser",
                    label: "Browser",
                    match: function(app) {
                        return app.categories && app.categories.includes("WebBrowser")
                    }
                },
                {
                    key: "system.apps.file_manager",
                    label: "File Manager",
                    match: function(app) {
                        return app.categories && app.categories.includes("FileManager")
                    }
                },
                {
                    key: "system.apps.music_player",
                    label: "Music Player",
                    match: function(app) {
                        return app.categories
                            && app.categories.includes("Player")
                            && (app.categories.includes("Audio") || app.categories.includes("AudioVideo"))
                    }
                },
                {
                    key: "system.apps.video_player",
                    label: "Video Player",
                    match: function(app) {
                        return app.categories
                            && app.categories.includes("Player")
                            && app.categories.includes("Video")
                    }
                },
                {
                    key: "system.apps.document_viewer",
                    label: "Documents",
                    match: function(app) {
                        return app.categories
                            && app.categories.includes("Viewer")
                            && !app.categories.includes("Graphics")
                            && !app.categories.includes("AudioVideo")
                            && !app.categories.includes("Video")
                    }
                },
                {
                    key: "system.apps.image_viewer",
                    label: "Images",
                    match: function(app) {
                        return app.categories
                            && app.categories.includes("Graphics")
                    }
                },
                {
                    key: "system.apps.terminal",
                    label: "Terminal",
                    match: function(app) {
                        return app.categories && app.categories.includes("TerminalEmulator")
                    }
                },
                {
                    key: "system.apps.editor",
                    label: "Editor",
                    match: function(app) {
                        return app.categories && app.categories.includes("TextEditor")
                    }
                }
            ]

            function stripExecArgs(exec) {
                if (!exec) return ""
                let cleaned = exec.replace(/%[fFuUdDnNickvm]/g, "")
                cleaned = cleaned.replace(/\s+/g, " ").trim()
                return cleaned
            }

            Text {
                text: "Default Apps"
                font.pixelSize: 16
                font.bold: true
                color: Theme.text_color
            }
            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.color_3 }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: defaultAppsColumn.implicitHeight + 10
                Layout.leftMargin: 15
                Layout.rightMargin: 15
                color: Theme.color_2
                radius: 4

                ColumnLayout {
                    id: defaultAppsColumn
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 8

                    Repeater {
                        model: content.appTypes

                        delegate: RowLayout {
                            Layout.fillWidth: true
                            Layout.leftMargin: 20
                            Layout.rightMargin: 20
                            spacing: 10

                            required property var modelData

                            Text {
                                text: modelData.label
                                font.pixelSize: 12
                                font.bold: true
                                color: Theme.text_color
                                verticalAlignment: Text.AlignVCenter
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                            }

                            Column {
                                id: selectColumn
                                Layout.preferredWidth: 180
                                spacing: 3

                                readonly property var matchingApps: [...DesktopEntries.applications.values]
                                    .filter(app => app.name && !app.noDisplay && modelData.match(app))
                                    .sort((a, b) => a.name.localeCompare(b.name))

                                property var appEntry: SystemManager.getSetting(modelData.key) || {}
                                property string savedValue: appEntry.exec || ""
                                property string savedWmClass: appEntry.wm_class || ""

                                readonly property var activeApp: {
                                    for (let i = 0; i < matchingApps.length; i++) {
                                        let a = matchingApps[i]
                                        let execStr = content.stripExecArgs(a.execString ?? a.command ?? "")
                                        if (execStr === savedValue) return a
                                    }
                                    return null
                                }

                                readonly property string activeLabel: activeApp ? activeApp.name : (savedValue || "None")

                                property bool menuOpen: false

                                function setApp(app) {
                                    let rawExec = app.execString ?? app.command ?? ""
                                    let cleanExec = content.stripExecArgs(rawExec)
                                    let wmClass = content.resolveWmClass(app, cleanExec)

                                    let entry = { exec: cleanExec, wm_class: wmClass }
                                    SystemManager.setSetting(modelData.key, entry)

                                    selectColumn.appEntry = entry
                                    selectColumn.savedValue = cleanExec
                                    selectColumn.savedWmClass = wmClass
                                    selectColumn.menuOpen = false
                                }
                                Connections {
                                    target: SystemManager
                                    function onRiceSettingsChanged() {
                                        let entry = SystemManager.getSetting(modelData.key) || {}
                                        selectColumn.appEntry = entry
                                        selectColumn.savedValue = entry.exec || ""
                                        selectColumn.savedWmClass = entry.wm_class || ""
                                    }
                                }

                                Rectangle {
                                    width: selectColumn.width
                                    height: 30
                                    radius: 5
                                    color: Theme.color_3
                                    border.color: selectMa.containsMouse && !selectColumn.menuOpen ? Theme.color_a_text : Theme.color_3
                                    border.width: 1

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 8
                                        spacing: 6

                                        IconImage {
                                            source: selectColumn.activeApp ? Quickshell.iconPath(selectColumn.activeApp.icon, true) : ""
                                            implicitWidth: 16
                                            implicitHeight: 16
                                            visible: !!selectColumn.activeApp
                                        }
                                        Text {
                                            text: selectColumn.activeLabel
                                            font.pixelSize: 11
                                            color: Theme.text_color
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            text: "\uf0d7"
                                            font.pixelSize: 10
                                            color: Theme.text_color
                                            rotation: selectColumn.menuOpen ? 180 : 0
                                            Behavior on rotation { NumberAnimation { duration: 120 } }
                                        }
                                    }

                                    MouseArea {
                                        id: selectMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: selectColumn.menuOpen = !selectColumn.menuOpen
                                    }
                                }

                                Item {
                                    id: optionsContainer
                                    width: selectColumn.width
                                    clip: true
                                    enabled: selectColumn.menuOpen
                                    height: selectColumn.menuOpen
                                        ? optionsRepeater.count * 26 + Math.max(0, optionsRepeater.count - 1) * 3
                                        : 0
                                    Behavior on height { 
                                        SpringAnimation { 
                                            spring: 3.0
                                            damping: 0.25
                                            mass: 1.0 
                                        } 
                                    }

                                    Repeater {
                                        id: optionsRepeater
                                        model: selectColumn.matchingApps

                                        delegate: Rectangle {
                                            required property var modelData
                                            required property int index

                                            width: optionsContainer.width
                                            height: 26
                                            y: index * 29
                                            radius: 4
                                            color: optionMa.containsMouse ? Theme.color_4 : Theme.color_1
                                            border.color: selectColumn.activeApp === modelData ? Theme.color_a_text : "transparent"
                                            border.width: 1

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 10
                                                anchors.rightMargin: 8
                                                spacing: 6

                                                IconImage {
                                                    source: Quickshell.iconPath(modelData.icon, true)
                                                    implicitWidth: 14
                                                    implicitHeight: 14
                                                }
                                                Text {
                                                    text: modelData.name
                                                    font.pixelSize: 11
                                                    font.bold: selectColumn.activeApp === modelData
                                                    color: selectColumn.activeApp === modelData ? Theme.color_a_text : Theme.text_color
                                                    Layout.fillWidth: true
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            MouseArea {
                                                id: optionMa
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: selectColumn.setApp(modelData)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Item { Layout.fillHeight: true }
        }
    }
}