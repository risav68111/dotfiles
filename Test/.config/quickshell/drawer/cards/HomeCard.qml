import Quickshell
import QtQuick
import QtQuick.Controls

// date time
// system detail etc
Item {
    Rectangle {
        id: home

        readonly property real offsetToBe: 80
        readonly property real vericleOffSet: 30
        readonly property real stokeWidth: 6

        readonly property string textColor: "#ffffff"
        property bool use12h: false
        readonly property date now: clock.date

        anchors.fill: parent
        radius: 30
        color: "#0B0E14"

        function inZone(offsetMinutes) {
            return new Date(now.getTime() + (offsetMinutes + now.getTimezoneOffset()) * 60000);
        }
        SystemClock {
            id: clock
            precision: SystemClock.Seconds
        }

        Column {
            anchors.fill: parent
            spacing: 0
            Rectangle {
                id: cloakArea
                height: parent.height * 0.75
                width: parent.width
                color: "transparent"
                topLeftRadius: home.topLeftRadius
                topRightRadius: home.topRightRadius
                Canvas {
                    id: secondsRing
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -home.vericleOffSet
                    height: Math.min(parent.height, parent.width) - home.offsetToBe
                    width: height
                    property real progress: Qt.formatDateTime(home.now, "ss") / 60
                    onProgressChanged: requestPaint()
                    onPaint: {
                        let ctx = getContext("2d");
                        ctx.reset();

                        ctx.beginPath();
                        ctx.arc(width / 2, height / 2, width / 2 - 6, 0, Math.PI * 2);
                        ctx.strokeStyle = "#1B2230";
                        ctx.globalAlpha = 0.5;
                        ctx.lineWidth = home.stokeWidth;
                        ctx.stroke();

                        ctx.beginPath();
                        ctx.strokeStyle = "#4C8DFF";
                        ctx.globalAlpha = 1;
                        ctx.arc(width / 2, height / 2, width / 2 - 6, -Math.PI / 2, -Math.PI / 2 + (Math.PI * 2 * progress));
                        ctx.lineCap = "butt";
                        ctx.stroke();
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -home.vericleOffSet
                    height: secondsRing.height - (3 * home.stokeWidth)
                    width: height
                    radius: width / 2
                    color: insideClockHover.hovered ? "#0B0E24" : home.color
                    HoverHandler {
                        id: insideClockHover
                    }
                    Behavior on color {
                        ColorAnimation {
                            duration: 300
                        }
                    }
                    Column {
                        width: parent.width
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: -30
                        spacing: -20
                        Text {
                            // Component.onCompleted: {
                            //     console.log( home.now.getTimezoneOffset());
                            //     // console.log(typeof home.now.getTime(), home.now.getTime());
                            // }
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: Qt.formatDateTime(home.inZone(330), home.use12h ? "hh:mm AP" : "HH:mm").split(" ")[0]
                            color: "#ffffff"
                            font.family: "0xProto Nerd Font Mono"
                            font.pixelSize: 100
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            color: "#4C8DFF"
                            text: Qt.formatDateTime(home.now, home.use12h ? "ss AP" : "ss")
                            font.family: "0xProto Nerd Font Mono"
                            font.pixelSize: 50
                            font.bold: false
                        }
                    }
                    Rectangle {
                        id: dateAndCalenderBtn
                        anchors.centerIn: parent
                        width: parent.width / Math.SQRT2
                        height: 40
                        radius: 20
                        anchors.verticalCenterOffset: (width - height) / 2
                        color: "#1B2230"
                        border.width: 1
                        border.color: "#1F2A3D"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: " " + Qt.formatDateTime(home.now, "dddd dd-MM-yyyy")
                            font.pixelSize: 16
                            color: "#ffffff"
                            font.family: "0xProto Nerd Font Mono"
                        }
                    }
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: ((cloakArea.height) - secondsRing.width) / 4
                    width: 180
                    height: home.vericleOffSet
                    color: toggle12h.hovered ? "#1C1E44" : "#161B24"
                    HoverHandler {
                        id: toggle12h
                    }
                    Behavior on color {
                        ColorAnimation {
                            duration: 300
                        }
                    }
                    radius: width * 0.50
                    MouseArea {
                        anchors.fill: parent
                        onClicked: home.use12h = !home.use12h
                    }
                    Rectangle {
                        radius: width * 0.30
                        anchors.verticalCenter: parent.verticalCenter
                        x: home.use12h ? 0 : width
                        height: parent.height * 0.9
                        width: parent.width * 0.5
                        HoverHandler {
                            id: pillHover
                        }
                        Behavior on color {
                            ColorAnimation {
                                duration: 300
                            }
                        }
                        color: pillHover.hovered ? "#1543EB" : "#2563EB"
                        Behavior on x {
                            NumberAnimation {
                                duration: 100
                            }
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 30
                        text: "12h"
                        color: home.textColor
                        font.pixelSize: 18
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 30
                        text: "24h"
                        color: home.textColor
                        font.pixelSize: 18
                    }
                }
            }
            Rectangle {
                id: mediaPlayShortcut
                height: parent.height * 0.12
                width: parent.width
                color: "green"
            }
            Rectangle {
                id: cardButton
                height: parent.height * 0.12
                width: parent.width
                color: "brown"
                bottomLeftRadius: home.bottomLeftRadius
                bottomRightRadius: home.bottomRightRadius
            }
        }
    }
}
