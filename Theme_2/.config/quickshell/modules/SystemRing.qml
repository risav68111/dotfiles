import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import "../service"

Rectangle {
    id: ring

    property bool expanded: false
    readonly property int size: 28
    readonly property color cpuColor: band(ResourceUsage.cpuTemp, 40, 60, 85)

    function band(v, a, b, c) {
        return v <= a ? "#7aa2f7" : v <= b ? "#9ece6a" : v <= c ? "#ff9e64" : "#f7768e";
    }

    implicitWidth: expanded ? size + details.implicitWidth + 16 : size
    implicitHeight: size
    radius: size / 2
    color: "#1a1b26"
    clip: true

    Behavior on implicitWidth {
        NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
    }

    component Stat: Row {
        property string icon
        property string value
        property color tint
        property color valueColor: tint
        spacing: 4

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: parent.icon
            color: parent.tint
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 15 }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: parent.value
            color: parent.valueColor
            font { pixelSize: 12; bold: true }
        }
    }

    // Slides out from behind the circle
    Row {
        id: details
        anchors.verticalCenter: parent.verticalCenter
        x: ring.expanded ? ring.size + 6 : 0
        opacity: ring.expanded ? 1 : 0
        spacing: 10

        Behavior on x { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 250 } }

        Stat {
            icon: String.fromCodePoint(0xF061A)
            value: ResourceUsage.cpuUsage + "%"
            tint: ring.cpuColor
            valueColor: "#c6d0f5"
        }
        Stat {
            icon: String.fromCodePoint(0xF035B)
            value: ResourceUsage.memoryUsage.toFixed(1) + "G"
            tint: ring.band(ResourceUsage.memoryUsage, 3, 10, 13)
        }
        Stat {
            icon: String.fromCodePoint(0xF08AE)
            value: Math.round(ResourceUsage.gpuTemp) + "°"
            tint: ring.band(ResourceUsage.gpuTemp, 40, 60, 85)
        }
    }

    // The circle stays on top of the details
    Rectangle {
        width: ring.size
        height: ring.size
        radius: width / 2
        color: ring.color

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: "#2f334d"
                strokeWidth: 3
                fillColor: "transparent"
                PathAngleArc {
                    centerX: 14; centerY: 14
                    radiusX: 12.5; radiusY: 12.5
                    startAngle: 0; sweepAngle: 360
                }
            }
            ShapePath {
                strokeColor: ring.cpuColor
                strokeWidth: 3
                fillColor: "transparent"
                PathAngleArc {
                    centerX: 14; centerY: 14
                    radiusX: 12.5; radiusY: 12.5
                    startAngle: -90
                    sweepAngle: 3.6 * ResourceUsage.cpuUsage
                    Behavior on sweepAngle { NumberAnimation { duration: 400 } }
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: Math.round(ResourceUsage.cpuTemp)
            color: "#c6d0f5"
            font { pixelSize: 11; bold: true }
        }
    }

    Process {
        id: openBtop
        command: ["kitty", "-e", "btop"]
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                openBtop.startDetached();
            else
                ring.expanded = !ring.expanded;
        }
    }
}

