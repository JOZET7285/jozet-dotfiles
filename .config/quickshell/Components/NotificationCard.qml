import QtQuick
import QtQuick.Layouts
import Jozet.System 1.0
import "."

Rectangle {
    id: card

    property var notifId: -1
    property string appName: ""
    property string summary: ""
    property string body: ""
    property string appIcon: ""
    property var actions: []
    property var imagesList: [] 

    property string cardClickAction: "activate"
    property int collapsedHeight: 70
    property int imageHeight: 120
    property color cardColor: Theme.color_2

    readonly property var activateAction: {
        for (let i = 0; i < actions.length; i++)
            if (actions[i].key === "default") return actions[i];
        return null;
    }

    readonly property real extraHeight: {
        let h = 0;
        if (imagesList.length > 0) h += imageHeight;
        if (actions.length > 0) h += 30;
        if (h > 0) h += 6;
        return h;
    }

    property bool expanded: false

    signal closeRequested()
    signal activateRequested(string key)
    signal actionTriggered(string key)

    implicitWidth: 300
    implicitHeight: collapsedHeight + (expanded ? extraHeight : 0)
    radius: 12
    color: cardColor

    Behavior on implicitHeight { NumberAnimation { duration: 150 } }

    readonly property bool cardClickable: (cardClickAction === "activate" && activateAction !== null)
                                          || (cardClickAction === "expand" && extraHeight > 0)

    MouseArea {
        anchors.fill: parent
        enabled: card.cardClickable
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            if (card.cardClickAction === "activate" && card.activateAction !== null) {
                card.activateRequested(card.activateAction.key);
            } else if (card.cardClickAction === "expand") {
                card.expanded = !card.expanded;
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        Rectangle {
            width: 36
            height: 36
            radius: 8
            color: Theme.color_3
            Layout.alignment: Qt.AlignTop
            visible: appIcon !== ""

            Image {
                id: appIconImage
                anchors.fill: parent
                anchors.margins: 4
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                sourceSize: Qt.size(96, 96)
                source: appIcon
                visible: status === Image.Ready
            }

            Text {
                anchors.centerIn: parent
                text: appName ? appName.charAt(0).toUpperCase() : "?"
                color: Theme.text_color
                font.pixelSize: 14
                font.bold: true
                visible: !appIconImage.visible
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: summary !== "" ? summary : appName
                color: Theme.color_a_text
                font.pixelSize: 13
                font.bold: true
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
            }

            Text {
                Layout.alignment: Qt.AlignTop
                text: body
                color: Theme.text_color
                font.pixelSize: 11
                elide: Text.ElideRight
                maximumLineCount: expanded ? 10 : 2
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            ColumnLayout {
                id: dynamicContent
                visible: expanded
                Layout.fillWidth: true
                spacing: 6

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: imagesList.length > 0 ? imageHeight : 0
                    visible: imagesList.length > 0
                    radius: 8
                    color: Theme.color_3

                    ListView {
                        anchors.fill: parent
                        anchors.margins: 4
                        orientation: ListView.Horizontal
                        spacing: 8
                        clip: true
                        model: imagesList

                        delegate: Item {
                            width: height
                            height: ListView.view.height

                            Image {
                                anchors.fill: parent
                                anchors.margins: 4
                                asynchronous: true
                                source: modelData.source || ""
                                fillMode: Image.PreserveAspectFit
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: actions.length > 0 ? 30 : 0
                    visible: actions.length > 0
                    spacing: 4

                    Repeater {
                        model: actions

                        delegate: Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 26
                            radius: 4
                            color: actionMouse.containsMouse ? Theme.color_4 : Theme.color_3

                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                color: Theme.color_a_text
                                font.bold: true
                                font.pixelSize: 11
                            }

                            MouseArea {
                                id: actionMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: card.actionTriggered(modelData.key)
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignTop
            spacing: 12

            Text {
                text: "✕"
                color: Theme.text_color_secondary
                font.pixelSize: 14
                Layout.alignment: Qt.AlignHCenter

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.closeRequested()
                }
            }

            Text {
                text: expanded ? "▲" : "▼"
                color: Theme.text_color_secondary
                font.pixelSize: 14
                Layout.alignment: Qt.AlignHCenter
                visible: extraHeight > 0

                MouseArea {
                    anchors.centerIn: parent
                    width: 28
                    height: 28
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.expanded = !card.expanded
                }
            }
        }
    }
}
