import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../Components/"

Component {
    id: lockSection
    ColumnLayout {
        spacing: 12
        Text {
            Layout.preferredHeight: 20 
            text: "Lock Screen" 
            font.pixelSize: 16 
            font.bold: true 
            color: Theme.text_color 
        }
        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.color_3 }
        
        Text {
            text: "Lock Screen Container"
            Layout.leftMargin: 20
            font.pixelSize: 14
            font.bold: true
            color: Theme.color_a_text
            Layout.preferredWidth: 100
        }
        Rectangle {
            Layout.preferredHeight: 100
            Layout.fillWidth: true
            Layout.leftMargin: 15
            Layout.rightMargin: 15
            color: Theme.color_2
            radius: 5
            ColumnLayout {
                anchors.fill: parent
                spacing: 5
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    RowLayout {
                        anchors.fill: parent
                        spacing: 10
                        Text { 
                            Layout.margins: 15
                            text: "Blur:" 
                            font.pixelSize: 12 
                            font.bold: true
                            color: Theme.color_a_text
                            Layout.preferredWidth: 100 
                        }
                        Rectangle {
                            Layout.preferredWidth: 22 
                            Layout.preferredHeight: 22 
                            radius: 5
                            color: Theme.color_3
                            Text {
                                anchors.centerIn: parent
                                text: "-"
                                font.pixelSize: 12
                                color: Theme.accentText("r")
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var current = SystemManager.getSetting("display.lockscreen.blur")
                                    if(current > 0.84 && current <= 1.0){
                                        var newValue = Math.round((current - 0.02) * 100) / 100;
                                        SystemManager.setSetting("display.lockscreen.blur", newValue)
                                        principalBlur.text = Math.round((newValue - 0.84) / 0.16 * 100) + "%"                                
                                    }
                                }
                            }
                        }
                        Text {
                            id: principalBlur
                            text: Math.round((SystemManager.getSetting("display.lockscreen.blur") - 0.84) / 0.16 * 100) + "%"
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.color_a_text
                            Layout.preferredWidth: 25
                            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                        }
                        Rectangle {
                            Layout.preferredWidth: 22 
                            Layout.preferredHeight: 22 
                            radius: 5
                            color: Theme.color_3
                            Text {
                                anchors.centerIn: parent
                                text: "+"
                                font.pixelSize: 12
                                color: Theme.accentText("b")
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var current = SystemManager.getSetting("display.lockscreen.blur")
                                    if(current >= 0.84 && current < 1.0){
                                        var newValue = ((current + 0.02) * 100) / 100;
                                        SystemManager.setSetting("display.lockscreen.blur", newValue)
                                        principalBlur.text = Math.round((newValue - 0.84) / 0.16 * 100) + "%"
                                    }
                                }
                            }
                        }
                    }
                }
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    RowLayout {
                        anchors.fill: parent
                        spacing: 10
                        Text { 
                            Layout.margins: 15
                            text: "Opacity:" 
                            font.pixelSize: 12 
                            font.bold: true
                            color: Theme.color_a_text
                            Layout.preferredWidth: 100 
                        }
                        Rectangle {
                            Layout.preferredWidth: 22 
                            Layout.preferredHeight: 22 
                            radius: 5
                            color: Theme.color_3
                            Text {
                                anchors.centerIn: parent
                                text: "-"
                                font.pixelSize: 12
                                color: Theme.accentText("r")
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var current = SystemManager.getSetting("display.lockscreen.opacity")
                                    if(current > 0.5 && current <= 1.0){
                                        var newValue = Math.round((current - 0.1) * 10) / 10;
                                        SystemManager.setSetting("display.lockscreen.opacity", newValue)
                                        principalOpacity.text = Math.round((newValue - 0.5) / 0.5 * 100) + "%"
                                    }
                                }
                            }
                        }
                        Text {
                            id: principalOpacity
                            text: Math.round((SystemManager.getSetting("display.lockscreen.opacity") - 0.5) / 0.5 * 100) + "%"                        
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.color_a_text
                            Layout.preferredWidth: 25
                            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                        }
                        Rectangle {
                            Layout.preferredWidth: 20 
                            Layout.preferredHeight: 20
                            radius: 5
                            color: Theme.color_3
                            Text {
                                anchors.centerIn: parent
                                text: "+"
                                font.pixelSize: 12
                                color: Theme.accentText("b")
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var current = SystemManager.getSetting("display.lockscreen.opacity")
                                    if(current >= 0.5 && current < 1.0){
                                        var newValue = Math.round((current + 0.1) * 10) / 10;
                                        SystemManager.setSetting("display.lockscreen.opacity", newValue)
                                        principalOpacity.text = Math.round((newValue - 0.5) / 0.5 * 100) + "%"
                                    }
                                }
                            }
                        }
                    }
                }
            }
            

        }
        Text {
            text: "Widgets"
            Layout.leftMargin: 20
            font.pixelSize: 14
            font.bold: true
            color: Theme.color_a_text
            Layout.preferredWidth: 100
        }
        Rectangle {
            Layout.preferredHeight: 160
            Layout.fillWidth: true
            Layout.leftMargin: 15
            Layout.rightMargin: 15
            color: Theme.color_2
            radius: 5
            ColumnLayout {
                anchors.fill: parent
                spacing: 10
                
                RowLayout {
                    Layout.leftMargin: 15
                    spacing: 10
                    Text { 
                        text: "Left Monitor:" 
                        font.pixelSize: 12 
                        font.bold: true
                        color: Theme.color_a_text
                        Layout.preferredWidth: 100 
                    }
                    Rectangle {
                        Layout.preferredWidth: 40; Layout.preferredHeight: 22; radius: 11
                        color: Theme.color_1
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var value = SystemManager.getSetting("display.lockscreen.leftLand")
                                SystemManager.setSetting("display.lockscreen.leftLand", !value)
                                if(value) {
                                    leftMonitorToggle.color = Theme.color_2
                                    leftMonitorToggle.x = 2
                                    rowNotifToggle.opacity = 0.3
                                    rowNotifToggle.enabledMa = false
                                } else {
                                    leftMonitorToggle.color = Theme.color_a_text
                                    leftMonitorToggle.x = 20
                                    rowNotifToggle.opacity = 1
                                    rowNotifToggle.enabledMa = true
                                }
                            }
                        }
                        Rectangle {
                            id: leftMonitorToggle
                            width: 18; height: 18; radius: 9
                            color: SystemManager.getSetting("display.lockscreen.leftLand") ? Theme.color_a_text : Theme.color_3
                            x: SystemManager.getSetting("display.lockscreen.leftLand") ? 20 : 2
                            anchors.verticalCenter: parent.verticalCenter
                            Behavior on x { NumberAnimation { duration: 150 } }
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }
                }
                RowLayout {
                    id: rowNotifToggle
                    property bool enabledMa: SystemManager.getSetting("display.lockscreen.leftLand")
                    opacity: SystemManager.getSetting("display.lockscreen.leftLand") ? 1 : 0.3
                    Layout.leftMargin: 45
                    spacing: 10
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                    Text { 
                        text: "Notifications:" 
                        font.pixelSize: 12 
                        font.bold: true
                        color: Theme.color_a_text
                        Layout.preferredWidth: 100 
                    }
                    Rectangle {
                        Layout.preferredWidth: 40; Layout.preferredHeight: 22; radius: 11
                        color: Theme.color_1
                        MouseArea {
                            id: maNotifToggle
                            enabled: rowNotifToggle.enabledMa
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var value = SystemManager.getSetting("display.lockscreen.notifications")
                                SystemManager.setSetting("display.lockscreen.notifications", !value)
                                if(value) {
                                    notificationsToggle.color = Theme.color_2
                                    notificationsToggle.x = 2
                                } else {
                                    notificationsToggle.color = Theme.color_a_text
                                    notificationsToggle.x = 20
                                }
                            }
                        }
                        Rectangle {
                            id: notificationsToggle
                            width: 18; height: 18; radius: 9
                            color: SystemManager.getSetting("display.lockscreen.notifications") ? Theme.color_a_text : Theme.color_3
                            x: SystemManager.getSetting("display.lockscreen.notifications") ? 20 : 2
                            anchors.verticalCenter: parent.verticalCenter
                            Behavior on x { NumberAnimation { duration: 150 } }
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }
                }
                RowLayout {
                    Layout.leftMargin: 15
                    spacing: 10
                    Text { 
                        text: "Right Monitor:" 
                        font.pixelSize: 12
                        font.bold: true 
                        color: Theme.color_a_text
                        Layout.preferredWidth: 100 
                    }
                    Rectangle {
                        Layout.preferredWidth: 40; Layout.preferredHeight: 22; radius: 11
                        color: Theme.color_1
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var value = SystemManager.getSetting("display.lockscreen.rightLand")
                                SystemManager.setSetting("display.lockscreen.rightLand", !value)
                                if(value) {
                                    rightMonitorToggle.color = Theme.color_2
                                    rightMonitorToggle.x = 2
                                } else {
                                    rightMonitorToggle.color = Theme.color_a_text
                                    rightMonitorToggle.x = 20
                                }
                            }
                        }
                        Rectangle {
                            id: rightMonitorToggle
                            width: 18; height: 18; radius: 9
                            color: SystemManager.getSetting("display.lockscreen.rightLand") ? Theme.color_a_text : Theme.color_3
                            x: SystemManager.getSetting("display.lockscreen.rightLand") ? 20 : 2
                            anchors.verticalCenter: parent.verticalCenter
                            Behavior on x { NumberAnimation { duration: 150 } }
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }
                }
                RowLayout {
                    Layout.leftMargin: 15
                    spacing: 10
                    Text { 
                        text: "Multimedia:" 
                        font.pixelSize: 12
                        font.bold: true 
                        color: Theme.color_a_text
                        Layout.preferredWidth: 100 
                    }
                    Rectangle {
                        Layout.preferredWidth: 40; Layout.preferredHeight: 22; radius: 11
                        color: Theme.color_1
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var value = SystemManager.getSetting("display.lockscreen.mediaLand")
                                SystemManager.setSetting("display.lockscreen.mediaLand", !value)
                                if(value) {
                                    mediaMonitorToggle.color = Theme.color_2
                                    mediaMonitorToggle.x = 2
                                } else {
                                    mediaMonitorToggle.color = Theme.color_a_text
                                    mediaMonitorToggle.x = 20
                                }
                            }
                        }
                        Rectangle {
                            id: mediaMonitorToggle
                            width: 18; height: 18; radius: 9
                            color: SystemManager.getSetting("display.lockscreen.mediaLand") ? Theme.color_a_text : Theme.color_3
                            x: SystemManager.getSetting("display.lockscreen.mediaLand") ? 20 : 2
                            anchors.verticalCenter: parent.verticalCenter
                            Behavior on x { NumberAnimation { duration: 150 } }
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }
                }
            }
        }
        
    }
}