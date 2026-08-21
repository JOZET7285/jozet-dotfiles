import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import QtQuick.Effects
import "Components"

PanelWindow {
    id: lockWindow
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: screen.height

    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "lockscreen"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    color: Qt.rgba(0, 0, 0, 0.5)

    Component.onCompleted: refreshApps()

    property bool loginError: false
    property var activeApps: []

    property url faceImage: {
        let configHome = Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME"));
        return "file:/" + configHome + "/.local/share/jzt/assets/.face";
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property string currentTime: Qt.formatDateTime(clock.date, "hh:mm")
    readonly property string currentDate: Qt.formatDateTime(clock.date, "ddd, dd MMM")

    property var modelData
    screen: modelData

    function tryLogin() {
        if (passwordInput.text.length === 0) return

        if (SystemManager.authenticateUser(SystemManager.currentUsername, passwordInput.text)) {
            loginError = false
            SystemManager.unlockSession()
        } else {
            passwordInput.text = ""
            loginError = true
        }
    }

    // Caché de lookups de DesktopEntries: el escaneo es caro y se repite
    // por cada app abierta en cada render de la barra superior.
    property var _entryCache: ({})
    function findByClass(className) {
        if (!className) return null
        if (_entryCache[className] !== undefined) return _entryCache[className]
        var found = null
        var apps = DesktopEntries.applications.values || []
        for (var i = 0; i < apps.length; i++) {
            var e = apps[i]
            if (e && e.startupClass && e.startupClass === className) {
                found = e
                break
            }
        }
        if (!found) found = DesktopEntries.heuristicLookup(className) || null
        _entryCache[className] = found
        return found
    }

    function refreshApps() {
        let list = []
        let monitors = SystemManager.workspaces || []
        for (let m = 0; m < monitors.length; m++) {
            let wss = monitors[m].workspaces || []
            for (let w = 0; w < wss.length; w++) {
                let apps = wss[w].apps || []
                for (let a = 0; a < apps.length; a++)
                    list.push({ "class": apps[a].class, "title": apps[a].title })
            }
        }
        activeApps = list
    }

    Connections {
        target: SystemManager

        function onWorkspacesChanged() {
            refreshApps()
        }
    }

    Image {
        id: screenshotImg
        anchors.fill: parent
        source: SystemManager.getWallpaperCachePath(modelData.name)
        visible: false
        cache: false
    }

    MultiEffect {
        anchors.fill: parent
        source: screenshotImg
        blurEnabled: true
        opacity: SystemManager.getSetting("display.lockscreen.blur")
        blurMax: 100
        blur: 1.0
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.5)
    }

    RowLayout {
        id: mainLockContent
        anchors.fill: parent
        spacing: 0
        opacity: 0

        Rectangle {
            id: leftDiv
            Layout.preferredWidth: mainLockContent.width * 0.2
            Layout.fillHeight: true
            color: Theme.color_2
            z: 10
            visible: SystemManager.getSetting("display.lockscreen.leftLand")

            ColumnLayout {
                anchors.fill: parent
                spacing: 20
                anchors.margins: 15

                Item { Layout.preferredHeight: 200 }
                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            Layout.fillWidth: true
                            text: currentTime
                            font.pixelSize: 50
                            font.bold: true
                            color: Theme.color_a_text
                        }
                        Text {
                            text: currentDate
                            font.pixelSize: 15
                            color: Theme.text_color_secondary
                        }
                    }
                    Text {
                        text: SystemManager.weather
                        font.pixelSize: 25
                        font.bold: true
                        color: Theme.color_a_text
                    }
                }

                LockCalendar { Layout.fillWidth: true }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: Theme.color_4 }

                LockNotifications {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: SystemManager.getSetting("display.lockscreen.notifications")
                }
                Item {
                    visible: !SystemManager.getSetting("display.lockscreen.notifications")
                    Layout.fillHeight: true
                }
            }
        } // Left Island

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                Item {
                    id: appsDiv
                    Layout.preferredWidth: parent.width * 0.5
                    Layout.preferredHeight: 50
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                    Layout.topMargin: 50

                    Rectangle {
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                        }
                        height: 30
                        color: Theme.color_2
                        radius: 10
                        RowLayout {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 5
                            Repeater {
                                model: lockWindow.activeApps
                                Rectangle {
                                    width: 25
                                    height: 25
                                    color: Theme.color_3
                                    radius: 4

                                    property var desktopEntry: lockWindow.findByClass(modelData.class)

                                    Image {
                                        id: iconImage
                                        anchors.fill: parent
                                        anchors.margins: 2
                                        source: Quickshell.iconPath(desktopEntry && desktopEntry.icon ? desktopEntry.icon : "application-x-executable")
                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                        sourceSize: Qt.size(width * 2, height * 2)
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        visible: iconImage.status !== Image.Ready
                                        text: "\uf108"
                                        font.pixelSize: 12
                                        color: Theme.text_color_secondary
                                    }

                                    MouseArea {
                                        id: appHover
                                        anchors.fill: parent
                                        hoverEnabled: true
                                    }

                                    Rectangle {
                                        anchors.top: parent.bottom
                                        anchors.horizontalCenter: parent.horizontalCenter

                                        z: -10
                                        opacity: appHover.containsMouse ? 1 : 0
                                        visible: opacity > 0.3
                                        color: Theme.color_2
                                        bottomLeftRadius: 5
                                        bottomRightRadius: 5

                                        width: tooltipText.implicitWidth + 12
                                        height: 30
                                        Behavior on opacity { NumberAnimation { duration: 150 } }

                                        Text {
                                            id: tooltipText
                                            anchors.centerIn: parent
                                            text: modelData.title
                                            font.bold: true
                                            font.pixelSize: 12
                                            color: Theme.text_color
                                        }
                                    }
                                }
                            }
                        }
                    }

                }

                Item {
                    id: centralDiv
                    Layout.preferredWidth: mainLockContent.width * 0.45
                    Layout.preferredHeight: mainLockContent.height * 0.5
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                    clip: true

                    Rectangle {
                        anchors.fill: parent
                        color: Theme.color_1_solid
                        opacity: SystemManager.getSetting("display.lockscreen.opacity")
                        radius: 50
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 15

                        Rectangle {
                            color: Theme.color_3
                            radius: 10
                            Layout.preferredWidth: 300
                            Layout.preferredHeight: 220
                            ColumnLayout {
                                anchors.centerIn: parent
                                Item {
                                    width: 150
                                    height: 150
                                    Image {
                                        id: artImage
                                        anchors.fill: parent
                                        source: faceImage
                                        fillMode: Image.PreserveAspectCrop
                                        visible: false
                                    }
                                    MultiEffect {
                                        anchors.fill: parent
                                        source: artImage
                                        maskEnabled: true
                                        maskSource: artMask
                                    }
                                    Item {
                                        id: artMask
                                        width: parent.width
                                        height: parent.height
                                        visible: false
                                        layer.enabled: true
                                        Rectangle {
                                            anchors.fill: parent
                                            radius: 10
                                            color: Theme.color_1_solid
                                        }
                                    }
                                }

                                Text {
                                    text: SystemManager.currentUsername
                                    color: Theme.text_color
                                    font.pixelSize: 30
                                    font.bold: true
                                    Layout.alignment: Qt.AlignHCenter
                                }
                            }
                        }

                        TextField {
                            id: passwordInput
                            placeholderText: "Password"
                            echoMode: TextInput.Password
                            horizontalAlignment: TextInput.AlignHCenter
                            color: Theme.text_color
                            Layout.preferredWidth: 250
                            Layout.alignment: Qt.AlignHCenter
                            focus: true
                            background: Rectangle {
                                color: Theme.color_3
                                radius: 10
                            }
                            onAccepted: tryLogin()
                        }
                        Text {
                            text: "Incorrect Password"
                            color: Theme.color_r_text
                            font.pixelSize: 12
                            visible: loginError
                            Layout.alignment: Qt.AlignHCenter
                        }

                        Button {
                            text: "Login"
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: 120
                            contentItem: Text {
                                text: parent.text
                                color: Theme.text_color
                                horizontalAlignment: Text.AlignHCenter
                            }
                            background: Rectangle {
                                color: Theme.color_4
                                radius: 10
                            }
                            onClicked: tryLogin()
                        }
                    }
                } // Central Island

                LockMediaCard {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 40
                }

                Item { Layout.preferredHeight: 200; visible: !SystemManager.mediaHasPlayer }
            }
        }

        Rectangle {
            id: rightDiv
            Layout.preferredWidth: mainLockContent.width * 0.2
            Layout.fillHeight: true
            color: Theme.color_2
            z: 10
            visible: SystemManager.getSetting("display.lockscreen.rightLand")

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20

                LockStatsPanel {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
            }
        } // Right Island
    }

    Item {
        id: animationOverlay
        anchors.fill: parent
        z: 999

        Rectangle {
            id: leftDoor
            width: parent.width / 2
            height: parent.height
            color: Theme.color_1_solid
            x: -width
        }

        Rectangle {
            id: rightDoor
            width: parent.width / 2
            height: parent.height
            color: Theme.color_1_solid
            x: parent.width
        }
    }

    SequentialAnimation {
        running: true

        ParallelAnimation {
            NumberAnimation {
                target: leftDoor
                property: "x"
                to: 0
                duration: 350
                easing.type: Easing.OutQuint
            }
            NumberAnimation {
                target: rightDoor
                property: "x"
                to: lockWindow.width / 2
                duration: 350
                easing.type: Easing.OutQuint
            }
        }
        PropertyAction { target: mainLockContent; property: "opacity"; value: 1 }

        PauseAnimation { duration: 200 }

        ParallelAnimation {
            NumberAnimation {
                target: leftDoor
                property: "x"
                to: -lockWindow.width / 2
                duration: 450
                easing.type: Easing.InOutCubic
            }
            NumberAnimation {
                target: rightDoor
                property: "x"
                to: lockWindow.width
                duration: 450
                easing.type: Easing.InOutCubic
            }
        }

        PropertyAction { target: animationOverlay; property: "visible"; value: false }
    }
}
