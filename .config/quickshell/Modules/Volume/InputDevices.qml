import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../Components"

Rectangle {
    id: inputDevice
    Layout.fillWidth: true
    Layout.preferredHeight: 120
    color: Theme.color_2
    radius: 10

    property var defaultInput: SystemManager.inputDeviceInfo

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        Text {
            text: "Input"
            color: Theme.text_color
            font.pixelSize: 12
            font.bold: true
            Layout.fillWidth: true
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 35
            color: Theme.color_1
            radius: 8

            Text {
                text: defaultInput.description ? defaultInput.description : "Without devices"
                color: Theme.text_color
                font.pixelSize: 11
                anchors.centerIn: parent
            }
        }

        Slider {
            id: volumeSlider
            Layout.fillWidth: true
            from: 0
            to: 100
            value: defaultInput ? defaultInput.volume : 0
            onMoved: SystemManager.setInputVolume(Math.round(value))

            background: Rectangle {
                implicitWidth: 200
                implicitHeight: 6
                height: implicitHeight
                y: (parent.height - height) / 2
                color: Theme.color_3
                radius: 3

                Rectangle {
                    width: volumeSlider.visualPosition * parent.width
                    height: parent.height
                    color: Theme.color_y_text
                    radius: 8
                }
            }

            handle: Rectangle {
                x: volumeSlider.leftPadding + volumeSlider.visualPosition * (volumeSlider.availableWidth - width)
                y: (volumeSlider.height - height) / 2
                implicitWidth: 12
                implicitHeight: 12
                radius: 6
                color: Theme.color_y
            }
        }

        Text {
            text: defaultInput ? defaultInput.volume + "%" : "0%"            
            color: Theme.text_color
            font.pixelSize: 10
            Layout.alignment: Qt.AlignHCenter
        }
    }
}