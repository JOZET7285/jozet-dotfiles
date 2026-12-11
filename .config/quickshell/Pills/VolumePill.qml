import QtQuick
import "../Components"
import Jozet.System 1.0

BasePill {
    id: appsPill

    popupId: "volume"

    property var pbdi: SystemManager.playbackDeviceInfo

    icon: {
        if(pbdi && pbdi.isMuted) return "\uf026"
        if(pbdi && pbdi.volume > 75.0) return "\uf028"
        if(pbdi && pbdi.volume > 25.0) return "\uf027"
        return "\uf026"
    }
    text: pbdi ? pbdi.isMuted ? "X" : pbdi.volume + "%" : "0%" 

    color_icon: pbdi.isMuted ? Theme.color_r : Theme.text_color
    color_text: pbdi.isMuted ? Theme.color_r : Theme.color_a_text

    activeColor: Theme.accent_object
}