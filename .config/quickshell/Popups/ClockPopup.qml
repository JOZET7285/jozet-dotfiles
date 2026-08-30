import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Components/"
import "../Modules/Clock"

BasePopupBottom {
    id: clockPopup
    customWidth: 600
    customHeight: 400
    ipcTarget: "clockPopup-" + modelData.name

    popupContent: Component {
        Item {
            id: popupRoot
            anchors.fill: parent

            property var sections: [
                ["Alarm", "\uf0f3", alarmSection],
                ["Chronometer", "\uf2f1", chronometerSection],
                ["Timer", "\uf254", timerSection]
            ]
            property int section: 0

            function currentSection() {
                if (section < 0 || section >= sections.length)
                    return null
                return sections[section][2]
            }

            Item {
                anchors.fill: parent

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Loader {
                            anchors.fill: parent
                            anchors.margins: 5
                            sourceComponent: popupRoot.currentSection()
                        }
                    }
                    RowLayout {
                        Repeater {
                            model: popupRoot.sections
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 30
                                color: Theme.color_2
                                radius: 5
                                border.color: index === popupRoot.section ? Theme.accent_object : Theme.color_1

                                Behavior on border.color { ColorAnimation { duration: 150 } }

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData[1] + "  " + modelData[0]
                                    font.bold: true
                                    color: index === popupRoot.section ? Theme.accent_text : Theme.text_color
                                    Behavior on color { ColorAnimation { duration: 150 } }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        popupRoot.section = index
                                    }
                                }
                            }
                        }
                    }
                }
            }

            AlarmSection { id: alarmSection }
            ChronometerSection { id: chronometerSection }
            TimerSection { id: timerSection }
        }
    }
}
