import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../Components"
import "../Modules/Energy/"

BasePopup {
    id: energyPopup

    popupId: "energy"

    popupContent: Component {
        Item {
            id: content
            implicitWidth: energyPopup.width
            implicitHeight: 200
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8
                EnergyModule {
                }
                BrightnessModule {
                }
            }
        }
    }
}