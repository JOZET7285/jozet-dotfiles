import QtQuick
import "../Components"
import Jozet.System 1.0

BasePill {
    id: appsPill
    popupId: "bluetooth"
    
    icon: "\uf293"
    text: {
        let devices = SystemManager.availableBluetoothDevices;
        let connectedOnly = devices.filter(device => device.connected === true);
        if (Theme.compactMode) return "";
        if (connectedOnly.length === 0) return "Disconnected";
        return connectedOnly[Math.min(bluetoothPill.currentDeviceIndex, connectedOnly.length - 1)].name;
    }
    color_text: {   
        let devices = SystemManager.availableBluetoothDevices;
        let connectedOnly = devices.filter(device => device.connected === true);
        
        if(connectedOnly.length === 0) return Theme.color_a_text
        return Theme.color_g_text
    }

    activeColor: Theme.accent_object

}