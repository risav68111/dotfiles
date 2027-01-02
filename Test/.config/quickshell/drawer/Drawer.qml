import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Shapes
import QtQuick.Controls
import "cards"

PanelWindow {
    id: appDrawer
    property bool open: false
    // exclusionMode: ExclusionMode.Ignore

    anchors.bottom: true
    exclusiveZone: 4
    implicitWidth: 800
    implicitHeight: 680
    color: "transparent"
    mask: Region {
        item: panel
    }

    HyprlandFocusGrab {
        windows: [appDrawer]
        active: appDrawer.open
        onCleared: appDrawer.open = false
    }

    Rectangle {
        id: panel
        HoverHandler {
            id: hover
        }
        width: appDrawer.open ? parent.width - 30 * 1.5 : hover.hovered ? 320 : 280
        height: appDrawer.open ? parent.height : hover.hovered ? 10 : 4
        color: "yellow"
        topLeftRadius: 30
        topRightRadius: 30
        MouseArea {
            anchors.fill: parent
            onClicked: appDrawer.open = !appDrawer.open
        }
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter

        Behavior on height {
            NumberAnimation {
                duration: 350
                easing.type: Easing.OutCubic
            }
        }

        Behavior on width {
            NumberAnimation {
                duration: 350
                easing.type: Easing.OutCubic
            }
        }

        property real flare: appDrawer.open ? 30 : 0
        Behavior on flare {
            NumberAnimation {
                duration: 350
                easing.type: Easing.OutCubic
            }
        }

        //left curve
        Shape {
            anchors.right: parent.left
            anchors.bottom: parent.bottom
            width: panel.flare
            height: panel.flare
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: panel.color
                strokeWidth: -1
                startX: panel.flare
                startY: 0
                PathLine {
                    x: panel.flare
                    y: panel.flare
                }
                PathLine {
                    x: 0
                    y: panel.flare
                }
                PathArc {
                    x: panel.flare
                    y: 0
                    radiusX: panel.flare
                    radiusY: panel.flare
                    direction: PathArc.Counterclockwise
                }
            }
        }

        //right curve
        Shape {
            anchors.left: parent.right
            anchors.bottom: parent.bottom
            width: panel.flare
            height: panel.flare
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: panel.color
                strokeWidth: -1
                startX: 0
                startY: 0
                PathLine {
                    x: 0
                    y: panel.flare
                }
                PathLine {
                    x: panel.flare
                    y: panel.flare
                }
                PathArc {
                    x: 0
                    y: 0
                    radiusX: panel.flare
                    radiusY: panel.flare
                    direction: PathArc.Clockwise
                }
            }
        }

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.height - panel.flare
            opacity: appDrawer.open ? 1 : 0
            visible: opacity > 0
            topLeftRadius: parent.topLeftRadius
            topRightRadius: parent.topRightRadius
            color: "red"
            MouseArea {
                anchors.fill: parent
            }

            Behavior on opacity {
                id: fade
                SequentialAnimation {
                    PauseAnimation {
                        duration: fade.targetValue === 1 ? 100 : 0
                    }
                    NumberAnimation {
                        duration: 200
                    }
                }
            }

            SwipeView {
                id: cards
                anchors.fill: parent
                anchors.margins: 5
                clip: true
                ControlPanelCard {
                    onDrawerClose: appDrawer.open = false
                }
                HomeCard {}
                MediaCard {}
                SystemInfoCard {}
            }
            // Behavior on height {
            //     NumberAnimation {
            //         duration: 350
            //         easing.type: Easing.InCubic
            //     }
            // }
        }
    }
}
