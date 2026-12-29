import QtQuick

BarButton {
    id: wifi

    property bool connected: false
    property string ssid: ""
    property int strength: 0

    readonly property var levelIcons: ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"]
    readonly property string icon: !connected ? "󰤮" : levelIcons[Math.max(0, Math.min(Math.floor(strength / 25), 4))]

    fontSize: 12
    label: icon + " " + (connected ? strength + "%" : "off")
    textColor: connected ? "#c6d0f5" : "#565f89"
    tooltip: connected ? "󰤨  " + ssid + "\nSignal: " + strength + "%" : "Not connected"
    command: ["kitty", "-e", "nmtui"]     // click: network menu

    // prints the active network as "yes:SSID:SIGNAL", nothing if not connected
    Poller {
        interval: 4000
        script: "nmcli -t -f ACTIVE,SSID,SIGNAL dev wifi 2>/dev/null | grep '^yes' | head -n1"
        onResult: out => {
            const parts = out.split(":");
            wifi.connected = out !== "";
            wifi.strength = out ? parseInt(parts[parts.length - 1]) || 0 : 0;
            wifi.ssid = parts.slice(1, -1).join(":");
        }
    }
}
