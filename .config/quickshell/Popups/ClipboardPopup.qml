import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Components/"

BasePopupBottom { 
    id: clipboardPopup
    customWidth: 800
    customHeight: 400
    ipcTarget: "clipboardPopup-"+modelData.name

    popupContent: Component {
        Item {
            id: clipboardRoot
            anchors.fill: parent
            
            property int focusedIndex: 0
            property int columns: 2

            Component.onCompleted: {
                loadHistory.running = true;
            }

            focus: true
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Left) {
                    moveFocus(-1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Right) {
                    moveFocus(1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Up) {
                    moveFocus(-columns)
                    event.accepted = true
                } else if (event.key === Qt.Key_Down) {
                    moveFocus(columns)
                    event.accepted = true
                } else if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return || event.key === Qt.Key_Space) {
                    let item = clipboardModel.get(focusedIndex);
                    if (item) {
                        selectClipboardItem(item.clipId);
                    }
                    event.accepted = true
                }
            }

            Process {
                id: loadHistory
                command: ["sh", "-c", "mkdir -p /tmp/clipboard_cache && cliphist list"]

                stdout: SplitParser {
                    onRead: data => {
                        if (!data) return;
                        let parts = data.split("\t");
                        let id = parts[0];
                        let previewText = parts[1] || "";

                        let htmlImgMatch = previewText.match(/src="([^"]+)"/);
                        let isBinary = previewText.includes("binary") || htmlImgMatch !== null;

                        let imgPath = "";
                        if (isBinary) {
                            imgPath = "file:///tmp/clipboard_cache/img_" + id + ".png";
                            let decodeCmd = "cliphist decode " + id + " > /tmp/clipboard_cache/img_" + id + ".png";
                            if (htmlImgMatch !== null) {
                                decodeCmd = "curl -s '" + htmlImgMatch[1] + "' > /tmp/clipboard_cache/img_" + id + ".png";
                            }
                            
                            let p = Qt.createQmlObject('import Quickshell.Io; Process { command: ["sh", "-c", "' + decodeCmd + '"] }', clipboardRoot);
                            p.running = true;
                        }

                        clipboardModel.append({
                            "clipId": id,
                            "clipContent": previewText,
                            "isBinaryImage": isBinary,
                            "imageSource": imgPath ? imgPath + "?t=" + Date.now() : ""
                        });
                    }
                }
            }

            Process {
                id: decodeImage
                property string targetId: ""
                
                command: ["sh", "-c", "cliphist decode " + targetId + " > /tmp/cliphist_img_" + targetId + ".png"]

                onExited: (exitCode) => {
                    if (exitCode === 0 && targetId !== "") {
                        for (let i = 0; i < clipboardModel.count; i++) {
                            if (clipboardModel.get(i).clipId === targetId) {
                                clipboardModel.setProperty(i, "imageSource", "file:///tmp/cliphist_img_" + targetId + ".png?t=" + Date.now());
                                break;
                            }
                        }
                    }
                }
            }

            Process {
                id: copyProcess
            }

            ListModel {
                id: clipboardModel
            }

            function moveFocus(move) {
                let index = focusedIndex;
                let maxLength = clipboardModel.count;

                if (maxLength <= 0) return;

                let newIndex = index + move;

                if (newIndex < 0) {
                    newIndex = maxLength + (newIndex % maxLength);
                } else if (newIndex >= maxLength) {
                    newIndex = newIndex % maxLength;
                }

                focusedIndex = newIndex;
                gridView.positionViewAtIndex(focusedIndex, GridView.Contain);
            }

            function selectClipboardItem(id) {
                copyProcess.command = ["sh", "-c", "cliphist decode " + id + " | wl-copy"];
                copyProcess.running = true;
                clipboardPopup.open = false;
            }

            GridView {
                id: gridView
                anchors.fill: parent
                model: clipboardModel
                clip: true

                cellWidth: (clipboardPopup.customWidth - 20) / 4
                cellHeight: 130

                Behavior on contentY { 
                    NumberAnimation { 
                        duration: 150; 
                        easing.type: Easing.OutQuad 
                    } 
                }

                delegate: Rectangle {
                    readonly property bool isFocused: index === focusedIndex || imageHover.containsMouse

                    width: gridView.cellWidth - 10
                    height: gridView.cellHeight - 10
                    color: Theme.color_2
                    border.color: isFocused ? Theme.accent_object : Theme.color_3
                    border.width: isFocused ? 2 : 1

                    Behavior on width { NumberAnimation { duration: 250 } }
                    Behavior on height { NumberAnimation { duration: 250 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "#" + model.clipId
                                color: Theme.color_4
                                font.pixelSize: 10
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Text {
                                anchors.fill: parent
                                text: model.clipContent
                                color: Theme.text_color
                                wrapMode: Text.Wrap
                                elide: Text.ElideRight
                                visible: !model.isBinaryImage
                                font.pixelSize: 11
                                textFormat: Text.PlainText
                            }

                            Image {
                                id: clipImage
                                anchors.fill: parent
                                source: model.imageSource
                                fillMode: Image.PreserveAspectFit
                                visible: model.isBinaryImage
                                asynchronous: true

                                onStatusChanged: {
                                    if (clipImage.status === Image.Error) {
                                    }
                                }

                                Component.onCompleted: {
                                    if (model.isBinaryImage && model.imageSource === "") {
                                        decodeImage.targetId = model.clipId;
                                        decodeImage.running = true;
                                    }
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: imageHover
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: {
                            focusedIndex = index;
                        }
                        onClicked: {
                            focusedIndex = index;
                            selectClipboardItem(model.clipId);
                        }
                    }
                }
            }
        }
    }
}