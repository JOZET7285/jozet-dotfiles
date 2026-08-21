import Jozet.System 1.0
import QtQuick
import QtQuick.Layouts
import "../Components/"
import "../Modules/Network"

BasePrincipalPopup {
    id: networkPopup
    popupName: "network"

    property string selectedConnectionType: "auto"
    property var connection: SystemManager.ethernetInfo.status == "up" ? SystemManager.ethernetInfo : SystemManager.wifiInfo

    onSelectedConnectionTypeChanged: {
        if (selectedConnectionType === "ethernet") connection = SystemManager.ethernetInfo
        else if (selectedConnectionType === "wifi") { connection = SystemManager.wifiInfo; SystemManager.scanNetworks(); }
        else connection = SystemManager.ethernetInfo.status == "up" ? SystemManager.ethernetInfo : SystemManager.wifiInfo
    }
    
    onOpenChanged: {
        if (connection.type === "wifi" && open) {
            SystemManager.scanNetworks();
        }
    }

    popupContent: Component {
        Item {
            width: networkPopup.width
            height: networkPopup.connection.type === "wifi" ? (networkPopup.connection.status === "up" ? 550 : 150) : (networkPopup.connection.status === "up" ? 220 : 120)
            Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.InOutQuad } }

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