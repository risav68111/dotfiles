import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property string label
    property real value: 0.5

    Layout.fillWidth: true
    spacing: 10

    Text {
        Layout.preferredWidth: 90
        text: root.label
        color: "#ffffff"
        font.pixelSize: 16
    }

    Rectangle {                   // track
        Layout.fillWidth: true
        Layout.preferredHeight: 30
        radius: 5
        color: "#2f334d"

        Rectangle {               // filled part
            width: parent.width * root.value
            height: parent.height
            radius: parent.radius
            color: "#4c8dff"
        }
    }
}
