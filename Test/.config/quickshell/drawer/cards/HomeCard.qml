import QtQuick

// date time
// system detail etc
Item {
    Rectangle {
        id: home
        readonly property real offsetToBe: 80
        readonly property real stokeWidth: 14

        anchors.fill: parent
        radius: 30
        color: "#0B0E14"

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
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -30
                    height: Math.min(parent.height, parent.width) - home.offsetToBe
                    width: height
                    property real progress: 0.45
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
                    anchors.verticalCenterOffset: -30
                    height: Math.min(parent.height, parent.width) - (home.offsetToBe + home.stokeWidth)
                    width: height
                    color: home.color
                    radius: width / 2
                    Column {
                        width: parent.width
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: -30
                        // anchors.topMargin: 40
                        spacing: -25
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            // anchors.centerIn: parent
                            text: "13:18"
                            color: "#ffffff"
                            font.family: "0xProto Nerd Font Mono"
                            font.pixelSize: 100
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            // anchors.centerIn: parent
                            // anchors.verticalCenterOffset: -40
                            color: "#4C8DFF"
                            text: "10"
                            font.family: "0xProto Nerd Font Mono"
                            font.pixelSize: 30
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
                            text: " Tuesday 29 December"
                            font.pixelSize: 16
                            color: "#ffffff"
                            font.family: "0xProto Nerd Font Mono"
                        }
                    }
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: home.offsetToBe / 4
                    width: 180
                    height: home.offsetToBe / 2
                    color: "#161B24"
                    radius: width * 0.50
                    Row {
                        anchors.fill: parent
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.margins: height * 0.1
                            height: parent.height * 0.9
                            width: parent.width / 2
                            radius: width * 0.30
                            color: "#2563EB"
                            Text {
                                anchors.centerIn: parent
                                text: "12h"
                                color: "#ffffff"
                                font.pixelSize: 18
                            }
                        }
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.right: parent.right
                            anchors.margins: height * 0.1
                            height: parent.height * 0.9
                            width: parent.width / 2
                            radius: width * 0.30
                            color: "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "24h"
                                color: "#ffffff"
                                font.pixelSize: 18
                            }
                        }
                    }
                }
            }
            Rectangle {
                id: mediaPlayShortcut
                height: parent.height * 0.12
                width: parent.width
                color: "green"
                // radius: parent.radius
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
