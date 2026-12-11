import QtQuick
import "../Components"
import Jozet.System 1.0

BasePill {
    id: appsPill

    text: SystemManager.weather
    color_text: {
        let patron = /\+?(\d+)°/;
        let weather = (SystemManager.weather).match(patron);
        if (weather && weather[1]) {
            let temperatura = parseInt(weather[1], 10);
            
            if (temperatura < 15) {
                return Theme.color_a_text;
            } if ( temperatura < 23) {
                return Theme.accentText("g");
            } if (temperatura < 30) {
                return Theme.accentText("y");
            } if (temperatura < 35) {
                return Theme.accentText("o");
            }
            else {
                return Theme.accentText("r");
            }
        }
        return Theme.text_color;
    }

    activeColor: Theme.accent_object
}