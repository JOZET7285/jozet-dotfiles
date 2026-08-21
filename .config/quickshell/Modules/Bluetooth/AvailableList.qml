import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../Components/"

Item {
    id: availableList
    Layout.preferredHeight: heightItem
    Layout.fillHeight: true
    
    property var listDevices: SystemManager.availableBluetoothDevices
    property var availableModel: listDevices.filter(d => !d.connected)
    
    readonly property int count: availableModel.length
    property int heightItem: Math.max(Math.min(count * 55, 230), 60)
    property string connectingAddress: ""

    Connections {
        target: SystemManager
        function onBluetoothChanged() { listDevices = SystemManager.availableBluetoothDevices }
    }

    Timer {
        id: connectionTimeout
        interval: 7000
        repeat: false
        onTriggered: {
            availableList.connectingAddress = ""
        }
    } 

    Text {
        visible: availableList.count === 0
        text: "No devices available"
        color: Theme.light_4
        font.italic: true
        anchors.centerIn: parent 
    }
    
    ListView {
        id: listView
        anchors.fill: parent
        clip: true
        model: availableList.availableModel
        spacing: 5

        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
        }
    
        delegate: Button {
            property var device: modelData
            property bool isConnecting: availableList.connectingAddress === device.address
            property bool isPaired: device.paired
            opacity: hovered ? 0.7 : 1.0
            width: listView.width - 15 
            height: 50
            enabled: !isConnecting && availableList.connectingAddress === ""

            Behavior on opacity { NumberAnimation { duration: 150 } }

            contentItem: RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 4

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    RowLayout {
                        Rectangle {
                            visible: isPaired
                            Layout.preferredHeight: 6
                            Layout.preferredWidth: 6
                            color: Theme.color_a_text
                            radius: 3
                        }

                        Text {
                            id: deviceName
                            Layout.fillWidth: true
                            text: isConnecting ? "Connecting..." : (device.name || "Unknown")
                            color: isPaired ? Theme.color_a_text : Theme.text_color
                            wrapMode: Text.Wrap
                            font.bold: true
                            maximumLineCount: 2
                            width: parent.width
                            elide: Text.ElideRight
                            font.pixelSize: 12
                        }
                    }
                    
                    Text {
                        text: device.address
                        color: Theme.text_color_secondary
                        font.pixelSize: 10
                    }
                }

                BusyIndicator {
                    visible: isConnecting
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 20
                    Layout.preferredHeight: 20
                }
                
                Rectangle {
                    visible: !isConnecting && isPaired
                    Layout.preferredWidth: 30
                    Layout.preferredHeight: 30
                    Layout.alignment: Qt.AlignRight
                    color: dispairBtn.containsMouse ? Theme.color_r_solid : Theme.color_3_solid
                    radius: 4
                    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.InOutQuad } }
                    
                    Text {
                        text: "✕"
                        color: Theme.text_color
                        anchors.centerIn: parent
                    }
                    MouseArea {
                        id: dispairBtn
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            SystemManager.forgetBluetooth(modelData.address)
                        }
                    }
                }
            }

            background: Rectangle {
                color: isConnecting ? Theme.color_a_text : Theme.color_2 
                border.color: isConnecting ? Theme.color_a_text : Theme.color_1
                border.width: isConnecting ? 2 : 1
                radius: 8
                opacity: enabled ? 1.0 : 0.5
            }

            onClicked: {
                if (!isConnecting) {
                    availableList.connectingAddress = device.address
                    SystemManager.connectBluetooth(device.address)
                    connectionTimeout.start()
                }
            }
        }
    }
}