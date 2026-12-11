import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Components/"
import "../Modules/Today"

BasePopup {
    id: todayPopup
    popupId: "today"

    popupContent: Component {
        Item {
            implicitWidth: mainLayout.implicitWidth
            implicitHeight: mainLayout.implicitHeight + 20
            ColumnLayout {
                id: mainLayout
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 10
                spacing: 10
                property string currentDate: "00-00-0000"
                property int currentMonth: new Date().getMonth()
                property int currentYear: new Date().getFullYear()

                property string currentHour: "00"
                property string currentMin: "00"
                property string periodo: "am"    

                Timer {
                    id: clockTimer
                    interval: 400
                    running: true
                    repeat: true
                    triggeredOnStart: true

                    onTriggered: {
                        var now = new Date()
                        mainLayout.currentDate = Qt.formatDateTime(new Date(), "dd - MM - yyyy")
                        mainLayout.periodo = Qt.formatDateTime(new Date(), "hh") >= 12 ? "pm" : "am" 
                        mainLayout.currentHour = Qt.formatDateTime(new Date(), "hh")
                        mainLayout.currentMin = Qt.formatDateTime(new Date(), "mm")
                    }
                }

                ListModel {
                    id: calendarModel
                }

                function generateMonth(month, year) {
                    calendarModel.clear();
                    
                    let firstDay = new Date(year, month, 1).getDay();
                    firstDay = firstDay === 0 ? 6 : firstDay - 1; 
                    
                    let daysInMonth = new Date(year, month + 1, 0).getDate();
                    let daysInPrevMonth = new Date(year, month, 0).getDate();
                    
                    for (let i = firstDay - 1; i >= 0; i--) {
                        calendarModel.append({
                            "dayText": (daysInPrevMonth - i).toString(),
                            "isCurrentMonth": false,
                            "isToday": false
                        });
                    }
                    
                    let today = new Date();
                    for (let i = 1; i <= daysInMonth; i++) {
                        let isToday = (i === today.getDate() && month === today.getMonth() && year === today.getFullYear());
                        calendarModel.append({
                            "dayText": i.toString(),
                            "isCurrentMonth": true,
                            "isToday": isToday
                        });
                    }
                    
                    let totalCells = 42;
                    let remaining = totalCells - calendarModel.count;
                    for (let i = 1; i <= remaining; i++) {
                        calendarModel.append({
                            "dayText": i.toString(),
                            "isCurrentMonth": false,
                            "isToday": false
                        });
                    }
                }

                Component.onCompleted: {
                    generateMonth(currentMonth, currentYear);
                }

                RowLayout {
                    Layout.preferredWidth: 700
                    Layout.preferredHeight: 450
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: Theme.color_2
                        radius: 15
                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 20
                                anchors.margins: 15

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                
                                Text {
                                    text: mainLayout.currentHour%12 + ":" + mainLayout.currentMin + mainLayout.periodo
                                    font.pixelSize: 44
                                    font.bold: true
                                    color: Theme.text_color
                                }
                                Text {
                                    text: mainLayout.currentDate
                                    font.pixelSize: 12
                                    color: Theme.text_color_secondary
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 20
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: "transparent" }
                                    GradientStop { position: 0.05; color: Theme.color_1 }
                                    GradientStop { position: 0.95; color: Theme.color_1 }
                                    GradientStop { position: 1.0; color: "transparent" }
                                }
                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 0
                                    Repeater {
                                        model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData
                                            horizontalAlignment: Text.AlignHCenter
                                            font.bold: true
                                            color: Theme.text_color
                                        }
                                    }
                                }
                            }

                            GridLayout {
                                id: calendarGrid
                                Layout.fillWidth: true
                                Layout.preferredHeight: 120
                                columns: 7
                                rowSpacing: 10
                                columnSpacing: 0

                                Repeater {
                                    model: calendarModel
                                    
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 20
                                        color: model.isToday ? Theme.accent_object : "transparent"
                                        radius: 5
                                        Text {
                                            anchors.centerIn: parent
                                            text: model.dayText
                                            font.bold: model.isToday
                                            color: {
                                                if (model.isToday) return Theme.color_1; 
                                                if (!model.isCurrentMonth) return Theme.color_3;
                                                return Theme.text_color;
                                            }
                                        }
                                    }
                                }

                            }

                            Events { id: eventsSection }
                        }
                    }
                    Agenda { id: agendaSection }
                }
                UserActivity { id: userActivitySection }
            }
        }
    } 
}