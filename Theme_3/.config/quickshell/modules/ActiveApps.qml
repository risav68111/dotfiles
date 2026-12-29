import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Hyprland

Rectangle {
    id: shellAppList
    anchors.fill: parent
    implicitWidth: appsRow.contentWidth + 12
    implicitHeight: 28
    radius: 10
    color: "#b31a1b26"
    clip: true

    Item {
        id: appContainer
        anchors.fill: parent
        property var apps: []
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
                            appContainer.appsSig = sig;
                            appContainer.apps = list;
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

        // ListView instead of RowLayout: it is bounded by the pill's width, so extra
        // apps scroll (mouse wheel) instead of running underneath neighbouring widgets.
        ListView {
            id: appsRow
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            height: 22

            orientation: ListView.Horizontal
            spacing: 4
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: appContainer.apps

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

                width: 24
                height: 22
                radius: 7
                color: hovered ? "#2a2b3a" : "transparent"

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

                // fallback badge: first letter of the app name
                Rectangle {
                    anchors.centerIn: parent
                    width: 18
                    height: 18
                    radius: 9
                    color: "#3b3f5c"
                    visible: appIcon.status === Image.Null || appIcon.status === Image.Error

                    Text {
                        anchors.centerIn: parent
                        text: appContainer.displayName(chip.modelData).charAt(0).toUpperCase()
                        color: "#c6d0f5"
                        font.pixelSize: 11
                        font.bold: true
                    }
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
