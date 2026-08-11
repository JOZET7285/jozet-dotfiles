import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../Components"

Component {
    id: chronometerSection
    Item {
        anchors.fill: parent

        function formatTime(ms) {
            const h = Math.floor(ms / 3600000);
            const m = Math.floor((ms % 3600000) / 60000);
            const s = Math.floor((ms % 60000) / 1000);
            const cs = Math.floor((ms % 1000) / 10);
            function pad(n) {
                return n < 10 ? "0" + n : n;
            }
            return (h > 0 ? pad(h) + ":" : "") + pad(m) + ":" + pad(s) + "." + pad(cs);
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 12

            Text {
                text: "Chronometer"
                font.bold: true
                font.pixelSize: 14
                color: Theme.color_a_text
            }

            Item {
                Layout.fillHeight: true
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: formatTime(SystemManager.chronoElapsedMs)
                font.pixelSize: 46
                font.bold: true
                color: Theme.text_color
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 12

                Rectangle {
                    Layout.preferredWidth: 90
                    Layout.preferredHeight: 34
                    radius: 6
                    opacity: SystemManager.chronoRunning ? 1 : 0.5
                    color: Theme.color_3

                    Text {
                        anchors.centerIn: parent
                        text: "Lap"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.text_color
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: SystemManager.chronoRunning
                        onClicked: SystemManager.chronoLap()
                    }

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 150
                        }
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 110
                    Layout.preferredHeight: 34
                    radius: 6
                    color: SystemManager.chronoRunning ? Theme.color_b : Theme.color_g

                    Text {
                        anchors.centerIn: parent
                        text: SystemManager.chronoRunning ? "Pause" : "Start"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.dark_1_solid
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: SystemManager.chronoToggle()
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 90
                    Layout.preferredHeight: 34
                    radius: 6
                    color: Theme.color_3

                    Text {
                        anchors.centerIn: parent
                        text: "Reset"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.text_color
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: SystemManager.chronoReset()
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "Press Lap to record times"
                font.pixelSize: 12
                color: Theme.text_color_secondary
                visible: SystemManager.chronoLaps.length === 0
            }

            ListView {
                Layout.fillWidth: true
                Layout.preferredHeight: 130
                spacing: 4
                clip: true
                model: SystemManager.chronoLaps

                delegate: Rectangle {
                    width: ListView.view.width
                    height: 26
                    radius: 4
                    color: Theme.color_2

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10

                        Text {
                            text: "Lap " + (index + 1)
                            font.pixelSize: 12
                            color: Theme.text_color_secondary
                        }

                        Text {
                            Layout.alignment: Qt.AlignRight
                            text: formatTime(modelData)
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.color_a_text
                        }
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }
}
