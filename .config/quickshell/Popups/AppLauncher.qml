import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../Components"
import "../Modules/AppLauncher"

BasePopup{
    id: appLauncher

    popupId: "appLauncher"
    
    property string searchQuery: ""

    onOpenChanged: if (open) searchQuery = ""

    onClosed: appLauncher.forceActiveFocus()

    
    popupContent: Component {
        Item {
            width:  isHorizontal ? ((open || animating) ? contentWidth : 0) : contentWidth

            height: 600
            clip: true
            RowLayout {
                id: header
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.margins: 10
                height: 22
                width: parent.width - 20

                Text {
                    text: "Applications"
                    color: Theme.text_color
                    font.pixelSize: 15
                    font.bold: true
                    Layout.fillWidth: true
                }
                Text {
                    text: appListModel.values.length + " result" + (appListModel.values.length === 1 ? "" : "s")
                    color: Theme.text_color_secondary
                    font.pixelSize: 12
                }
            }

            Rectangle {
                id: searchWrapper 
                color: Theme.color_2
                anchors.left: parent.left
                anchors.top: header.bottom
                height: 32
                width: parent.width - 20
                radius: 5
                clip: true
                anchors.margins: 5
                
                SearchWrapper { }
            }

            AppGrid { 
                id: appGrid 
                anchors {
                    left: parent.left
                    right: parent.right
                    top: searchWrapper.bottom
                    margins: 5
                    bottom: parent.bottom
                }
                
                model: ScriptModel {
                    id: appListModel
                    values: {
                        return [...DesktopEntries.applications.values]
                            .filter(function(app) {
                                return app.name && !app.noDisplay && app.name.toLowerCase().includes(appLauncher.searchQuery.toLowerCase())
                            })
                            .sort(function(a, b) { return a.name.localeCompare(b.name) })
                    }
                }
            }
            ColumnLayout {
                anchors.centerIn: parent
                visible: appListModel.values.length === 0
                spacing: 8

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "\uf05e"
                    font.family: Theme.iconFont
                    font.pixelSize: 32
                    color: Theme.light_3
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "No applications were found"
                    color: Theme.text_color_secondary
                    font.pixelSize: 13
                }
            }
        }
    }
}
