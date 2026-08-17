import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick.Effects
import "Components"
import "Components/Pills/BasePillSimple"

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

    Component.onCompleted: {
        generateMonth(currentMonth, currentYear);
        seedNotifications();
        refreshApps();
    }

    property var ethernet: SystemManager.ethernetInfo
    property var wifi: SystemManager.wifiInfo
    property bool loginError: false
    property var activeApps: []

    property url faceImage: {            
        let configHome = Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME"));
        return "file:/" + configHome + "/.local/share/jzt/assets/.face";
    }

    property string currentTime: Qt.formatDateTime(new Date(), "hh:mm")
    property string currentDate: Qt.formatDateTime(new Date(), "ddd, dd MMM")
    property int currentMonth: new Date().getMonth()
    property int currentYear: new Date().getFullYear()

    property var modelData
    screen: modelData

    function generateMonth(month, year) {
        calendarModel.clear();
        
        let firstDay = new Date(year, month, 1).getDay();
        firstDay = firstDay === 0 ? 6 : firstDay - 1; 
        
        let daysInMonth = new Date(year, month + 1, 0).getDate();
        let daysInPrevMonth = new Date(year, month, 0).getDate();
        
        for (let i = firstDay - 1; i >= 0; i--) {
            calendarModel.append({
                "dayText": (daysInPrevMonth - i).toString(),
                "isCurrentMonth": false,
                "isToday": false
            });
        }
        
        let today = new Date();
        for (let i = 1; i <= daysInMonth; i++) {
            let isToday = (i === today.getDate() && month === today.getMonth() && year === today.getFullYear());
            calendarModel.append({
                "dayText": i.toString(),
                "isCurrentMonth": true,
                "isToday": isToday
            });
        }
        
        let totalCells = 42;
        let remaining = totalCells - calendarModel.count;
        for (let i = 1; i <= remaining; i++) {
            calendarModel.append({
                "dayText": i.toString(),
                "isCurrentMonth": false,
                "isToday": false
            });
        }
    }

    function formatTime(us) {
        var totalSeconds = Math.floor(us / 1000000);
        var minutes = Math.floor(totalSeconds / 60);
        var seconds = totalSeconds % 60;
        return minutes + ":" + (seconds < 10 ? "0" : "") + seconds;
    }

    function seedNotifications() {
        notificationModel.clear();
        let list = SystemManager.notificationsList;
        for (let i = 0; i < list.length; i++) {
            let notif = list[i];
            notificationModel.append({
                "notifId": notif.id,
                "appName": notif.appName,
                "summary": notif.summary,
                "body": notif.body,
                "appIcon": notif.appIcon,
                "actions": notif.actions,
                "imagePath": notif.imagePath,
                "imageData": notif.imageData
            });
        }
    }

    function getActiveApps() {
        let activeApps = []
        let monitors = SystemManager.workspaces || []
        monitors.forEach((mon) => {
            (mon.workspaces || []).forEach((ws) => {
                (ws.apps || []).forEach((app) => activeApps.push(app))
            })
        })
        return activeApps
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

    function appIconName(appClass) {
        if (!appClass) return ""
        let cls = appClass.toLowerCase()
        let entries = DesktopEntries.applications.values || []
        for (let i = 0; i < entries.length; i++) {
            let e = entries[i]
            if (!e) continue
            if ((e.name || "").toLowerCase() === cls) return e.icon || ""
            if ((e.command || []).join(" ").toLowerCase().includes(cls)) return e.icon || ""
        }
        return ""
    }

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

    function findByClass(className) {
        if (!className) return null
        var apps = DesktopEntries.applications.values || []
        for (var i = 0; i < apps.length; i++) {
            var e = apps[i]
            if (e && e.startupClass && e.startupClass === className) return e
        }
        return DesktopEntries.heuristicLookup(className) || null
    }

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            currentTime = Qt.formatDateTime(new Date(), "hh:mm")
            currentDate = Qt.formatDateTime(new Date(), "ddd, dd MMM")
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

    ListModel {
        id: notificationModel
    }

    ListModel {
        id: calendarModel
    }

    ListModel {
        id: appsModel
    }

    Connections {
        target: SystemManager

        function onNotificationReceived() {
            if (SystemManager.doNotDisturb) return;

            let notif = SystemManager.latestNotification;
            notificationModel.insert(0, {
                "notifId": notif.id,
                "appName": notif.appName,
                "summary": notif.summary,
                "body": notif.body,
                "appIcon": notif.appIcon,
                "actions": notif.actions,
                "imagePath": notif.imagePath, 
                "imageData": notif.imageData  
            });
        }

        function onNotificationClosed(id) {
            for (let i = 0; i < notificationModel.count; i++) {
                if (notificationModel.get(i).notifId === id) {
                    notificationModel.remove(i, 1);
                    break;
                }
            }
        }

        function onWorkspacesChanged() {
            refreshApps()
        }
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

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 20
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.05; color: Theme.color_a_text }
                        GradientStop { position: 0.95; color: Theme.color_a_text }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                    RowLayout {
                        anchors.fill: parent
                        spacing: 0
                        Repeater {
                            model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                            Text {
                                Layout.fillWidth: true
                                text: modelData
                                horizontalAlignment: Text.AlignHCenter
                                font.bold: true
                                color: Theme.color_1
                            }
                        }
                    }
                }

                GridLayout {
                    id: calendarGrid
                    Layout.fillWidth: true
                    Layout.preferredHeight: 120
                    columns: 7
                    rowSpacing: 10
                    columnSpacing: 0

                    Repeater {
                        model: calendarModel
                        
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 20
                            color: model.isToday ? Theme.color_a_text : "transparent"
                            radius: 5
                            Text {
                                anchors.centerIn: parent
                                text: model.dayText
                                font.bold: model.isToday
                                color: {
                                    if (model.isToday) return Theme.color_1; 
                                    if (!model.isCurrentMonth) return Theme.color_3;
                                    return Theme.text_color;
                                }
                            }
                        }
                    }
                }
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: Theme.color_4 }
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: SystemManager.getSetting("display.lockscreen.notifications")
                    ColumnLayout {
                        anchors.fill: parent
                        ListView {
                            id: notifList
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            spacing: 8
                            model: notificationModel

                            delegate: Rectangle {
                                id: notifItem
                                property var parentNotifId: model.notifId
                                property bool displayed: false

                                width: notifList.width
                                height: 70 + (displayed ? dynamicContent.implicitHeight : 0)
                                radius: 10
                                color: Theme.color_1

                                Behavior on height { NumberAnimation { duration: 200 } }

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
                                        visible: model.appIcon !== undefined && model.appIcon !== ""

                                        Image {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            source: (model.appIcon !== undefined && model.appIcon !== "") 
                                                    ? Quickshell.iconPath(model.appIcon) 
                                                    : ""
                                            fillMode: Image.PreserveAspectFit
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 4

                                        Text {
                                            text: model.summary !== undefined && model.summary !== "" ? model.summary : model.appName
                                            color: Theme.color_a_text
                                            font.pixelSize: 13
                                            font.bold: true
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignTop
                                        }

                                        Text {
                                            Layout.alignment: Qt.AlignTop
                                            text: model.body
                                            color: Theme.text_color
                                            font.pixelSize: 11
                                            elide: Text.ElideRight
                                            maximumLineCount: displayed ? 10 : 2 
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }

                                        ColumnLayout {
                                            id: dynamicContent
                                            Layout.fillWidth: true
                                            spacing: 6
                                            visible: notifItem.displayed 

                                            Rectangle {
                                                Layout.fillWidth: true 
                                                Layout.preferredHeight: visible ? 120 : 0
                                                radius: 8
                                                color: Theme.color_3
                                                visible: (model.imagePath !== undefined && model.imagePath !== "") || 
                                                        (model.imageData !== undefined && model.imageData !== "") ? 1 : 0

                                                Behavior on Layout.preferredHeight { NumberAnimation { duration: 250 } }

                                                Image {
                                                    anchors.fill: parent
                                                    anchors.margins: 4
                                                    source: (model.imagePath !== undefined && model.imagePath !== "") ? 
                                                        model.imagePath : (model.imageData !== undefined && model.imageData !== "") ? 
                                                        "data:image/png;base64," + model.imageData : ""
                                                    fillMode: Image.PreserveAspectFit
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
                                                onClicked: {
                                                    SystemManager.closeNotification(model.notifId)
                                                }
                                            }
                                        }

                                        Text {
                                            text: notifItem.displayed ? "\uf106" : "\uf107"
                                            color: Theme.text_color_secondary
                                            font.family: "FontAwesome" 
                                            font.pixelSize: 14
                                            Layout.alignment: Qt.AlignHCenter
                                            
                                            visible: model.imagePath || model.imageData || model.actions
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    notifItem.displayed = !notifItem.displayed
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: "No notifications"
                                color: Theme.text_color_secondary
                                font.pixelSize: 13
                                font.italic: true
                                visible: notifList.count === 0
                            }
                        }
                    }
                }
                Item { visible: !SystemManager.getSetting("display.lockscreen.notifications"); Layout.fillHeight: true}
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
                            text: "Incorrect P1assword"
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

                Rectangle {
                    id: mediaCard
                    Layout.preferredWidth: 500
                    Layout.preferredHeight: 200
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 40
                    color: Theme.color_1
                    radius: 10
                    visible: SystemManager.getSetting("display.lockscreen.mediaLand") && SystemManager.mediaHasPlayer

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
                                    text: formatTime(SystemManager.mediaPositionUs)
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
                                    text: formatTime(SystemManager.mediaLengthUs)
                                    color: Theme.color_a_text
                                    font.pixelSize: 10
                                }
                            }

                            RowLayout {
                                id: mediaPillsRow
                                spacing: 8
                                Layout.alignment: Qt.AlignHCenter
                                Layout.preferredHeight: 26

                                Rectangle {
                                    Layout.preferredHeight: mediaPillsRow.height - 5
                                    Layout.preferredWidth: pillContent0.implicitWidth + 25
                                    color: "transparent"
                                    RowLayout {
                                        id: pillContent0
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 5
                                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                                        Text {
                                            Layout.alignment: Qt.AlignVCenter
                                            text: "\uf04a"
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
                                        onClicked: SystemManager.mediaPrevious()
                                    }
                                }
                                Rectangle {
                                    Layout.preferredHeight: mediaPillsRow.height - 5
                                    Layout.preferredWidth: pillContent1.implicitWidth + 25
                                    color: "transparent"
                                    RowLayout {
                                        id: pillContent1
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 5
                                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                                        Text {
                                            Layout.alignment: Qt.AlignVCenter
                                            text: SystemManager.mediaPlaying ? "\uf04c" : "\uf04b"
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
                                        onClicked: SystemManager.mediaPlayPause()
                                    }
                                }
                                Rectangle {
                                    Layout.preferredHeight: mediaPillsRow.height - 5
                                    Layout.preferredWidth: pillContent2.implicitWidth + 25
                                    color: "transparent"
                                    RowLayout {
                                        id: pillContent2
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 5
                                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                                        Text {
                                            Layout.alignment: Qt.AlignVCenter
                                            text: "\uf04e"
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
                                        onClicked: SystemManager.mediaNext()
                                    }
                                }
                            }
                        }
                    }
                }

                Item { Layout.preferredHeight: 200; visible: !SystemManager.mediaHasPlayer}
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
                Item { Layout.fillHeight: true }

                Repeater {
                    model: [
                        { "key": "RAM", "icon": "\uf233", "data": SystemManager.ramInfo.usagePercent,  "type": "%", "controls": [25, 50, 75, 100] },
                        { "key": "CPU", "icon": "\uf2db", "data": SystemManager.cpuUsage, "type": "%", "controls": [25, 50, 75, 100] },
                        { "key": "Temp", "icon": "\uf2c9", "data": SystemManager.maxTemp, "type": "°C", "controls": [70, 80, 90, 100] }
                    ]
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 100
                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 5
                            Text {
                                Layout.leftMargin: 40
                                Layout.topMargin: 20
                                text: modelData.key
                                font.pixelSize: 18
                                color: Theme.color_a_text
                                font.bold: true
                            }
                            RowLayout {
                                Text {
                                    text: modelData.icon
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: Theme.text_color
                                }
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 10
                                    color: Theme.color_3
                                    radius: 5
                                    Rectangle {
                                        anchors{
                                            top: parent.top
                                            bottom: parent.bottom
                                            left: parent.left
                                        }
                                        width: Math.min(( parent.width / 100 ) * modelData.data, parent.width)
                                        radius: 5 
                                        color: {
                                            if (modelData.data < modelData.controls[0]) return Theme.color_a_text
                                            else if (modelData.data < modelData.controls[1]) return Theme.color_y_text
                                            else if (modelData.data < modelData.controls[2]) return Theme.color_o_text
                                            return Theme.color_r_text
                                        }
                                    }
                                }
                                Text {
                                    text: modelData.data + modelData.type
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: Theme.text_color
                                }
                            }
                            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: Theme.color_4 }
                        }
                    }
                }

                Item {
                    visible: SystemManager.batteryInfo.status !== "No battery"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 5
                        Text {
                            Layout.leftMargin: 40
                            Layout.topMargin: 20
                            text: "Battery"
                            font.pixelSize: 18
                            color: Theme.color_a_text
                            font.bold: true
                        }
                        RowLayout {
                            Text {
                                text: {
                                    if (SystemManager.batteryInfo.batStatus === "Charging") return "\uf0e7"
                                    else if (SystemManager.batteryInfo.batStatus === "Full") return "\uf240"
                                    else {
                                        if (SystemManager.batteryInfo.percentage > 80) return "\uf240"
                                        if (SystemManager.batteryInfo.percentage > 60) return "\uf241"
                                        if (SystemManager.batteryInfo.percentage > 40) return "\uf242"
                                        if (SystemManager.batteryInfo.percentage > 20) return "\uf243"
                                        return "\uf244"
                                    }
                                }
                                font.pixelSize: 12
                                font.bold: true
                                color: {
                                    if(SystemManager.batteryInfo.percentage === "Charging") return Theme.color_g_text
                                    else if (SystemManager.batteryInfo.percentage === "Full") return Theme.text_color
                                    else{
                                        if (SystemManager.batteryInfo.percentage > 90) return Theme.text_color
                                        if (SystemManager.batteryInfo.percentage > 60) return Theme.color_y_text
                                        if (SystemManager.batteryInfo.percentage > 30) return Theme.color_o_text
                                        return Theme.color_r_text
                                    }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 10
                                color: Theme.color_3
                                radius: 5
                                Rectangle {
                                    anchors{
                                        top: parent.top
                                        bottom: parent.bottom
                                        left: parent.left
                                    }
                                    width: ( parent.width / 100 ) * SystemManager.batteryInfo.percentage
                                    radius: 5 
                                    color: {
                                        if (SystemManager.batteryInfo.percentage > 90) return Theme.color_a_text
                                        else if (SystemManager.batteryInfo.percentage > 60) return Theme.color_y_text
                                        else if (SystemManager.batteryInfo.percentage > 30) return Theme.color_o_text
                                        return Theme.color_r_text
                                    }
                                }
                            }
                            Text {
                                text: SystemManager.batteryInfo.percentage + "%"
                                font.pixelSize: 12
                                font.bold: true
                                color: Theme.text_color
                            }
                        }
                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: Theme.color_4 }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 5
                        Text {
                            Layout.leftMargin: 40
                            Layout.topMargin: 20
                            text: "Network"
                            font.pixelSize: 18
                            color: Theme.color_a_text
                            font.bold: true
                        }
                        RowLayout {
                            Text{
                                text: "\uf0e8"
                                color: Theme.color_a_text
                                font.pixelSize: 18
                            }
                            Text{
                                text: ethernet.status == "up" ? ethernet.name : "Disconnected"
                                color: ethernet.status == "down" ? Theme.color_o : Theme.text_color
                                font.bold: true
                                font.pixelSize: 15
                            }
                            Item{
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 2
                                    color: Theme.color_3
                                }
                            }
                            Text{
                                text: "\uf1eb"
                                color: Theme.color_a_text
                                font.pixelSize: 18
                            }
                            Text{
                                text: wifi.status == "up" ? wifi.name :  "No connection"
                                color: wifi.status == "down" ? Theme.color_o : Theme.text_color
                                font.bold: true
                                font.pixelSize: 15
                            }
                        }
                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 2; color: Theme.color_4 }
                    }
                }
                Item { Layout.fillHeight: true }
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    RowLayout {
                        anchors.fill: parent
                        spacing: 10
                        Repeater {
                            model: [
                                { label: "Power Off", icon: "\uf011", executable: "/usr/bin/systemctl", args: ["poweroff"], color: "#fca5a5" },
                                { label: "Reboot", icon: "\uf021", executable: "/usr/bin/systemctl", args: ["reboot"], color: "#fde68a" },
                                { label: "Suspend", icon: "\uf186", executable: "/usr/bin/systemctl", args: ["suspend"], color: "#93c5fd" },
                                { label: "Log Out", icon: "\uf2f5", executable: "/usr/bin/hyprctl", args: ["dispatch", "hl.dsp.exit()"], color: "#c4b5fd" }
                            ]
                            Rectangle {
                                id: buttonEnergyOp
                                Layout.fillWidth: true
                                Layout.preferredHeight: 45
                                color: Theme.color_1
                                radius: 10

                                Rectangle {
                                    color: modelData.color
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    width: mouseArea.pressed ?  parent.width : 10
                                    opacity: holdEnergyTimer.running ? 1 : 0
                                    topRightRadius: 5
                                    bottomRightRadius: 5
                                    topLeftRadius: mouseArea.pressed ? 5 : 0
                                    bottomLeftRadius: mouseArea.pressed ? 5 : 0
                                    Behavior on radius { NumberAnimation { duration: 1500; easing.type: Easing.InOutQuad } }
                                    Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.InOutSine } }
                                    Behavior on width { NumberAnimation { duration: 1500; easing.type: Easing.InOutQuad } }
                                }
                                Timer {
                                    id: holdEnergyTimer
                                    interval: 1500
                                        onTriggered: {
                                        if (mouseArea.pressed) {
                                            if (modelData.label === "Lock") {
                                                SystemManager.lockSession()
                                            } else if (modelData.label === "Suspend") {
                                                SystemManager.lockSession()
                                                Quickshell.execDetached([modelData.executable, ...modelData.args])
                                            } else {
                                                Quickshell.execDetached([
                                                    modelData.executable,
                                                    ...modelData.args
                                                ])
                                            }
                                            powerPopup.open = false
                                        }
                                    }
                                }
                                MouseArea {
                                    id: mouseArea
                                    anchors.fill: parent
                                    
                                    onPressed: {
                                        holdEnergyTimer.start()
                                    }
                                    onReleased: {
                                        holdEnergyTimer.stop()
                                    }
                                }
                                ColumnLayout {
                                    anchors.centerIn: parent
                                    anchors.leftMargin: 15
                                    spacing: 5

                                    Text {
                                        text: modelData.icon
                                        font.family: Theme.iconFont
                                        color: mouseArea.pressed ? Theme.dark_1_solid : Theme.text_color    
                                        Layout.alignment: Qt.AlignHCenter

                                        Behavior on color{ColorAnimation{duration: 1500; easing.type: Easing.InOutQuad}}
                                    }

                                    Text {
                                        text: modelData.label
                                        font.pixelSize: 13
                                        color: mouseArea.pressed ? Theme.dark_1_solid : Theme.text_color
                                        Layout.alignment: Qt.AlignVCenter 
                                        
                                        Behavior on color{ColorAnimation{duration: 1500; easing.type: Easing.InOutQuad}}
                                        Behavior on opacity{ColorAnimation{duration: 1500; easing.type: Easing.InOutQuad}}
                                    }
                                }
                            }
                        }
                    }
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
