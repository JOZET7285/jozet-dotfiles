import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../Components"

Component {
    id: alarmSection
    Item {
        id: alarmSectionRoot
        anchors.fill: parent

        property var editingAlarm: null

        function daysOrder(days) {
            if (!days)
                return "";

            const weekDays = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"];
            const activeSet = new Set(days.split(",").map((d) => {
                return d.trim().toLowerCase();
            }));
            const segments = [];
            let start = null;
            let end = null;
            for (let i = 0; i < weekDays.length; i++) {
                const day = weekDays[i];
                if (activeSet.has(day)) {
                    if (start === null) {
                        start = day;
                        end = day;
                    } else {
                        end = day;
                    }
                } else {
                    if (start !== null) {
                        if (start === end)
                            segments.push(start);
                        else
                            segments.push(start + " - " + end);
                        start = null;
                        end = null;
                    }
                }
            }
            if (start !== null) {
                if (start === end)
                    segments.push(start);
                else
                    segments.push(start + " - " + end);
            }
            return segments.join(", ");
        }

        function openEdit(alarm) {
            alarmSectionRoot.editingAlarm = alarm;
            addAlarmLoader.sourceComponent = addAlarm;
        }

        function openAdd() {
            alarmSectionRoot.editingAlarm = null;
            addAlarmLoader.sourceComponent = addAlarm;
        }

        RowLayout {
            id: headerRow
            height: 20
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }

            Text {
                Layout.fillWidth: true
                text: "Alarms"
                font.bold: true
                font.pixelSize: 14
                color: Theme.color_a_text
            }

            Rectangle {
                Layout.fillHeight: true
                Layout.preferredWidth: 20
                color: Theme.color_3
                radius: 4

                Text {
                    anchors.centerIn: parent
                    text: "+"
                    font.bold: true
                    font.pixelSize: 14
                    color: Theme.color_a_text
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: alarmSectionRoot.openAdd()
                }
            }
        }

        GridView {
            id: alarmsView
            cellWidth: parent.width / 2
            cellHeight: 100
            model: SystemManager.alarmsList
            clip: true

            anchors {
                top: headerRow.bottom
                bottom: parent.bottom
                left: parent.left
                right: parent.right
            }

            delegate: Item {
                width: alarmsView.cellWidth
                height: alarmsView.cellHeight

                Rectangle {
                    id: alarmRectangle
                    property bool isActive: modelData.enabled

                    width: parent.width - 10
                    height: parent.height - 10
                    anchors.centerIn: parent
                    color: Theme.color_3
                    opacity: isActive ? 1 : 0.5
                    border.color: isActive ? Theme.color_a_text : Theme.color_4
                    border.width: 2
                    clip: true

                    Behavior on opacity { NumberAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    function toggleActive() {
                        isActive = !isActive
                        toggleTimer.start()
                    }

                    Timer {
                        id: toggleTimer
                        interval: 280
                        onTriggered: SystemManager.toggleAlarm(modelData.id, alarmRectangle.isActive)
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        RowLayout {
                            Text {
                                text: (modelData.hour < 10 ? "0" + modelData.hour : modelData.hour) + ":" + (modelData.minute < 10 ? "0" + modelData.minute : modelData.minute)
                                Layout.leftMargin: 10
                                Layout.alignment: Qt.AlignBottom
                                font.bold: true
                                font.pixelSize: 22
                                color: alarmRectangle.isActive ? Theme.color_a_text : Theme.text_color
                            }
                            Text {
                                text: modelData.repeat ? "Repeat" : "No repeat"
                                Layout.leftMargin: 10
                                Layout.alignment: Qt.AlignBottom
                                font.pixelSize: 12
                                color: Theme.text_color_secondary
                            }
                        }

                        Text {
                            text: modelData.days ? daysOrder(modelData.days) : "No selected days. Right click to edit"
                            Layout.leftMargin: 5
                            font.bold: true
                            font.pixelSize: 12
                            color: Theme.text_color_secondary
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton)
                                alarmSectionRoot.openEdit(modelData)
                            else
                                alarmRectangle.toggleActive()
                        }
                    }
                }
            }
        }

        Loader {
            id: addAlarmLoader
            anchors.fill: parent
        }

        Component {
            id: addAlarm
            Rectangle {
                id: formRoot
                anchors.fill: parent
                color: Theme.color_1_solid
                radius: 6
                clip: true

                readonly property var dayNames: ["mon", "tue", "wed", "thu", "fri", "sat", "sun"]
                readonly property var dayLabels: ["M", "T", "W", "T", "F", "S", "S"]
                property var selectedDays: []
                property bool repeatWeekly: false
                property string editingId: ""

                readonly property string defaultHour: String(new Date().getHours())
                readonly property string defaultMinute: String(new Date().getMinutes())

                Component.onCompleted: {
                    if (alarmSectionRoot.editingAlarm) {
                        const alarm = alarmSectionRoot.editingAlarm;
                        formRoot.editingId = alarm.id;
                        hourInput.text = String(alarm.hour);
                        minuteInput.text = String(alarm.minute);
                        formRoot.selectedDays = (alarm.days || "").split(",").map((d) => {
                            return d.trim();
                        }).filter((d) => {
                            return d.length > 0;
                        });
                        formRoot.repeatWeekly = alarm.repeat;
                    }
                    hourInput.forceActiveFocus();
                }

                function saveAlarm() {
                    const h = parseInt(hourInput.text, 10);
                    const m = parseInt(minuteInput.text, 10);
                    if (isNaN(h) || isNaN(m))
                        return;
                    if (formRoot.editingId !== "") {
                        SystemManager.editAlarm(formRoot.editingId, h, m, formRoot.selectedDays.join(","), formRoot.repeatWeekly);
                    } else {
                        SystemManager.addAlarm(String(Date.now()), h, m, formRoot.selectedDays.join(","), formRoot.repeatWeekly);
                    }
                    addAlarmLoader.sourceComponent = null;
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            Layout.fillWidth: true
                            text: formRoot.editingId !== "" ? "Edit Alarm" : "New Alarm"
                            font.pixelSize: 15
                            font.bold: true
                            color: Theme.text_color
                        }

                        Rectangle {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                            radius: 5
                            color: Theme.color_3

                            Text {
                                anchors.centerIn: parent
                                text: "\u00d7"
                                font.pixelSize: 15
                                color: Theme.color_a_text
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: addAlarmLoader.sourceComponent = null
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            Layout.preferredWidth: 40
                            text: "Time"
                            font.pixelSize: 13
                            color: Theme.text_color_secondary
                        }

                        TextField {
                            id: hourInput
                            Layout.preferredWidth: 55
                            Layout.preferredHeight: 34
                            text: formRoot.defaultHour
                            horizontalAlignment: Text.AlignHCenter
                            validator: IntValidator {
                                bottom: 0
                                top: 23
                            }
                            color: Theme.text_color
                            font.pixelSize: 14
                            background: Rectangle {
                                color: Theme.color_3
                                radius: 5
                            }
                        }

                        Text {
                            text: ":"
                            font.pixelSize: 16
                            color: Theme.text_color
                        }

                        TextField {
                            id: minuteInput
                            Layout.preferredWidth: 55
                            Layout.preferredHeight: 34
                            text: formRoot.defaultMinute
                            horizontalAlignment: Text.AlignHCenter
                            validator: IntValidator {
                                bottom: 0
                                top: 59
                            }
                            color: Theme.text_color
                            font.pixelSize: 14
                            background: Rectangle {
                                color: Theme.color_3
                                radius: 5
                            }
                            onAccepted: formRoot.saveAlarm()
                        }
                    }

                    Text {
                        text: "Days"
                        font.pixelSize: 13
                        color: Theme.text_color_secondary
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 5

                        Repeater {
                            model: 7
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 30
                                radius: 5
                                color: formRoot.selectedDays.indexOf(formRoot.dayNames[index]) !== -1 ? Theme.color_a_text : Theme.color_3

                                Text {
                                    anchors.centerIn: parent
                                    text: formRoot.dayLabels[index]
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: formRoot.selectedDays.indexOf(formRoot.dayNames[index]) !== -1 ? Theme.color_1_solid : Theme.text_color
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        const i = formRoot.selectedDays.indexOf(formRoot.dayNames[index]);
                                        if (i !== -1)
                                            formRoot.selectedDays.splice(i, 1);
                                        else
                                            formRoot.selectedDays.push(formRoot.dayNames[index]);
                                        formRoot.selectedDays = formRoot.selectedDays.slice();
                                    }
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Text {
                            Layout.fillWidth: true
                            text: "Repeat weekly"
                            font.pixelSize: 13
                            color: Theme.text_color
                        }

                        Rectangle {
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 20
                            radius: 10
                            color: formRoot.repeatWeekly ? Theme.color_a_text : Theme.color_3

                            Rectangle {
                                width: 16
                                height: 16
                                radius: 8
                                color: Theme.color_1_solid
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: formRoot.repeatWeekly ? parent.width - width - 2 : 2

                                Behavior on anchors.leftMargin {
                                    NumberAnimation {
                                        duration: 150
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: formRoot.repeatWeekly = !formRoot.repeatWeekly
                            }
                        }
                    }

                    Text {
                        text: "No days selected: rings every day"
                        font.pixelSize: 11
                        color: Theme.text_color_secondary
                        visible: formRoot.selectedDays.length === 0
                    }

                    Item {
                        Layout.fillHeight: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignRight
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 80
                            Layout.preferredHeight: 30
                            color: "transparent"
                            radius: 5
                            border.color: Theme.text_color
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: "Cancel"
                                color: Theme.text_color
                                font.pixelSize: 13
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: addAlarmLoader.sourceComponent = null
                            }
                        }

                        Rectangle {
                            Layout.preferredWidth: 80
                            Layout.preferredHeight: 30
                            color: Theme.color_b
                            radius: 5

                            Text {
                                anchors.centerIn: parent
                                text: "Save"
                                color: Theme.dark_1_solid
                                font.pixelSize: 13
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: formRoot.saveAlarm()
                            }
                        }
                    }
                }
            }
        }
    }
}
