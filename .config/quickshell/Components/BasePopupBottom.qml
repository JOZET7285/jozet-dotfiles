import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Components/"
import Jozet.System 1.0

FocusScope {
    id: basePopupRoot

    property bool open: false
    property bool animating: false
    property int customWidth: 300
    property int customHeight: 0
    property string ipcTarget: ""
    property bool shadows: SystemManager.getSetting("theme.panel.shadows") === true
    
    property Component popupContent: null

    Connections {
        target: SystemManager
        function onRiceSettingsChanged(){
            basePopupRoot.shadows = SystemManager.getSetting("theme.panel.shadows") === true
        }
    }

    focus: true
    width: customWidth
    height: (open || animating) && contentLoader.item ? contentLoader.item.popupHeight : 0    
    visible: open || animating

    onOpenChanged: {
        if (open) {
            contentLoader.active = true;
        } else {
            if (contentLoader.item) {
                contentLoader.item.startCloseAnimation();
            }
        }
    }

    IpcHandler {
        target: basePopupRoot.ipcTarget
        enabled: target !== undefined && target !== ""
        function toggle(): void { basePopupRoot.open = !basePopupRoot.open }
        function show(): void { basePopupRoot.open = true }
        function hide(): void { basePopupRoot.open = false }
    }

    Loader {
        id: contentLoader
        anchors.fill: parent
        active: false
        sourceComponent: wrapperComponent
    }

    Component {
        id: wrapperComponent

        Item {
            id: internalRoot
            anchors.fill: parent

            readonly property int popupHeight: basePopupRoot.customHeight > 0 
                                               ? basePopupRoot.customHeight 
                                               : (loaderForContent.implicitHeight + 40)

            Component.onCompleted: {
                container.y = internalRoot.popupHeight; 
                basePopupRoot.animating = true;
                openAnim.start();
            }

            function startCloseAnimation() {
                basePopupRoot.animating = true;
                closeAnim.start();
            }

            Rectangle {
                id: container
                width: parent.width
                height: internalRoot.popupHeight
                color: Theme.color_1_solid
                radius: 10
                clip: true
                border {
                    color: Theme.color_3_solid
                    width: 1
                }

                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: basePopupRoot.shadows
                    shadowBlur: 0.7
                    shadowColor: Theme.dark_1
                    shadowVerticalOffset: 7
                    shadowHorizontalOffset: 0
                    shadowScale: 1.015
                }
                
                Loader {
                    id: loaderForContent
                    anchors.fill: parent
                    anchors.margins: 10
                    sourceComponent: basePopupRoot.popupContent

                    Timer {
                        id: focusDelayTimer
                        interval: 50 
                        running: false
                        onTriggered: {
                            if (loaderForContent.item) {
                                loaderForContent.item.forceActiveFocus();
                            }
                        }
                    }

                    onLoaded: {
                        focusDelayTimer.start();
                    }
                }
            }

            ParallelAnimation {
                id: openAnim
                SpringAnimation {
                    target: container
                    property: "y"
                    to: 0
                    duration: 350
                    spring: 3.5
                    damping: 0.3
                }
                onStopped: { basePopupRoot.animating = false; }
            }

            ParallelAnimation {
                id: closeAnim
                PropertyAnimation {
                    target: container
                    property: "y"
                    to: internalRoot.popupHeight 
                    duration: 220
                    easing.type: Easing.InCubic
                }
                onStopped: {
                    basePopupRoot.animating = false
                    contentLoader.active = false
                    gc()
                }
            }
        }
    }
}
