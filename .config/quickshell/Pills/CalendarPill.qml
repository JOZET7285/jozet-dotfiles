import QtQuick
import "../Components"

BasePill {
    id: calendarPill

    popupId: "today"

    text: currentDate

    property string currentDate: "00-00-0000"
    Timer {
        id: clockTimer
        interval: 400
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            var now = new Date()
            currentDate = Qt.formatDateTime(new Date(), "dd-MM-yyyy")
        }
    }

    activeColor: Theme.accent_object

}