import QtQuick

// media control which is running
Item {
    Rectangle {
        anchors.fill: parent
        // anchors.margins: 5
        radius: 30
        color: "#3c3836"

        Text {
            anchors.centerIn: parent
            text: "Media Card"
            font {
                pixelSize: 30
            }
            color: "#ebdbb2"
        }
    }
}
