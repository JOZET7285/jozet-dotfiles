import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../Components/"
import "../Modules/Bluetooth"
import Jozet.System 1.0

BasePopup {
    id: bluetoothPopup
    popupId: "bluetooth"

    property string connectingAddress: ""
    property bool scanning: false

    popupContent: Component {
        Item {
            implicitWidth: 400
            implicitHeight: Math.max(connectedListView.Layout.preferredHeight + availableList.heightItem + 140, 150)
            Behavior on implicitHeight { 
                NumberAnimation { duration: 180; easing.type: Easing.InOutQuad } 
            }

            Component.onCompleted: {
                if (!bluetoothPopup.scanning) {
                    SystemManager.scanBluetooth(true)
                    bluetoothPopup.scanning = true
                }
            }
            Component.onDestruction: {
                if (bluetoothPopup.scanning) {
                    SystemManager.scanBluetooth(false)
                    bluetoothPopup.scanning = false
                }
            }

            ColumnLayout {
                id: mainLayout
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 10
                spacing: 10

                Label {
                    text: "Connected"
                    color: Theme.text_color
                    font.bold: true
                    font.pixelSize: 16
                }

                Text {
                    visible: connectedListView.count === 0
                    text: "No connected devices"
                    color: Theme.text_color_secondary
                    font.italic: true
                    Layout.fillWidth: true
                }

                ListView {
                    id: connectedListView
                    Layout.fillWidth: true
                    visible: count > 0 
                    readonly property var connectedList: SystemManager.availableBluetoothDevices.filter(d => d.connected)
                    readonly property int count: connectedList.filter(d => d.connected).length
                    
                    Layout.preferredHeight: Math.min(count * 58, 300)
                    
                    clip: true
                    model: connectedList
                    spacing: 8

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                    }

                    delegate: Rectangle {
                        width: connectedListView.width - 15
                        height: 50
                        color: Theme.color_2
                        radius: 8
                        clip: true

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 8

                            Rectangle {
                                width: 10
                                height: 10
                                radius: 5
                                color: Theme.accent_object
                            }

                            Column {
                                Layout.fillWidth: true
                                Text {
                                    text: modelData.name || "Device"
                                    color: Theme.text_color
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                                Text {
                                    text: modelData.address
                                    color: Theme.text_color_secondary
                                    font.pixelSize: 10
                                }
                            }

                            Button {
                                Layout.preferredWidth: 30
                                Layout.preferredHeight: 30
                                text: "✕"
                                contentItem: Text {
                                    text: parent.text
                                    color: Theme.text_color
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    color: parent.hovered ? Theme.color_r_solid : Theme.color_3_solid
                                    radius: 4
                                    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.InOutQuad } }
                                }
                                onClicked: {
                                    SystemManager.disconnectBluetooth(modelData.address)
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Theme.color_3_solid
                }
                
                Text {
                    text: "Availables"
                    color: Theme.text_color
                    Layout.fillWidth: true
                    font.bold: true
                    font.pointSize: 11
                }

                AvailableList { 
                    id: availableList
                    Layout.fillWidth: true
                    connectingAddress: bluetoothPopup.connectingAddress
                    onConnectingAddressChanged: bluetoothPopup.connectingAddress = connectingAddress                
                }
            }
        }
    }
}