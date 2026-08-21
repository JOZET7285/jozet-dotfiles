import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Jozet.System 1.0
import ".."

Rectangle {
    id: mediaRoot

    implicitWidth: 500
    implicitHeight: 200
    color: Theme.color_1
    radius: 10
    visible: SystemManager.getSetting("display.lockscreen.mediaLand") && SystemManager.mediaHasPlayer

    function formatTime(us) {
        var totalSeconds = Math.floor(us / 1000000);
        var minutes = Math.floor(totalSeconds / 60);
        var seconds = totalSeconds % 60;
        return minutes + ":" + (seconds < 10 ? "0" : "") + seconds;
    }

    RowLayout {
        id: contentRow
        anchors.fill: parent
        anchors.margins: 10
        spacing: 5

        Item {
            Layout.preferredWidth: 100
            Layout.preferredHeight: 100

            Rectangle {
                id: artPlaceholder
                anchors.fill: parent
                radius: 8
                color: Theme.color_3
                visible: SystemManager.mediaArtUrl === ""
                Text {
                    anchors.centerIn: parent
                    text: "\uf001"
                    font.family: Theme.iconFont
                    font.pixelSize: 22
                    color: Theme.text_color
                }
            }

            Image {
                id: mediaImage
                anchors.fill: parent
                source: SystemManager.mediaArtUrl
                fillMode: Image.PreserveAspectCrop
                visible: false
            }
            MultiEffect {
                anchors.fill: parent
                source: mediaImage
                maskEnabled: true
                maskSource: mediaMask
            }
            Item {
                id: mediaMask
                width: parent.width
                height: parent.height
                visible: false
                layer.enabled: true
                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: Theme.color_1_solid
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6

            ColumnLayout {
                spacing: 2
                Text {
                    Layout.fillWidth: true
                    text: SystemManager.mediaTitle
                    color: Theme.color_a_text
                    font {
                        bold: true
                        pixelSize: 12
                    }
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
                Text {
                    Layout.fillWidth: true
                    text: SystemManager.mediaArtist + (SystemManager.mediaAlbum ? " · " + SystemManager.mediaAlbum : "")
                    color: Theme.text_color_secondary
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            RowLayout {
                spacing: 6
                Text {
                    text: mediaRoot.formatTime(SystemManager.mediaPositionUs)
                    color: Theme.color_a_text
                    font.pixelSize: 10
                    font.family: "monospace"
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 3
                    radius: height / 2
                    color: Theme.color_3
                    Rectangle {
                        width: SystemManager.mediaLengthUs > 0
                            ? parent.width * (SystemManager.mediaPositionUs / SystemManager.mediaLengthUs)
                            : 0
                        height: parent.height
                        radius: height / 2
                        color: Theme.color_a_text
                        Behavior on width { NumberAnimation { duration: 300 } }
                    }
                }
                Text {
                    text: mediaRoot.formatTime(SystemManager.mediaLengthUs)
                    color: Theme.color_a_text
                    font.pixelSize: 10
                }
            }

            RowLayout {
                id: mediaPillsRow
                spacing: 8
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredHeight: 26

                Repeater {
                    model: 3

                    Rectangle {
                        id: pillDelegate
                        required property int index

                        readonly property string pillIcon:
                            index === 0 ? "\uf04a"
                            : index === 1 ? (SystemManager.mediaPlaying ? "\uf04c" : "\uf04b")
                            : "\uf04e"

                        Layout.preferredHeight: mediaPillsRow.height - 5
                        Layout.preferredWidth: pillContent.implicitWidth + 25
                        color: "transparent"

                        RowLayout {
                            id: pillContent
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 5
                            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                            Text {
                                Layout.alignment: Qt.AlignVCenter
                                text: pillDelegate.pillIcon
                                color: Theme.text_color
                                font.family: Theme.iconFont
                                font.pixelSize: 14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (pillDelegate.index === 0)
                                    SystemManager.mediaPrevious();
                                else if (pillDelegate.index === 1)
                                    SystemManager.mediaPlayPause();
                                else
                                    SystemManager.mediaNext();
                            }
                        }
                    }
                }
            }
        }
    }
}
