import QtQuick

BarButton {
    id: battery

    property int pct: 0
    property string status: "Unknown"      // Charging, Discharging, Full, Not charging
    property bool present: false

    readonly property bool charging: status === "Charging" || status === "Full"
    readonly property var levelIcons: ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]

    visible: present
    fontSize: 12
    label: (charging ? "󰂄" : levelIcons[Math.max(0, Math.min(Math.floor(pct / 10), 9))]) + " " + pct + "%"
    textColor: charging ? "#9ece6a" : pct <= 20 ? "#f7768e" : "#c6d0f5"

    // prints e.g. "88 Charging"; prints nothing on machines without a battery
    Poller {
        interval: 5000
        script: "b=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1); " +
            "[ -n \"$b\" ] && echo \"$(cat $b/capacity) $(cat $b/status)\""
        onResult: out => {
            battery.present = out !== "";
            if (!out)
                return;
            const i = out.indexOf(" ");
            battery.pct = parseInt(out.substring(0, i)) || 0;
            battery.status = out.substring(i + 1);
        }
    }
}
