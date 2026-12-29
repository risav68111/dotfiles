import Quickshell
import Quickshell.Io
import QtQuick

// Runs a shell script on a timer and hands back its trimmed output.
Scope {
    id: poller

    property string script
    property int interval: 3000
    signal result(string output)

    Process {
        id: proc
        command: ["sh", "-c", poller.script]
        stdout: StdioCollector {
            onStreamFinished: poller.result(text.trim())
        }
    }

    Timer {
        interval: poller.interval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }
}
