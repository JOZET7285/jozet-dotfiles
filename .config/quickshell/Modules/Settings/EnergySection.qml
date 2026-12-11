import Jozet.System 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import QtQuick.Window
import "../../Components/"

Component {
    id: energySection

    ScrollView {
        id: control
        padding: 5
        clip: true

        ColumnLayout {
            id: root
            width: control.availableWidth
            spacing: 8
            readonly property var rs: SystemManager.riceSettings
            property string activeKey: SystemManager.getSetting("energy.active_profile") || "balanced"

            Connections {
                target: SystemManager
                function onRiceSettingsChanged() {
                    root.activeKey = SystemManager.getSetting("energy.active_profile") || "balanced"
                }
            }

            function get(key) {
                var parts = key.split(".")
                var v = rs
                for (var i = 0; i < parts.length; i++) {
                    if (v === undefined || v === null) return undefined
                    v = v[parts[i]]
                }
                return v
            }

            Text { 
                text: "Energy"
                font.pixelSize: 16 
                font.bold: true
                color: Theme.text_color
            }
            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.color_3 }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 35
                Layout.leftMargin: 15
                Layout.rightMargin: 15
                color: Theme.color_2
                radius: 4
                RowLayout {
                    anchors.fill: parent
                    spacing: 10
                    Text {
                        Layout.leftMargin: 20
                        text: "Battery:"
                        font.pixelSize: 12
                        color: Theme.text_color
                        font.bold: true
                    }
                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.color_3 }
                    Text {
                        Layout.rightMargin: 20
                        text: SystemManager.batteryInfo.percentage + "% (" + SystemManager.batteryInfo.status + ")"
                        font.pixelSize: 12
                        color: Theme.text_color
                    }
                }
            }
            

            Item { Layout.preferredHeight: 8 }

            Text { 
                text: "Active Profile" 
                font.pixelSize: 14 
                font.bold: true 
                color: Theme.text_color 
            }
            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.color_3 }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 130
                Layout.leftMargin: 15
                Layout.rightMargin: 15
                color: Theme.color_2
                radius: 4
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 2
                    Repeater {
                        model: [
                            { key: "saver",    label: "Saver",     icon: "\uf06c" },
                            { key: "balanced", label: "Balanced",  icon: "\uf24e" },
                            { key: "perform",  label: "Perform", icon: "\uf0e7" }
                        ]
                        delegate: Rectangle {
                            Layout.fillWidth: parent.width
                            height: 35
                            Layout.leftMargin: 10
                            Layout.rightMargin: 10
                            radius: 6
                            color: root.activeKey === modelData.key ? Theme.color_3 : "transparent"
                            border.color: root.activeKey === modelData.key ? Theme.color_a_text : Theme.color_3
                            border.width: 2

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 20
                                anchors.rightMargin: 20
                                spacing: 8

                                Text {
                                    text: modelData.icon
                                    font.pixelSize: 12
                                    color: root.activeKey === modelData.key ? Theme.color_a_text : Theme.text_color
                                }
                                Text {
                                    text: modelData.label
                                    font.pixelSize: 12
                                    font.bold: root.activeKey === modelData.key
                                    color: root.activeKey === modelData.key ? Theme.color_a_text : Theme.text_color
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: "Brightness: " + (root.get("energy.profiles." + modelData.key + ".brightness") || 0) + "%"
                                    font.pixelSize: 11
                                    color: Theme.text_color
                                    opacity: 0.6
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.activeKey = modelData.key
                                    SystemManager.setSetting("energy.active_profile", modelData.key)
                                }
                            }
                        }
                    }
                }
            }
            
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: profileSettingsColumn.implicitHeight + 10
                Layout.leftMargin: 15
                Layout.rightMargin: 15
                color: Theme.color_2
                radius: 4
                ColumnLayout {
                    id: profileSettingsColumn
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 5
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: 30
                        Layout.rightMargin: 30
                        spacing: 10
                        Text { 
                            text: "Brightness:" 
                            font.pixelSize: 12 
                            color: Theme.text_color 
                            Layout.preferredWidth: 120 
                        }
                        Slider {
                            Layout.fillWidth: true
                            id: brightnessSlider
                            from: 5; to: 100; stepSize: 1

                            function sync() {
                                value = root.get("energy.profiles." + root.activeKey + ".brightness") || 80
                            }
                            Connections {
                                target: root
                                function onActiveKeyChanged() { brightnessSlider.sync() }
                                function onRsChanged() { brightnessSlider.sync() }
                            }
                            Component.onCompleted: sync()
                            value: root.get("energy.profiles." + root.activeKey + ".brightness") || 80
                            onMoved: SystemManager.setBrightnessPersist(Math.round(value))
                            background: Rectangle {
                                x: brightnessSlider.leftPadding
                                y: brightnessSlider.topPadding + brightnessSlider.availableHeight / 2 - height / 2
                                implicitHeight: 6; implicitWidth: brightnessSlider.availableWidth
                                height: implicitHeight; radius: 3; color: Theme.color_3
                                Rectangle {
                                    width: brightnessSlider.visualPosition * parent.width
                                    height: parent.height; color: Theme.color_a_text; radius: 3
                                }
                            }
                            handle: Rectangle {
                                x: brightnessSlider.leftPadding + brightnessSlider.visualPosition * (brightnessSlider.availableWidth - width)
                                y: brightnessSlider.topPadding + brightnessSlider.availableHeight / 2 - height / 2
                                implicitWidth: 12; implicitHeight: 12; radius: 6
                                 color: brightnessSlider.pressed ? Theme.color_a_text : Theme.color_a_text
                            }
                        }
                        Text { 
                            text: brightnessSlider.value.toFixed(0) + "%" 
                            font.pixelSize: 12
                            color: Theme.text_color
                            Layout.preferredWidth: 35
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: 30
                        Layout.rightMargin: 30
                        spacing: 10
                        Text { 
                            text: "Display:"
                            font.pixelSize: 12
                            color: Theme.text_color 
                            Layout.preferredWidth: 120 
                        }
                        Rectangle {
                            Layout.preferredWidth: 28 
                            Layout.preferredHeight: 28 
                            radius: 6 
                            color: Theme.color_3
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var v = SystemManager.getSetting("energy.profiles." + root.activeKey + ".screen_timeout_min") || 5
                                    if (v > 1) SystemManager.setSetting("energy.profiles." + root.activeKey + ".screen_timeout_min", v - 1)
                                }
                            }
                            Text { 
                                anchors.centerIn: parent 
                                text: "-"
                                color: Theme.text_color 
                                font.pixelSize: 14 
                            }
                        }
                        Text {
                            text: (SystemManager.getSetting("energy.profiles." + root.activeKey + ".screen_timeout_min") || 5) + " min"
                            font.pixelSize: 12 
                            color: Theme.text_color 
                            font.bold: true
                            Layout.preferredWidth: 50 
                            horizontalAlignment: Text.AlignHCenter
                        }
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 6; color: Theme.color_3
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var v = SystemManager.getSetting("energy.profiles." + root.activeKey + ".screen_timeout_min") || 5
                                    SystemManager.setSetting("energy.profiles." + root.activeKey + ".screen_timeout_min", v + 1)
                                }
                            }
                            Text { anchors.centerIn: parent; text: "+"; color: Theme.text_color; font.pixelSize: 14 }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: 30
                        Layout.rightMargin: 30
                        spacing: 10
                        Text { text: "Suspend:"; font.pixelSize: 12; color: Theme.text_color; Layout.preferredWidth: 120 }
                        Rectangle {
                            Layout.preferredWidth: 28 
                            Layout.preferredHeight: 28 
                            radius: 6 
                            color: Theme.color_3
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var v = SystemManager.getSetting("energy.profiles." + root.activeKey + ".suspend_timeout_min") || 15
                                    if (v > 1) SystemManager.setSetting("energy.profiles." + root.activeKey + ".suspend_timeout_min", v - 1)
                                }
                            }
                            Text { anchors.centerIn: parent; text: "-"; color: Theme.text_color; font.pixelSize: 14 }
                        }
                        Text {
                            text: (SystemManager.getSetting("energy.profiles." + root.activeKey + ".suspend_timeout_min") || 15) + " min"
                            font.pixelSize: 12; color: Theme.text_color; font.bold: true
                            Layout.preferredWidth: 50; horizontalAlignment: Text.AlignHCenter
                        }
                        Rectangle {
                            Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: 6; color: Theme.color_3
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    var v = SystemManager.getSetting("energy.profiles." + root.activeKey + ".suspend_timeout_min") || 15
                                    SystemManager.setSetting("energy.profiles." + root.activeKey + ".suspend_timeout_min", v + 1)
                                }
                            }
                            Text { anchors.centerIn: parent; text: "+"; color: Theme.text_color; font.pixelSize: 14 }
                        }
                    }
                }
            }
            Item { Layout.preferredHeight: 8 }
            
            Text {
                text: "Power Profiles"
                font.pixelSize: 14
                font.bold: true
                color: Theme.text_color
            }
            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.color_3 }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: powerProfilesColumn.implicitHeight + 10
                Layout.leftMargin: 15
                Layout.rightMargin: 15
                color: Theme.color_2
                radius: 4
                ColumnLayout {
                    id: powerProfilesColumn
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 8

                    property bool customMode: SystemManager.getSetting("energy.power_profiles.custom") === true
                    Connections {
                        target: SystemManager
                        function onRiceSettingsChanged() {
                            powerProfilesColumn.customMode = SystemManager.getSetting("energy.power_profiles.custom") === true
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20
                        spacing: 10

                        Text {
                            text: powerProfilesColumn.customMode ? "Manual mode:" : "Automatic mode:"
                            font.pixelSize: 12
                            font.bold: true
                            color: powerProfilesColumn.customMode ? Theme.accentText("y") : Theme.accent_text
                            verticalAlignment: Text.AlignVCenter
                            Layout.fillWidth: true
                        }

                        Item {
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 22
                            Layout.alignment: Qt.AlignVCenter
                            Text {
                                anchors.centerIn: parent
                                text: "\uf013"
                                font.pixelSize: 10
                                color: Theme.accentText("y")
                                visible: powerProfilesColumn.customMode
                            }
                        }

                        Rectangle {
                            id: customToggle
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 22
                            radius: 11
                            color: Theme.color_1
                            MouseArea {
                                id: customMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: SystemManager.setSetting("energy.power_profiles.custom", !powerProfilesColumn.customMode)
                            }
                            Rectangle {
                                width: 18; height: 18; radius: 9
                                color: powerProfilesColumn.customMode ? Theme.color_y_text : Theme.color_a_text
                                x: powerProfilesColumn.customMode ? 20 : 2
                                anchors.verticalCenter: parent.verticalCenter
                                Behavior on x { NumberAnimation { duration: 150 } }
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                            ToolTip {
                                visible: customMa.containsMouse
                                text: powerProfilesColumn.customMode
                                    ? "Custom ON: profiles are applied manually"
                                    : "Automatic: follows battery state (charging / <20%)"
                                delay: 400
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20
                        spacing: 10
                        visible: powerProfilesColumn.customMode

                        Text {
                            text: "Custom mode: battery-based profiles are ignored. Changing the active profile or its settings enables it automatically."
                            font.pixelSize: 10
                            font.italic: true
                            color: Theme.accentText("y")
                            verticalAlignment: Text.AlignVCenter
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            Layout.preferredHeight: 26
                            Layout.preferredWidth: priorityText.width + 30
                            radius: 5
                            color: Theme.color_3
                            border.color: Theme.color_a_text
                            border.width: 1
                            Text {
                                id: priorityText
                                anchors.centerIn: parent
                                text: "Prioritize battery"
                                font.pixelSize: 10
                                font.bold: true
                                color: Theme.color_a_text
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: SystemManager.setSetting("energy.power_profiles.custom", false)
                            }
                        }
                    }

                    Repeater {
                        model: [
                            { label: "Charging:",    key: "energy.power_profiles.charging",    def: "perform" },
                            { label: "Discharging:", key: "energy.power_profiles.discharging", def: "balanced" },
                            { label: "Less than 20%:",        key: "energy.power_profiles.low",         def: "saver" }
                        ]

                        delegate: RowLayout {
                            Layout.fillWidth: true
                            Layout.leftMargin: 20
                            Layout.rightMargin: 20
                            spacing: 10

                            Text {
                                text: modelData.label
                                font.pixelSize: 12
                                font.bold: true
                                color: Theme.text_color
                                verticalAlignment: Text.AlignVCenter
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                            }

                            Column {
                                id: selectColumn
                                Layout.preferredWidth: 150
                                spacing: 3

                                property string activeProfile: SystemManager.getSetting(modelData.key) || modelData.def

                                function setProfile(profile) {
                                    SystemManager.setSetting(modelData.key, profile)
                                    selectColumn.activeProfile = profile
                                    selectColumn.menuOpen = false
                                }
                                property bool menuOpen: false

                                Rectangle {
                                    width: selectColumn.width
                                    height: 30
                                    radius: 5
                                    color: Theme.color_3
                                    border.color: selectMa.containsMouse && !selectColumn.menuOpen ? Theme.color_a_text : Theme.color_3
                                    border.width: 1

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 8
                                        spacing: 6

                                        Text {
                                            text: selectColumn.activeProfile === "perform" ? "\uf0e7"
                                                : selectColumn.activeProfile === "saver" ? "\uf06c" : "\uf24e"
                                            font.pixelSize: 11
                                            color: Theme.text_color
                                        }
                                        Text {
                                            text: selectColumn.activeProfile === "perform" ? "Perform"
                                                : selectColumn.activeProfile === "saver" ? "Saver" : "Balanced"
                                            font.pixelSize: 11
                                            color: Theme.text_color
                                            Layout.fillWidth: true
                                        }
                                        Text {
                                            text: "\uf0d7"
                                            font.pixelSize: 10
                                            color: Theme.text_color
                                            rotation: selectColumn.menuOpen ? 180 : 0
                                            Behavior on rotation { NumberAnimation { duration: 120 } }
                                        }
                                    }

                                    MouseArea {
                                        id: selectMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: selectColumn.menuOpen = !selectColumn.menuOpen
                                    }
                                }

                                Item {
                                    id: optionsContainer
                                    width: selectColumn.width
                                    clip: true
                                    enabled: selectColumn.menuOpen
                                    height: selectColumn.menuOpen
                                        ? optionsRepeater.count * 26 + Math.max(0, optionsRepeater.count - 1) * 3
                                        : 0
                                    Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                                    Repeater {
                                        id: optionsRepeater
                                        model: [
                                            { profile: "saver", icon: "\uf06c", label: "Saver" },
                                            { profile: "balanced", icon: "\uf24e", label: "Balanced" },
                                            { profile: "perform", icon: "\uf0e7", label: "Perform" }
                                        ]
                                        delegate: Rectangle {
                                            width: optionsContainer.width
                                            height: 26
                                            y: index * 29
                                            radius: 4
                                            color: optionMa.containsMouse ? Theme.color_4 : Theme.color_1
                                            border.color: selectColumn.activeProfile === modelData.profile ? Theme.color_a_text : "transparent"
                                            border.width: 1

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 10
                                                anchors.rightMargin: 8
                                                spacing: 6
                                                Text {
                                                    text: modelData.icon
                                                    font.pixelSize: 10
                                                    color: selectColumn.activeProfile === modelData.profile ? Theme.color_a_text : Theme.text_color
                                                }
                                                Text {
                                                    text: modelData.label
                                                    font.pixelSize: 11
                                                    font.bold: selectColumn.activeProfile === modelData.profile
                                                    color: selectColumn.activeProfile === modelData.profile ? Theme.color_a_text : Theme.text_color
                                                    Layout.fillWidth: true
                                                }
                                            }

                                            MouseArea {
                                                id: optionMa
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: selectColumn.setProfile(modelData.profile)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}