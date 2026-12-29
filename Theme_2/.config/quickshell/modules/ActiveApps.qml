import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Hyprland

Rectangle {
    id: shellAppList

    readonly property int tile: 28
    readonly property int gap: 6
    readonly property int pad: 4
    property int maxWidth: 360 // lower this if the apps crowd other widgets

    property var apps: []
    readonly property int appCount: apps?.length ?? 0
    readonly property real contentW: Math.max(0, appCount * (tile + gap) - gap)
    readonly property bool overflowing: contentW > width - 2 * pad

    anchors.fill: parent
    implicitWidth: Math.min(maxWidth, contentW + 2 * pad)
    implicitHeight: 32
    radius: height / 2
    color: "#1a1b26"
    clip: true
    visible: appCount > 0

    component Arrow: Text {
        property bool canScroll: true
        signal clicked

        width: 14
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter
        color: "#c6d0f5"
        opacity: canScroll ? 1 : 0.3
        font { pixelSize: 20; bold: true }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    Item {
        id: appContainer
        anchors.fill: parent
        property string appsSig: ""
        property var hoveredChip: null   // chip currently under the mouse

        function displayName(c) {
            if (!c)
                return "";
            const entry = DesktopEntries.heuristicLookup(c.class) ?? DesktopEntries.heuristicLookup(c.class.toLowerCase());
            return entry?.name ?? c.class;
        }
        function resolveIcon(cls) {
            if (!cls)
                return "";
            const lower = cls.toLowerCase();
            const entry = DesktopEntries.heuristicLookup(cls) ?? DesktopEntries.heuristicLookup(lower);

            // try the .desktop icon first, then variations of the window class
            const candidates = [entry?.icon, cls, lower, lower.split(".").pop()];
            for (const name of candidates) {
                if (!name)
                    continue;
                if (name.startsWith("/"))
                    return "file://" + name;
                const p = Quickshell.iconPath(name, true);
                if (p)
                    return p;
            }
            return "";
        }

        function focusClient(addr) {
            const norm = a => String(a).replace(/^0x/, "").toLowerCase();
            const tl = Hyprland.toplevels.values.find(t => norm(t.address) === norm(addr));
            if (tl && tl.wayland)
                tl.wayland.activate();
        }

        function closeClient(addr) {
            const norm = a => String(a).replace(/^0x/, "").toLowerCase();
            const tl = Hyprland.toplevels.values.find(t => norm(t.address) === norm(addr));
            if (tl && tl.wayland)
                tl.wayland.close();
        }

        Process {
            id: clientsProc
            command: ["hyprctl", "clients", "-j"]
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        const list = JSON.parse(text).filter(c => c.mapped);
                        // Only swap the model when something actually changed. Replacing it
                        // on every Hyprland event would reset the scroll position and
                        // recreate the chips under the mouse (hover flicker).
                        const sig = list.map(c => c.address + "|" + c.class + "|" + c.title).join("\n");
                        if (sig !== appContainer.appsSig) {
                            const offset = appsRow.contentX - appsRow.originX;
                            appContainer.appsSig = sig;
                            shellAppList.apps = list;
                            appsRow.forceLayout();
                            const maxOffset = Math.max(0, shellAppList.contentW - appsRow.width);
                            appsRow.contentX = appsRow.originX + Math.max(0, Math.min(offset, maxOffset));
                        }
                    } catch (e) {
                        console.log("JSON error:", e);
                    }
                }
            }
        }

        Timer {
            id: refreshTimer
            interval: 80
            onTriggered: clientsProc.running = true
        }
        Connections {
            target: Hyprland
            function onRawEvent(event) {
                refreshTimer.restart();
            }
        }
        Component.onCompleted: clientsProc.running = true

        Arrow {
            anchors.left: parent.left
            anchors.leftMargin: 4
            visible: shellAppList.overflowing
            text: "‹"
            canScroll: !appsRow.atXBeginning
            onClicked: appsRow.scrollByTiles(-3)
        }

        Arrow {
            anchors.right: parent.right
            anchors.rightMargin: 4
            visible: shellAppList.overflowing
            text: "›"
            canScroll: !appsRow.atXEnd
            onClicked: appsRow.scrollByTiles(3)
        }

        // ListView instead of RowLayout: it is bounded by the pill's width, so extra
        // apps scroll (arrows or mouse wheel) instead of running underneath neighbouring widgets.
        ListView {
            id: appsRow
            anchors.left: parent.left
            anchors.right: parent.right
            // make room for the arrows only when they are shown
            anchors.leftMargin: shellAppList.overflowing ? 20 : shellAppList.pad
            anchors.rightMargin: shellAppList.overflowing ? 20 : shellAppList.pad
            anchors.verticalCenter: parent.verticalCenter
            height: shellAppList.tile

            orientation: ListView.Horizontal
            spacing: shellAppList.gap
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: shellAppList.apps
            onWidthChanged: returnToBounds()

            function scrollByTiles(n) {
                const maxX = originX + Math.max(0, shellAppList.contentW - width);
                scrollAnim.stop();
                scrollAnim.to = Math.max(originX, Math.min(maxX, contentX + n * (shellAppList.tile + shellAppList.gap)));
                scrollAnim.start();
            }

            NumberAnimation {
                id: scrollAnim
                target: appsRow
                property: "contentX"
                duration: 200
                easing.type: Easing.InOutQuad
            }

            WheelHandler {
                target: null
                acceptedDevices: PointerDevice.Mouse
                onWheel: event => {
                    const maxX = appsRow.originX + Math.max(0, appsRow.contentWidth - appsRow.width);
                    appsRow.contentX = Math.max(appsRow.originX, Math.min(maxX, appsRow.contentX - event.angleDelta.y));
                }
            }

            delegate: Rectangle {
                id: chip
                required property var modelData
                property bool hovered: false

                width: shellAppList.tile
                height: shellAppList.tile
                radius: height / 2
                color: hovered ? "#1a1b26" : "#2f334d"

                Image {
                    id: appIcon
                    anchors.centerIn: parent
                    width: 18
                    height: 18
                    sourceSize: Qt.size(32, 32)
                    fillMode: Image.PreserveAspectFit
                    source: appContainer.resolveIcon(chip.modelData.class)
                    visible: status === Image.Ready
                }

                // no icon found: show the first letter of the app name
                Text {
                    anchors.centerIn: parent
                    visible: appIcon.status === Image.Null || appIcon.status === Image.Error
                    text: appContainer.displayName(chip.modelData).charAt(0).toUpperCase()
                    color: "#c6d0f5"
                    font.pixelSize: 14
                    font.bold: true
                }
                HoverHandler {
                    onHoveredChanged: {
                        chip.hovered = hovered;
                        if (hovered)
                            appContainer.hoveredChip = chip;
                        else if (appContainer.hoveredChip === chip)
                            appContainer.hoveredChip = null;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton)
                            appContainer.closeClient(chip.modelData.address);
                        else
                            appContainer.focusClient(chip.modelData.address);
                    }
                }
            }
        }

        PopupWindow {
            id: tip
            visible: appContainer.hoveredChip !== null
            anchor.item: appContainer.hoveredChip
            anchor.edges: Edges.Bottom
            anchor.gravity: Edges.Bottom
            anchor.margins.top: 6

            implicitWidth: tipCol.implicitWidth + 20
            implicitHeight: tipCol.implicitHeight + 12
            color: "transparent"
            mask: Region {}   // don't steal mouse events (prevents flicker)

            Rectangle {
                anchors.fill: parent
                radius: 8
                color: "#ee1a1b26"
                border.color: "#3b3f5c"
                border.width: 1

                Column {
                    id: tipCol
                    anchors.centerIn: parent
                    spacing: 1

                    Text {
                        text: appContainer.displayName(appContainer.hoveredChip?.modelData)
                        color: "#c6d0f5"
                        font.pixelSize: 12
                        font.bold: true
                    }
                    Text {
                        text: appContainer.hoveredChip?.modelData?.title ?? ""
                        visible: text !== ""
                        color: "#7f849c"
                        font.pixelSize: 10
                        elide: Text.ElideRight
                        width: Math.min(implicitWidth, 260)
                    }
                }
            }
        }
    }
}
