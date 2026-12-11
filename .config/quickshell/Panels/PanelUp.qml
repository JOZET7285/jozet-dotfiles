import QtQuick
import QtQuick.Layouts
import "../Components"

Item {
    id: panelUp

    property string monitorName: ""
    property var islands: [
        { 
            id: "center", 
            behaviorMode: "static", 
            items: [
                "apps",
                "workspaces",
                "spacer", 
                "clock", 
                "separator",
                "date", 
                "weather", 
                "spacer", 
                "network", 
                "bluetooth",
                "volume",
                "energy",
                "power"
            ] 
        }
    ]
    property var panel: ({ edge: "top", orientation: Qt.Horizontal, screen: null, panelFill: true })

    RowLayout {
        anchors.fill: parent
        spacing: 6

        Repeater {
            model: panelUp.islands

            delegate: BaseIsland {
                required property var modelData
                readonly property var islandCfg: modelData

                islandConfig: islandCfg
                panelContext: panelUp.panel

                Repeater {
                    model: islandCfg.items || []

                    delegate: Loader {
                        required property var modelData
                        readonly property string itemKey: String(modelData)
                        Layout.fillWidth: itemKey === "spacer"

                        source: {
                            if (itemKey === "apps") return "../Pills/AppsPill.qml"
                            if (itemKey === "workspaces") return "../Pills/WorkspacesPill.qml"
                            if (itemKey === "clock") return "../Pills/ClockPill.qml"
                            if (itemKey === "date") return "../Pills/CalendarPill.qml"
                            if (itemKey === "weather") return "../Pills/WeatherPill.qml"
                            if (itemKey === "network") return "../Pills/NetworkPill.qml"
                            if (itemKey === "bluetooth") return "../Pills/BluetoothPill.qml"
                            if (itemKey === "volume") return "../Pills/VolumePill.qml"
                            if (itemKey === "energy") return "../Pills/EnergyPill.qml"
                            if (itemKey === "power") return "../Pills/PowerPill.qml"
                            if (itemKey === "separator") return "../Components/Separator.qml"
                            if (itemKey === "spacer") return "../Components/Spacer.qml"
                            return ""
                        }
                        onLoaded: {
                            if (!item) return
                            if ("monitorName" in item) {
                                item.monitorName = Qt.binding(() => panelUp.monitorName)
                            }
                            if (itemKey === "separator") {
                                item.orientation = Qt.Vertical
                            }
                        }
                    }
                }
            }
        }
    }
}