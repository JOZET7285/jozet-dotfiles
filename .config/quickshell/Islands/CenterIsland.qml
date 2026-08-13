import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick.Effects
import "../Components"
import "../Components/Pills"
import "../Popups"
import Jozet.System 1.0

Rectangle {
    property var centerActivePopup: null
    anchors {
        horizontalCenter: parent.horizontalCenter
    }
    y: floatingMode ? 2 : -2
    width: centerRowLayoutId.implicitWidth + 20
    height: 38 * scaleFactor
    color: Theme.color_1_solid
    bottomLeftRadius: roundedCorners ? 38 : 0
    bottomRightRadius: roundedCorners ? 38 : 0
    radius: floatingMode && roundedCorners ? 10 : 0
    border.color: shinyEdge ? Theme.color_a_text : Theme.color_1
    border.width: 2
    clip: true
    Behavior on color { ColorAnimation { duration: 250 } }
    Behavior on y { NumberAnimation { duration: 250 } }
    Behavior on radius { NumberAnimation { duration: 250 } }
    Behavior on bottomLeftRadius { NumberAnimation { duration: 250 } }
    Behavior on bottomRightRadius { NumberAnimation { duration: 250 } }
    Behavior on border.color { ColorAnimation { duration: 250 } }

    RowLayout {
        id: centerRowLayoutId
        anchors.fill: parent
        anchors{
            margins: 1
            leftMargin: 15 * scaleFactor
            rightMargin: 15 * scaleFactor
        }
        Rectangle {
            Layout.preferredWidth: pillTodayMa.containsMouse ? 180 : 170 
            Layout.preferredHeight: 29 * scaleFactor
            color: "transparent"
            radius: 8 * scaleFactor
            Behavior on Layout.preferredWidth { NumberAnimation { duration: 300; easing.type: Easing.InOutQuad}}
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 15
                Text {
                    text: "\uf017"  
                    color: Theme.text_color
                    font {
                        bold: true
                        pixelSize: 14
                    }
                }
                Text {
                    text: currentTime
                    color: Theme.color_a_text
                    font {
                        bold: true
                        pixelSize: 12
                    }
                }
                Text {
                    anchors.leftMargin: 10
                    text: "\uf073"
                    color: Theme.text_color
                    font {
                        bold: true
                        pixelSize: 14
                    }
                }
                Text {
                    text: currentDate
                    color: Theme.color_a_text
                    font {
                        bold: true
                        pixelSize: 12
                    }
                }
            } 
            MouseArea {
                id: pillTodayMa
                anchors.fill: parent
                hoverEnabled: true
                onClicked: todayPopup.open = !todayPopup.open
                cursorShape: Qt.PointingHandCursor
            }
        }
        BasePillSimple { 
            icon: "\uf0c2"
            text: SystemManager.weather
            color_text: {
                let patron = /\+?(\d+)°/;
                let weather = (SystemManager.weather).match(patron);
                if (weather && weather[1]) {
                    let temperatura = parseInt(weather[1], 10);
                    
                    if (temperatura < 15) {
                        return Theme.color_a_text
                    } if ( temperatura < 23) {
                        return Theme.color_g_text
                    } if (temperatura < 30) {
                        return Theme.color_y_text
                    } if (temperatura < 35) {
                        return Theme.color_o_text
                    }
                    else {
                        return "red";
                    }
                }
                return Theme.text_color;
            }

        }
    }
}