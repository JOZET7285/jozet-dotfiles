import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../Components"

Component {
    id: timerSection
    Item {
        anchors.fill: parent

        function formatTime(ms) {
            const h = Math.floor(ms / 3600000);
            const m = Math.floor((ms % 3600000) / 60000);
            const s = Math.floor((ms % 60000) / 1000);
            function pad(n) {
                return n < 10 ? "0" + n : n;
            }
            return (h > 0 ? pad(h) + ":" : "") + pad(m) + ":" + pad(s);
        }

        function readTarget() {
            const h = parseInt(hourInput.text, 10) || 0;
            const m = parseInt(minInput.text, 10) || 0;
            const s = parseInt(secInput.text, 10) || 0;
            return Math.max(1000, h * 3600000 + m * 60000 + s * 1000);
        }

        function startFromInputs() {
            SystemManager.timerSet(readTarget());
            SystemManager.timerStart();
        }

        function setDuration(ms) {
            SystemManager.timerSet(ms);
            const h = Math.floor(ms / 3600000);
            const m = Math.floor((ms % 3600000) / 60000);
            const s = Math.floor((ms % 60000) / 1000);
            hourInput.text = String(h);
            minInput.text = String(m);
            secInput.text = String(s);
            if (SystemManager.timerRunning)
                SystemManager.timerStart();
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 12

            Text {
                text: "Timer"
                font.bold: true
                font.pixelSize: 14
                color: Theme.color_a_text
            }

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8

                TextField {
                    id: hourInput
                    Layout.preferredWidth: 55
                    Layout.preferredHeight: 34
                    text: "0"
                    horizontalAlignment: Text.AlignHCenter
                    validator: IntValidator {
                        bottom: 0
                        top: 99
                    }
                    enabled: !SystemManager.timerRunning
                    color: Theme.text_color
                    font.pixelSize: 16
                    background: Rectangle {
                        color: Theme.color_3
                        radius: 5
                    }
                }

                Text {
                    text: ":"
                    font.pixelSize: 18
                    color: Theme.text_color
                }

                TextField {
                    id: minInput
                    Layout.preferredWidth: 55
                    Layout.preferredHeight: 34
                    text: "5"
                    horizontalAlignment: Text.AlignHCenter
                    validator: IntValidator {
                        bottom: 0
                        top: 99
                    }
                    enabled: !SystemManager.timerRunning
                    color: Theme.text_color
                    font.pixelSize: 16
                    background: Rectangle {
                        color: Theme.color_3
                        radius: 5
                    }
                }

                Text {
                    text: ":"
                    font.pixelSize: 18
                    color: Theme.text_color
                }

                TextField {
                    id: secInput
                    Layout.preferredWidth: 55
                    Layout.preferredHeight: 34
                    text: "0"
                    horizontalAlignment: Text.AlignHCenter
                    validator: IntValidator {
                        bottom: 0
                        top: 59
                    }
                    enabled: !SystemManager.timerRunning
                    color: Theme.text_color
                    font.pixelSize: 16
                    background: Rectangle {
                        color: Theme.color_3
                        radius: 5
                    }
                    onAccepted: startFromInputs()
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8

                Repeater {
                    model: [["1m", 60000], ["5m", 300000], ["10m", 600000], ["30m", 1800000], ["1h", 3600000]]
                    Rectangle {
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 26
                        radius: 5
                        opacity: SystemManager.timerRunning ? 0.5 : 1
                        color: Theme.color_2

                        Text {
                            anchors.centerIn: parent
                            text: modelData[0]
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.text_color
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: setDuration(modelData[1])
                        }

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 150
                            }
                        }
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: formatTime(SystemManager.timerRemainingMs)
                font.pixelSize: 46
                font.bold: true
                color: SystemManager.timerFinished ? Theme.color_r_text : Theme.text_color
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "Time's up!"
                font.pixelSize: 16
                font.bold: true
                color: Theme.color_r_text
                visible: SystemManager.timerFinished
                opacity: 0.7

                SequentialAnimation on opacity {
                    running: SystemManager.timerFinished
                    loops: Animation.Infinite
                    NumberAnimation {
                        to: 1
                        duration: 500
                    }
                    NumberAnimation {
                        to: 0.3
                        duration: 500
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 12

                Rectangle {
                    Layout.preferredWidth: 110
                    Layout.preferredHeight: 34
                    radius: 6
                    color: SystemManager.timerRunning ? Theme.color_b : Theme.color_g

                    Text {
                        anchors.centerIn: parent
                        text: SystemManager.timerRunning ? "Pause" : "Start"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.dark_1_solid
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: SystemManager.timerToggle()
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
                        onClicked: SystemManager.timerReset()
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }
}
