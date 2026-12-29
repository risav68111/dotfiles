import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Rectangle {
    id: appsButton
    anchors.centerIn: parent
    Layout.alignment: Qt.AlignVCenter
    height: parent.height - 4
    width: parent.width
    radius: 6
    color: "#1a1b26"
    opacity: anyHover ? 0.9 : 0.7

    Behavior on opacity {
        NumberAnimation {
            duration: 300
            easing.type: Easing.InOutQuad
        }
    }

    property var apps: DesktopEntries.applications.values
        .filter(a => !a.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name))

    property bool open: false
    readonly property bool anyHover: buttonHover.hovered || popupHover.hovered

    onAnyHoverChanged: {
        if (anyHover) {
            closeTimer.stop();
            open = true;
        } else {
            closeTimer.restart();
        }
    }

    Timer {
        id: closeTimer
        interval: 200
        onTriggered: appsButton.open = false
    }

    HoverHandler {
        id: buttonHover
    }

    Text {
        anchors.centerIn: parent
        text: "⊞ Apps"
        color: "#c6d0f5"
        font {
            pixelSize: 12
            bold: true
        }
    }

    PopupWindow {
        id: popup
        visible: appsButton.open
        anchor.item: appsButton
        anchor.rect.y: appsButton.height + 8
        implicitWidth: 300
        implicitHeight: 420
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: "#1a1b26"
            border.width: 1
            border.color: "#333344"

            HoverHandler {
                id: popupHover
            }

            ListView {
                id: list
                anchors.fill: parent
                anchors.margins: 8
                clip: true
                spacing: 2
                model: appsButton.apps
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: ScrollBar {}

                delegate: Rectangle {
                    id: row
                    required property var modelData

                    width: ListView.view.width
                    height: 38
                    radius: 8
                    color: rowHover.hovered ? "#33467c" : "transparent"

                    HoverHandler {
                        id: rowHover
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        spacing: 10

                        IconImage {
                            implicitSize: 24
                            source: {
                                const icon = row.modelData.icon ?? "";
                                if (icon.startsWith("/"))
                                    return "file://" + icon;
                                return Quickshell.iconPath(icon, "application-x-executable");
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            color: "#c6d0f5"
                            font.pixelSize: 14
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            row.modelData.execute();
                            appsButton.open = false;
                        }
                    }
                }
            }
        }
    }
}
