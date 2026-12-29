import Quickshell.Hyprland
import QtQuick
import QtQuick.Shapes

// "Liquid chain": only workspaces with windows are drawn.
// Neighbouring numbers are joined, a skipped number breaks the chain.
Item {
    id: root

    // Sizes
    readonly property int dotSize: 28
    readonly property int activeWidth: 40
    readonly property int activeHeight: 32
    readonly property int joinGap: 4
    readonly property int breakGap: 6

    // Colors
    readonly property color dropColor: "#3b4261"
    readonly property color hoverColor: "#565f89"
    readonly property color activeColor: "#f7768e"
    readonly property color textColor: "#c6d0f5"
    readonly property color activeTextColor: "#11121a"

    readonly property int focusedId: Hyprland.focusedWorkspace?.id ?? -1

    readonly property var layoutData: {
        const slots = {};
        let x = 0;
        let previous = 0;
        for (let id = 1; id <= 10; id++) {
            const ws = Hyprland.workspaces.values.find(w => w.id === id);
            const occupied = ws ? ws.toplevels.values.length > 0 : false;
            if (!occupied && id !== focusedId)
                continue;

            if (previous > 0)
                x += id === previous + 1 ? joinGap : breakGap;

            const width = id === focusedId ? activeWidth : dotSize;
            slots[id] = {
                x: x,
                width: width
            };
            x += width;
            previous = id;
        }
        return {
            slots: slots,
            total: x
        };
    }

    // shell.qml reads this to size the slot
    readonly property real dynamicWidth: layoutData.total

    width: dynamicWidth
    height: 28
    anchors.verticalCenter: parent.verticalCenter

    Component.onCompleted: Hyprland.refreshToplevels()

    Repeater {
        model: 10

        Item {
            id: drop
            required property int index
            readonly property int wsId: index + 1
            readonly property var slot: root.layoutData.slots[wsId]
            readonly property bool shown: slot !== undefined
            readonly property bool focused: wsId === root.focusedId
            readonly property bool joined: shown && root.layoutData.slots[wsId + 1] !== undefined

            // Keeps the last position so a closing drop shrinks in place
            property real targetX: 0
            function updateX() {
                if (slot)
                    targetX = slot.x;
            }
            onSlotChanged: updateX()
            Component.onCompleted: updateX()

            x: targetX
            width: shown ? slot.width : root.dotSize
            height: root.height
            opacity: shown ? 1 : 0
            scale: shown ? 1 : 0.3
            visible: opacity > 0

            Behavior on x {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }
            Behavior on width {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
                NumberAnimation { duration: 160 }
            }
            Behavior on scale {
                NumberAnimation { duration: 220; easing.type: Easing.OutBack }
            }

            // The pinched bridge to the next number, drawn behind the drops
            Shape {
                id: neck
                preferredRendererType: Shape.CurveRenderer
                opacity: drop.joined ? 1 : 0
                visible: opacity > 0

                readonly property real cy: drop.height / 2
                readonly property real from: drop.width - root.dotSize / 2
                readonly property real to: drop.width + root.joinGap + root.dotSize / 2
                readonly property real mid: drop.width + root.joinGap / 2

                Behavior on opacity {
                    NumberAnimation { duration: 160 }
                }

                ShapePath {
                    fillColor: root.dropColor
                    strokeWidth: -1
                    startX: neck.from
                    startY: neck.cy - 9

                    PathQuad {
                        x: neck.to
                        y: neck.cy - 9
                        controlX: neck.mid
                        controlY: neck.cy - 5
                    }
                    PathLine {
                        x: neck.to
                        y: neck.cy + 9
                    }
                    PathQuad {
                        x: neck.from
                        y: neck.cy + 9
                        controlX: neck.mid
                        controlY: neck.cy + 5
                    }
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: drop.focused ? root.activeHeight : root.dotSize
                radius: height / 2
                color: drop.focused ? root.activeColor : mouse.containsMouse ? root.hoverColor : root.dropColor

                Behavior on height {
                    NumberAnimation { duration: 220; easing.type: Easing.OutBack }
                }
                Behavior on color {
                    ColorAnimation { duration: 160 }
                }

                Text {
                    anchors.centerIn: parent
                    text: drop.wsId
                    color: drop.focused ? root.activeTextColor : root.textColor
                    font.pixelSize: 12
                    font.bold: true
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                enabled: drop.shown
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("hl.dsp.focus({workspace = " + drop.wsId + "})")
            }
        }
    }
}
