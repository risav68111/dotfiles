import QtQuick

//buttons for:  wifi, bluetooth, hotspot, hyprpicker, 
//screenshot, screnrecoder, hypr reload, powermenu
Item {
    Rectangle {
        anchors.fill: parent
        // anchors.margins: 5
        radius: 30
        color: "#3c3836"

        Text {
            anchors.centerIn: parent
            text: "Control Panel"
            font {
                pixelSize: 30
            }
            color: "#ebdbb2"
        }
    }
}
