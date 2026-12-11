import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../Components"
import "../Modules/Volume"

BasePopup {
    id: volumePopup
    popupId: "volume"

    property int preferredWidth: 340

    popupContent: Component {
        Item {
            id: content
            
            implicitWidth:  volumePopup.preferredWidth            
            implicitHeight: mainLayout.implicitHeight + 20

            Behavior on implicitHeight {
                NumberAnimation { duration: 180; easing.type: Easing.InOutQuad }
            }

            ColumnLayout {
                id: mainLayout
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 10
                spacing: 10


                Text {
                    text: "Volume"
                    color: Theme.text_color
                    font.pixelSize: 15
                    font.bold: true
                    Layout.fillWidth: true
                    Layout.preferredHeight: 15
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    OutputDevices { id: outputDevices }
                    InputDevices { id: inputDevice }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 2
                    color: Theme.color_3
                }

                Text {
                    text: "Applications"
                    color: Theme.text_color
                    font.pixelSize: 12
                    font.bold: true
                    Layout.fillWidth: true
                    Layout.preferredHeight: 12
                    Layout.leftMargin: 15
                }

                PlayingApps {
                    id: playingApps
                    opacity: SystemManager.playingApplications.length > 0 ? 1 : 0
                    visible: opacity > 0.5
                    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                }

                Text {
                    text: "No applications playing audio"
                    color: Theme.text_color_secondary
                    font.pixelSize: 11
                    font.italic: true
                    Layout.fillWidth: true
                    Layout.preferredHeight: 22
                    Layout.leftMargin: 15
                    visible: SystemManager.playingApplications.length == 0
                }
            }
        }
    }
}