import Jozet.System 1.0
import QtQuick
import QtQuick.Layouts
import "../Components/"
import "../Modules/Network"

BasePopup {
    id: networkPopup

    popupId: "network"

    property string selectedConnectionType: "auto"
    readonly property var connection:
        selectedConnectionType === "ethernet" ? SystemManager.ethernetInfo
    : selectedConnectionType === "wifi"     ? SystemManager.wifiInfo
    : (SystemManager.ethernetInfo.status === "up" ? SystemManager.ethernetInfo : SystemManager.wifiInfo)

    onSelectedConnectionTypeChanged: if (selectedConnectionType === "wifi") SystemManager.scanNetworks()

    function availableListHeight() {
        if (connection.type !== "wifi" || connection.status === "up")
            return 0
        var raw = SystemManager.availableNetworks
        var n = raw ? raw.length : 0
        if (n === 0) return 0
        return Math.min(n * 43 + (n - 1) * 8, 350)
    }

    onOpenChanged: {
        if (connection.type === "wifi" && open) {
            SystemManager.scanNetworks();
        }
    }

    popupContent: Component {
        Item {
            implicitWidth: networkPopup.width
            implicitHeight: {
                if (connection.type === "wifi" && connection.status === "up")
                    return 560
                if (connection.type === "ethernet")
                    return connection.status === "up" ? 220 : 120
                return 20 + 22 + 45 + 2 * 10 + networkPopup.availableListHeight()
            }
            Behavior on implicitHeight { NumberAnimation { duration: 180; easing.type: Easing.InOutQuad } }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 10
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 22
                    RowLayout {
                        anchors.fill: parent
                        Text {
                            text: "Network"
                            color: Theme.text_color
                            font.pixelSize: 15
                            font.bold: true
                        }
                        NetworkActiveBtn {
                            id: activeNetBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            connection: networkPopup.connection
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: infoConnection.implicitHeight + 10
                    color: Theme.color_2
                    radius: 15
                    visible: connection.status === "up"
                    NetworkDetails {
                        id: infoConnection
                        anchors.fill: parent
                        anchors.centerIn: parent
                        connection: networkPopup.connection
                    }
                }

                NetworkAvailableList {
                    id: wifiAvailableNets
                    connection: networkPopup.connection
                }

                NetworkTypeToggle {
                    id: typeToggleBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 45
                    connection: networkPopup.connection
                    onConnectionTypeChanged: function(type) {
                        networkPopup.selectedConnectionType = type;
                    }
                }
            }
        }
    }
}