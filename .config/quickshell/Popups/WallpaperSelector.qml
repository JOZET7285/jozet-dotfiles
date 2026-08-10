import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Components/"

BasePopupBottom {
    id: wallpaperSelector
    
    property url wallpaperFolder: {
        let envDir = Quickshell.env("WALLPAPER_DIR");
        if (envDir) return "file://" + envDir;
        
        let configHome = Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.local");
        return "file://" + configHome + "/share/jzt/assets/wallpapers";
    }
    property string currentMonitor: modelData.name
    property int focusedIndex: 0
    property string activeWallpaper: SystemManager.getSetting("theme.wallpaper_path")
    property string focusedWallpaper: ""

    customWidth: 700
    customHeight: 440
    ipcTarget: "wallpaperSelector-" + currentMonitor

    Process {
        id: setWallpaper
        onStdoutChanged: {
            let output = stdout.readAll();
            if (output) console.log("awww stdout: " + output);
        }
        onStderrChanged: {
            let errorOutput = stderr.readAll();
            if (errorOutput) console.log("awww error: " + errorOutput);
        }
    }
    Process {
        id: runMatugen
    }

    popupContent: Component {
        Item {
            anchors.centerIn: parent
            anchors.fill: parent
            
            Component.onCompleted: {
                findAndFocusActiveWallpaper();
            }

            focus: true
            Keys.onPressed: (event) => {
                if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_V) {
                    pasteCurrentClipboardImage();
                    event.accepted = true;
                    return;
                } else if (event.key === Qt.Key_Left) {
                    moveFocus(-1)   
                    event.accepted = true
                } else if (event.key === Qt.Key_Right) {
                    moveFocus(1)   
                    event.accepted = true
                } else if (event.key === Qt.Key_Up) {
                    moveFocus(-4)   
                    event.accepted = true
                } else if (event.key === Qt.Key_Down) {
                    moveFocus(4)   
                    event.accepted = true
                } else if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return || event.key === Qt.Key_Space) {
                    let item = wallpaperModel.get(focusedIndex, "filePath");
                    if (item) {
                        setWallpaperPath(item);
                    }
                    event.accepted = true
                }
            }

            FolderListModel {
                id: wallpaperModel
                folder: wallpaperSelector.wallpaperFolder
                nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.gif", "*.webp"]
                showDirs: false
                onStatusChanged: {
                    if (status === FolderListModel.Ready) {
                        findAndFocusActiveWallpaper();
                    }
                }
            }

            function scrollToCurrentIndex() {
                let columns = 4;
                let currentRow = Math.floor(focusedIndex / columns);
                let targetY = currentRow * grid.cellHeight;

                if (targetY < grid.contentY) {
                    grid.contentY = targetY;
                } else if (targetY + grid.cellHeight > grid.contentY + grid.height) {
                    grid.contentY = targetY + grid.cellHeight - grid.height;
                }
            }

            function findAndFocusActiveWallpaper() {
                for (let i = 0; i < wallpaperModel.count; i++) {
                    let path = wallpaperModel.get(i, "filePath");
                    if (path === wallpaperSelector.activeWallpaper) {
                        focusedIndex = i;
                        focusedWallpaper = path;
                        grid.positionViewAtIndex(focusedIndex, GridView.Contain);
                        break;
                    }
                }
            }

            function moveFocus(move) {
                let index = focusedIndex;
                let maxLength = wallpaperModel.count;

                if (maxLength <= 0) return;

                let newIndex = index + move;

                if (newIndex < 0) {
                    newIndex = maxLength + (newIndex % maxLength);
                } else if (newIndex >= maxLength) {
                    newIndex = newIndex % maxLength;
                }

                focusedIndex = newIndex;
                
                let itemPath = wallpaperModel.get(focusedIndex, "filePath");
                if (itemPath) {
                    focusedWallpaper = itemPath;
                }

                scrollToCurrentIndex();
            }

            function setWallpaperPath(path) {
                if (setWallpaper.running) {
                    setWallpaper.running = false;
                }

                setWallpaper.command = [
                    "awww", "img", path, 
                    "-o", currentMonitor,
                    "--transition-type", "none"
                ]
                setWallpaper.running = true

                SystemManager.setSetting("theme.wallpaper_path", path)
                wallpaperSelector.activeWallpaper = path
                wallpaperSelector.open = false 

                var mode = SystemManager.riceSettings.theme.mode
                runMatugen.command = ["sh", "-c",
                    "matugen image '" + path + "' -m " + mode + " -j hex --prefer darkness 2>/dev/null"]
                runMatugen.running = true
            }

            function pasteCurrentClipboardImage() {
                pasteProcess.command = [
                    "sh", "-c",
                    "mkdir -p ~/.local/share/jzt/assets/wallpapers && " +
                    "ID=$(cliphist list | head -n 1 | cut -f1); " +
                    "PREVIEW=$(cliphist list | head -n 1 | cut -f2-); " +
                    "if echo \"$PREVIEW\" | grep -qE 'binary|png|jpg|jpeg|webp|src=\"'; then " +
                    "  cliphist decode \"$ID\" > ~/.local/share/jzt/assets/wallpapers/wallpaper_$(date +%s).png; " +
                    "  echo 'Imagen guardada como wallpaper con éxito';" +
                    "else " +
                    "  echo 'El elemento copiado no es una imagen válida';" +
                    "fi"
                ];
                pasteProcess.running = true;
            }

            Process {
                id: pasteProcess
                command: ["sh", "-c", "mkdir -p ~/.local/share/jzt/assets/wallpapers && cliphist decode \"$(cliphist list | head -n 1 | cut -f1)\" > ~/.local/share/jzt/assets/wallpapers/pasted_$(date +%s).png"]

                onExited: (exitCode) => {
                    if (exitCode === 0) {
                        console.log("Wallpaper guardado correctamente en assets.");
                        clipboardPopup.open = false;
                    }
                }
            }

            RowLayout {
                id: row
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }
                width: 60

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.fillWidth: true
                    text: "Wallpapers"
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.color_a_text
                }

                Button {
                    id: dirButton
                    Layout.preferredWidth: 150
                    Layout.alignment: Qt.AlignVCenter
                    Layout.margins: 4
                    hoverEnabled: true 
                    onClicked: {
                        Quickshell.execDetached(["nautilus", Quickshell.env("HOME") + "/.local/share/jzt/assets/wallpapers"]) 
                    }
                    background: Rectangle {
                        color: dirButton.containsMouse ? Theme.color_3 : Theme.color_2
                        radius: 5
                    }
                    contentItem: Text {
                        text: "wallpapers dir  " + "  \uf07b"
                        color: Theme.color_a_text
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            GridView {
                id: grid
                focus: true
                anchors{
                    top: row.bottom
                    bottom: parent.bottom
                    left: parent.left
                    right: parent.right
                }

                cellWidth: (wallpaperSelector.customWidth - 20) / 4
                cellHeight: 100
                model: wallpaperModel
                clip: true

                Behavior on contentY { 
                    NumberAnimation { 
                        duration: 150; 
                        easing.type: Easing.OutQuad 
                    } 
                }
                
                delegate: Rectangle {
                    readonly property bool isActive: model.filePath == wallpaperSelector.activeWallpaper
                    readonly property bool isFocused: index == focusedIndex || imageHover.containsMouse

                    width: grid.cellWidth - (isFocused ? 6 : 12)
                    height: grid.cellHeight - (isFocused ? 6 : 12)
                    color: "transparent"
                    opacity: isFocused || isActive ? 1.0 : 0.3
                    border.color: isActive ? Theme.color_a_text : Theme.color_4
                    border.width: 2
                    clip: true

                    Behavior on width { NumberAnimation { duration: 250 } }
                    Behavior on height { NumberAnimation { duration: 250 } }
                    Behavior on opacity { NumberAnimation { duration: 250 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    Image {
                        anchors.fill: parent
                        anchors.margins: 2
                        source: model.filePath
                        sourceSize.width: grid.cellWidth - 13
                        sourceSize.height: grid.cellHeight - 13
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: false 
                    }

                    MouseArea {
                        id: imageHover
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: {
                            focusedIndex = index;
                            focusedWallpaper = model.filePath;
                        }
                        onClicked: {
                            focusedIndex = index;
                            setWallpaperPath(model.filePath);
                        }
                    }
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: 320
                height: 140
                color: Theme.color_2
                border.color: Theme.color_3
                border.width: 1
                radius: 8
                visible: wallpaperModel.count === 0

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 8
                    anchors.centerIn: parent

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "\uf03e"
                        font.pixelSize: 24
                        color: Theme.color_a_text
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "No wallpapers available"
                        color: Theme.text_color
                        font.bold: true
                        font.pixelSize: 13
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Paste an image here to add it (Ctrl + V)"
                        color: Theme.color_4
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }
}