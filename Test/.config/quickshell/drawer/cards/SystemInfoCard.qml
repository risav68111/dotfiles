import QtQuick

// CPU, GPU, RAM, etc
Item {
    Rectangle {
        anchors.fill: parent
        // anchors.margins: 5
        radius: 30
        color: "#3c3836"

        Text {
            anchors.centerIn: parent
            text: "System Info Card"
            font {
                pixelSize: 30
            }
            color: "#ebdbb2"
        }
    }
}
