import Quickshell
import QtQuick
import QtQuick.Layouts

// The one place that defines how a bar button looks and behaves.
Rectangle {
    id: btn

    property string label: ""
    property string tooltip: ""          // shows a hover card when set
    property var command: []             // left click
    property var rightCommand: []        // right click
    property color textColor: "#c6d0f5"
    property color baseColor: "#1a1b26"
    property color hoverColor: "#2f334d"
    property int fontSize: 14

    signal clicked
    signal rightClicked

    Layout.alignment: Qt.AlignVCenter
    implicitWidth: Math.max(28, labelText.implicitWidth + 16)
    implicitHeight: 28
    radius: height / 2
    color: area.containsMouse ? hoverColor : baseColor
    scale: area.pressed ? 0.94 : 1.0

    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on scale { NumberAnimation { duration: 80 } }
    Behavior on implicitWidth { NumberAnimation { duration: 150 } }

    Text {
        id: labelText
        anchors.centerIn: parent
        text: btn.label
        color: btn.textColor
        font { pixelSize: btn.fontSize; family: "JetBrainsMono Nerd Font"; bold: true }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            const right = mouse.button === Qt.RightButton;
            const cmd = right ? btn.rightCommand : btn.command;
            if (right)
                btn.rightClicked();
            else
                btn.clicked();
            if (cmd.length > 0)
                Quickshell.execDetached(cmd);
        }
    }

    PopupWindow {
        visible: btn.tooltip !== "" && area.containsMouse
        anchor.item: btn
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.margins.top: 6
        implicitWidth: tip.implicitWidth + 28
        implicitHeight: tip.implicitHeight + 16
        color: "transparent"
        mask: Region {}

        Rectangle {
            anchors.fill: parent
            radius: height / 2 
            color: "#ee1a1b26"
            border { width: 1; color: "#3b4261" }

            Text {
                id: tip
                anchors.centerIn: parent
                text: btn.tooltip
                color: "#c6d0f5"
                font { pixelSize: 12; family: "JetBrainsMono Nerd Font"; bold: true }
            }
        }
    }
}
