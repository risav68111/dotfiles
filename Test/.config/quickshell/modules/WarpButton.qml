import QtQuick

BarButton {
    id: warp

    property string status: ""      // whatever warp_status.sh prints (the glyph)

    // show the script's glyph; fall back to a placeholder until the first poll
    label: status !== "" ? status : "?"
    fontSize: 15

    command: ["warp-cli", "connect"]           // left click
    rightCommand: ["warp-cli", "disconnect"]   // right click

    Poller {
        script: "~/.config/scripts/warp_status.sh"
        onResult: out => warp.status = out
    }
}
