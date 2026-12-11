import QtQuick

Item {
    id: separator

    property int orientation: Qt.Vertical
    property real thickness: 1
    property color separatorColor: Theme.accent_object
    property real lineLength: 16 * Theme.scaleFactor
    property real rowSize: 36 * Theme.scaleFactor

    readonly property bool vertical: orientation === Qt.Vertical

    implicitWidth: vertical ? thickness : rowSize
    implicitHeight: vertical ? rowSize : thickness

    Rectangle {
        anchors.centerIn: parent
        width: separator.vertical ? separator.thickness : separator.lineLength
        height: separator.vertical ? separator.lineLength : separator.thickness
        color: separator.separatorColor
        radius: separator.thickness / 2
    }
}