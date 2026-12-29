import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: net

    property real downSpeed: 0              // bytes per second
    property real upSpeed: 0
    property bool showUpload: false         // click the module to toggle
    property bool isHovered: false

    property real lastRx: -1
    property real lastTx: -1
    property real lastTime: 0

    function fmt(b) {
        if (b < 1024)
            return b.toFixed(0) + "B/s";
        if (b < 1024 * 1024)
            return (b / 1024).toFixed(1) + "K/s";
        if (b < 1024 * 1024 * 1024)
            return (b / 1024 / 1024).toFixed(1) + "M/s";
        return (b / 1024 / 1024 / 1024).toFixed(2) + "G/s";
    }

    readonly property string display: showUpload ? "󰇚 " + fmt(downSpeed) + "  󰕒 " + fmt(upSpeed) : "󰇚 " + fmt(downSpeed)

    // rounded to a multiple of 8, with a floor, so the bar doesn't jitter as digits change
    readonly property real contentWidth: Math.max(showUpload ? 170 : 88, Math.ceil((label.implicitWidth + 24) / 8) * 8)

    anchors.centerIn: parent
    height: parent.height
    width: parent.width
    radius: height / 2
    color: isHovered ? "#2f334d" : "#1a1b26"

    Behavior on color {
        ColorAnimation {
            duration: 120
        }
    }

    // Behavior on opacity {
    //     NumberAnimation {
    //         duration: 300
    //         easing.type: Easing.InOutQuad
    //     }
    // }

    HoverHandler {
        onHoveredChanged: net.isHovered = hovered
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: net.display
        color: "#c6d0f5"
        font {
            pixelSize: 12
            bold: true
            family: "JetBrainsMono Nerd Font"
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: net.showUpload = !net.showUpload
    }

    Process {
        id: netProc
        command: ["cat", "/proc/net/dev"]
        stdout: StdioCollector {
            onStreamFinished: {
                // skip loopback and virtual/tunnel interfaces so traffic isn't counted twice
                const skip = /^(lo|docker|veth|br-|virbr|tun|tap|wg|CloudflareWARP)/;
                const lines = text.trim().split("\n").slice(2);
                let rx = 0, tx = 0;

                for (const line of lines) {
                    const parts = line.split(":");
                    if (parts.length < 2)
                        continue;
                    const iface = parts[0].trim();
                    if (skip.test(iface))
                        continue;
                    const f = parts[1].trim().split(/\s+/);
                    rx += parseFloat(f[0]) || 0;
                    tx += parseFloat(f[8]) || 0;
                }

                const now = Date.now();
                if (net.lastRx >= 0 && now > net.lastTime) {
                    const dt = (now - net.lastTime) / 1000;
                    net.downSpeed = Math.max(0, (rx - net.lastRx) / dt);
                    net.upSpeed = Math.max(0, (tx - net.lastTx) / dt);
                }
                net.lastRx = rx;
                net.lastTx = tx;
                net.lastTime = now;
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: netProc.running = true
    }
}
