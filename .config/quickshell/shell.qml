//! IconTheme Papirus

import Quickshell
import QtQuick
import Quickshell.Io
import "./Components"
import Jozet.System 1.0

ShellRoot {
    Component.onCompleted: SystemManager.scanBluetooth(true)

    IpcHandler {
        target: "session"
        function lock(): void {
            SystemManager.lockSession()
        }
    }

    Variants {
        model: Quickshell.screens
        Main {
            required property var modelData
            targetScreen: modelData
            visible: !SystemManager.locked
        }
    }

 /*   Variants {
        model: Quickshell.screens
        BottomHoverZone {
            required property var modelData
            visible: !SystemManager.locked
        }
    }

    Loader {
        active: SystemManager.locked
        sourceComponent: Component {
            Variants {
                model: Quickshell.screens
                LockScreen {
                    required property var modelData
                    visible: SystemManager.locked
                }
            }
        }
    }
    */
}