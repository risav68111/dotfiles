import Quickshell.Io
import Quickshell   // for Quickshell.env
import QtQuick

HoverSliderChip {
    id: br

    property bool present: false
    visible: present

    value: 0
    accent: "#f7c948"
    icon: value < 0.25 ? "󰃞" : value < 0.5 ? "󰃟" : "󰃠"

    onValueRequested: v => {
        value = v;                          // optimistic update so dragging feels instant
        setTimer.restart();
    }

    // debounce so dragging doesn't spawn a process per pixel
    Timer {
        id: setTimer
        interval: 60
        onTriggered: {
            if (setProc.running) {
                setTimer.restart();
                return;
            }
            // setProc.command = ["bash ~/.config/scripts/brightness_v1.sh -c ", Math.max(1, Math.round(br.value * 100))];

            setProc.command = ["bash", Quickshell.env("HOME") + "/.config/scripts/brightness_v1.sh", "-c", Math.max(1, Math.round(br.value * 100)) + ""];
            setProc.running = true;
        }
    }
    Process {
        id: setProc
    }

    Poller {
        interval: 1500
        script: "b=$(ls -d /sys/class/backlight/* 2>/dev/null | head -n1); " + "[ -n \"$b\" ] && echo \"$(cat $b/brightness) $(cat $b/max_brightness)\""
        onResult: out => {
            const p = out.split(" ");
            br.present = p.length >= 2;
            if (br.present && !setTimer.running)      // don't fight the slider while dragging
                br.value = parseFloat(p[0]) / parseFloat(p[1]);
        }
    }
}
