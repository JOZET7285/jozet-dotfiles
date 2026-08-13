import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../Components/"

Rectangle {
    id: playingApps

    readonly property int itemHeight: 55
    readonly property int itemSpacing: 8
    readonly property int listPadding: 10 

    property var outputApps: SystemManager.playingApplications

    property int dinamicHeight: {
        var count = outputApps ? outputApps.length : 0;
        if (count === 0) return 0;
        var total = count * (itemHeight + itemSpacing) - itemSpacing + 2 * listPadding;
        return Math.min(Math.max(total, 80), 180);
    }

    Layout.fillWidth: true
    Layout.preferredHeight: dinamicHeight
    color: "transparent"
    radius: 15
    clip: true
    visible: outputApps.length > 0

    ListView {
        id: listView
        anchors.fill: parent
        model: outputApps
        spacing: itemSpacing

        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
        }

        delegate: Rectangle {
            width: listView.width - 10
            height: itemHeight
            color: Theme.color_2
            radius: 8
            anchors.horizontalCenter: parent.horizontalCenter

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 10

                BasePillSimple {
                    icon: modelData.icon
                    onClicked: SystemManager.setApplicationMuted(modelData.pid, !modelData.isMuted)
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Component.onCompleted: {
                        console.log ( "modelData.media: " + modelData.name )
                    }

                    Text {
                        text: modelData.name + " - " + modelData.media
                        color: Theme.text_color
                        font.pixelSize: 11
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Slider {
                        id: volumeSlider
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        value: modelData ? modelData.volume : 0
                        onMoved: {
                            if (modelData && modelData.pid > 0) {
                                SystemManager.setApplicationVolume(modelData.pid, Math.round(value));
                            }
                        }

                        background: Rectangle {
                            width: 200
                            height: 6
                            y: (parent.height - height) / 2
                            color: Theme.color_3
                            radius: 2

                            Rectangle {
                                width: volumeSlider.visualPosition * parent.width
                                height: parent.height
                                color: Theme.color_p_text
                                radius: 8
                            }
                        }

                        handle: Rectangle {
                            x: volumeSlider.visualPosition * (volumeSlider.availableWidth - width) - 10
                            y: (volumeSlider.height - height) / 2
                            implicitWidth: 16
                            implicitHeight: 16
                            radius: 8
                            color: Theme.color_p_solid
                        }
                    }
                }

                Text {
                    text: modelData.volume + "%"
                    color: Theme.color_p_text
                    font.pixelSize: 12
                    Layout.preferredWidth: 30
                    Layout.alignment: Qt.AlignRight
                    font.bold: true
                }
            }
        }
    }
}