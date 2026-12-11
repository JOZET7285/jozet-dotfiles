import QtQuick
import "../Components"
import Jozet.System 1.0

BasePill {
    id: networkPill

    popupId: "network"

    property var connection:
    SystemManager.ethernetInfo.status == "up"
        ? SystemManager.ethernetInfo
        : SystemManager.wifiInfo

    icon: (connection.type == "ethernet" ? "\uf0e8" : connection.type == "wifi" ? "\uf1eb" : "\uf127")
    color_icon: connection.type == "unknown" ? Theme.color_r : active ? Theme.color_1 : Theme.text_color
    text: Theme.compactMode ? "" : connection.name !== "" ? connection.name : (connection.type == "ethernet" ? "Ethernet" : connection.type == "wifi" ? "Wi-Fi" : "No connection")
    color_text: connection.type == "unknown" ? Theme.color_r : active ? Theme.color_1 : Theme.accent_text

    activeColor: Theme.accent_object

}