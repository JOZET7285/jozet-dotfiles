import QtQuick
import "../Components"
import Jozet.System 1.0

BasePill {
    id: clockPill

    property string currentHour: "00"
    property string currentMin: "00"
    property string periodo: "am"
    
    Timer {
        id: clockTimer
        interval: 500
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            var now = new Date()
            periodo = Qt.formatDateTime(new Date(), "hh") >= 12 ? "pm" : "am" 
            currentHour = Qt.formatDateTime(new Date(), "hh")
            currentMin = Qt.formatDateTime(new Date(), "mm")

        }
    }

    text: currentHour%12 + ":" + currentMin + periodo

    activeColor: Theme.accent_object
}