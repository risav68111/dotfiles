// CpuMonitor.qml
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../service"
import QtQuick.Controls

// Rectangle {
//   height: 30
//   width: 30
// }
// anchors.verticalCenter: parent.verticalCenter
// height: parent.height
// width: parent.width
Rectangle {
    readonly property real contentWidth: Math.ceil((cpuLabel.implicitWidth + 24) / 8) * 8
    id: cpuMonitor
    anchors.centerIn: parent
    Layout.alignment: Qt.AlignVCenter
    height: parent.height - 4
    width: parent.width
    // radius: 5
    antialiasing: true
    color: "transparent"
    property bool isHovered: false

    Rectangle {
        id: grad1
        anchors.fill: parent
        // radius: parent.radius
        property int sideRadius: 6
        topLeftRadius: sideRadius
        bottomLeftRadius: sideRadius
        opacity: cpuMonitor.isHovered ? 0.9 : 0.7
        color: "#1a1b26"


        Behavior on opacity {
          NumberAnimation {
            duration: 300
            easing.type: Easing.InOutQuad
          }
        }
    }

    property var cpuUsage: ResourceUsage.cpuUsage ?? 0
    // property var topProcs: ResourceUsage.topProcesses

    property string cpuIcon: icons[Math.min(Math.floor(parseFloat(cpuUsage) / 12.5), 7)]
    property var icons: ["▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"]

    function barsForEachProcessor(procUsages, icons) {
        var bars = "";
        for (let i = 0; i < procUsages.length; i++) {
            bars += icons[Math.min(Math.floor(parseFloat(procUsages[i]) / 12.5), 7)];
        }
        return bars;
    }

    Text {
        id: cpuLabel
        anchors.centerIn: parent
        text: parent.barsForEachProcessor(ResourceUsage.coreUsages, parent.icons) + " " + cpuMonitor.cpuUsage + "%"

        color: "#c6d0f5"
        font.pixelSize: 13
        font.bold: true
    }

    PopupWindow {
        anchor.item: cpuMonitor
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        visible: cpuMonitor.isHovered
        implicitWidth: 140
        implicitHeight: Math.max(1, ResourceUsage.coreUsages.length) * 18 + 20
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 6
            radius: 8
            color: "#e61a1b26"
            border.width: 1
            border.color: "#33c6d0f5"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 0

                Repeater {
                    model: ResourceUsage.coreUsages.length

                    RowLayout {
                        id: row
                        required property int index
                        readonly property real usage: ResourceUsage.coreUsages[index] ?? 0
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 4

                        Text {
                            Layout.preferredWidth: 32
                            text: row.usage + "%"
                            color: "#c6d0f5"
                            font {
                                pixelSize: 11
                                bold: true
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 8
                            Layout.alignment: Qt.AlignVCenter
                            radius: 3
                            color: "#2a2b3a"
                            Rectangle {
                                width: parent.width * row.usage / 100
                                height: parent.height
                                radius: 3
                                color: row.usage >= 85 ? "#f7768e" : row.usage >= 60 ? "#e0af68" : "#7aa2f7"
                                Behavior on width {
                                    NumberAnimation {
                                        duration: 300
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
    }

    Process {
        id: openBtop
        command: ["kitty", "-e", "btop"]
    }

    MouseArea {
        anchors.fill: parent
        onClicked: openBtop.startDetached()
    }

    HoverHandler {
        onHoveredChanged: {
            cpuMonitor.isHovered = hovered
            root.popupOpen = hovered;
        }
    }

    // CPUHoverDetails {
    //     popupOpen: cpuMonitor.isHovered
    // }
}
