import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Components"

BasePopup {
    id: tempPopup
    customWidth: 300
    customHeight: 520

    popupContent: Component {
        Item {
            id: tempRoot
            anchors.fill: parent

            ListModel {
                id: sensorModel
            }

            function updateSensors() {
                var list = SystemManager.sensorTemperatures || []
                var count = Math.min(list.length, 5)
                for (var i = 0; i < count; i++) {
                    var entry = { name: list[i].name, temperature: list[i].temperature }
                    if (i < sensorModel.count) sensorModel.set(i, entry)
                    else sensorModel.append(entry)
                }
                while (sensorModel.count > count) sensorModel.remove(sensorModel.count - 1)
            }

            Component.onCompleted: updateSensors()

            Connections {
                target: SystemManager
                function onSensorTemperaturesChanged() {
                    tempRoot.updateSensors()
                }
            }

            GridView {
                id: mainLayout
                width: 300
                height: 500
                model: sensorModel
                clip: true
                
                cellWidth: 140
                cellHeight: 240
                
                delegate: Item {
                    width: mainLayout.cellWidth
                    height: mainLayout.cellHeight
                    Rectangle {
                        anchors.fill: parent
                        color: Theme.color_2
                        anchors.margins: 5  
                        radius: 5                 
                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 4
                            Text {
                                text: model.name
                                Layout.preferredHeight: 20
                                Layout.alignment: Qt.AlignHCenter
                                font.bold: true
                                color: Theme.accent_text
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad }}
                            }
                        

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.leftMargin: 20
                                Layout.rightMargin: 20
                                radius: 30
                                color: Theme.color_1
                                clip: true  

                                Rectangle {
                                    anchors {
                                        bottom: parent.bottom
                                        left: parent.left
                                        right: parent.right
                                    }
                                    height: (parent.height / 120) * model.temperature
                                    bottomLeftRadius: 30
                                    bottomRightRadius: 30
                                    topLeftRadius: (30 / 200) * model.temperature
                                    topRightRadius: (30 / 200) * model.temperature

                                    color: {
                                        if (model.temperature < 75) return Theme.accent_object
                                        if (model.temperature < 85) return Theme.color_o_text
                                        else return Theme.color_r_text
                                    }
                                }
                                Text {
                                    text: "\uf2c9"
                                    font.pixelSize: 30
                                    anchors.centerIn: parent
                                    color: Theme.text_color
                                }
                            }

                            Text {
                                Layout.preferredHeight: 20
                                Layout.alignment: Qt.AlignHCenter
                                text: model.temperature + "°C"
                                color: {
                                    if (model.temperature < 75) return Theme.text_color
                                    if (model.temperature < 85) return Theme.color_o_text
                                    return Theme.color_r_text
                                }
                                opacity: 0.6
                                font.pixelSize: 12
                                Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad }}
                            }
                        }
                    }
                }
            }
        }
        
    }
}