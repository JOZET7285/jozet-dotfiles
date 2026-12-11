import QtQuick
import "../Components"
import Jozet.System 1.0

BasePill {
    id: energyPill

    popupId: "energy"

    property string batStatus: SystemManager.batteryInfo.status
    property int batPercent: SystemManager.batteryInfo.percentage
    icon: {
        if (batStatus === "Charging") return "\uf0e7"
        else if (batStatus === "Full") return "\uf240"
        else {
            if (batPercent > 80) return "\uf240"
            if (batPercent > 60) return "\uf241"
            if (batPercent > 40) return "\uf242"
            if (batPercent > 20) return "\uf243"
            return "\uf244"
        }
    }
    color_icon: {
        if(batStatus === "Charging") return Theme.color_g_text
        else if (batStatus === "Full") return Theme.text_color
        else{
            if (batPercent > 90) return Theme.text_color
            if (batPercent > 60) return Theme.color_y_text
            if (batPercent > 30) return Theme.color_o_text
            return Theme.color_r_text
        }
    }
    text: batPercent + "%"
    color_text: {
        if (batStatus === "Charging") return Theme.color_g_text
        else if (batStatus === "Full") return Theme.color_a_text
        else{
            if (batPercent > 90) return Theme.color_a_text
            if (batPercent > 60) return Theme.color_y_text
            if (batPercent > 30) return Theme.color_o_text
            return Theme.color_r_text
        }
    }

    activeColor: Theme.accent_object

}