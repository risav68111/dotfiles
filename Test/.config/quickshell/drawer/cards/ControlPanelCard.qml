import QtQuick
import QtQuick.Layouts
import "../component"

//buttons for:  wifi, bluetooth, hotspot, hyprpicker,
//screenshot, screnrecoder, hypr reload, powermenu
Item {
    component SqButton: Rectangle {
        Layout.margins: 3
        Layout.fillHeight: true
        Layout.fillWidth: true
        radius: cPCard.btnRadius
        color: cPCard.secColor
    }

    Rectangle {
        id: cPCard
        readonly property string secColor: "#161B24"
        anchors.fill: parent
        radius: 30
        color: "#0B0E14"
        readonly property int btnRadius: 10
        ColumnLayout {
            spacing: 10
            anchors.fill: parent
            anchors.leftMargin: cPCard.radius
            anchors.rightMargin: cPCard.radius
            Rectangle {
                Layout.fillWidth: true
                Layout.minimumHeight: 34
                border.width: 1
                border.color: "#ffffff"
                color: "transparent"
                Text {
                    // anchors.leftMargin: 18
                    // anchors.topMargin: 8
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Control Panel"
                    font {
                        pixelSize: 20
                    }
                    color: "#ffffff"
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.preferredHeight: 120
                spacing: 20
                Rectangle {
                    radius: cPCard.btnRadius
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    color: "#2563EB"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 30
                        text: "WIFI"
                        font.pixelSize: 30
                        color: "#ffffff"
                    }
                    Rectangle {
                        anchors.right: parent.right
                        topRightRadius: cPCard.btnRadius
                        bottomRightRadius: cPCard.btnRadius
                        height: parent.height
                        width: parent.width / 4
                        color: "#4C8DFF"
                    }
                }
                Rectangle {
                    radius: cPCard.btnRadius
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    color: "#2563EB"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 30
                        text: "BLUETOOTH"
                        font.pixelSize: 30
                        color: "#ffffff"
                    }
                    Rectangle {
                        color: "#4C8DFF"
                        anchors.right: parent.right
                        topRightRadius: cPCard.btnRadius
                        bottomRightRadius: cPCard.btnRadius
                        height: parent.height
                        width: parent.width / 4
                    }
                }
            }
            Item {
                Layout.fillHeight: false
                Layout.preferredHeight: 40
                Layout.fillWidth: true
                Rectangle {
                    radius: cPCard.btnRadius
                    // Layout.fillHeight: false
                    // Layout.preferredHeight: 30
                    // Layout.fillWidth: true
                    height: parent.height
                    width: parent.width
                    color: cPCard.secColor
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 30
                        text: "Display"
                        font.pixelSize: 14
                        color: "#ffffff"
                    }
                }
            }
            Rectangle {
                Layout.fillHeight: true
                Layout.fillWidth: true
                radius: cPCard.btnRadius
                // anchors.fill: parent
                color: "transparent"
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0
                    RowLayout {
                        spacing: 0
                        Layout.fillHeight: true
                        Layout.preferredHeight: 1
                        Layout.fillWidth: true
                        SqButton {}
                        SqButton {}
                        SqButton {}
                        SqButton {}
                    }
                    RowLayout {
                        spacing: 0
                        Layout.preferredHeight: 1
                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        SqButton {}
                        SqButton {}
                        SqButton {}
                    }
                }
            }
            Rectangle {
                Layout.fillHeight: false
                Layout.preferredHeight: 40
                Layout.fillWidth: true
                radius: cPCard.btnRadius
                // anchors.fill: parent
                color: cPCard.secColor
                RowLayout {
                    // Layout.fillHeight: false
                    // Layout.fillWidth: true
                    // Layout.preferredHeight: 30
                    anchors.leftMargin: 8
                    anchors.topMargin: 8
                    width: parent.width
                    anchors.centerIn: parent
                    spacing: 10
                    Rectangle {
                        // id: toggleBrightnessBar
                        Layout.preferredHeight: 30
                        Layout.preferredWidth: height
                        Layout.leftMargin: 8
                        radius: width / 2
                        // anchors.left: parent.left
                        // anchors.leftMargin: 6
                        color: "#2563EB"
                        Text {
                            anchors.centerIn: parent
                            text: "Vo"
                            font.pixelSize: 16
                            color: "#ffffff"
                        }
                    }
                    Rectangle {
                        // id: toggleBrightnessBar
                        Layout.preferredHeight: 30
                        Layout.preferredWidth: height
                        radius: width / 2
                        // anchors.left: parent.left
                        // anchors.leftMargin: 6
                        color: "#2563EB"
                        Text {
                            anchors.centerIn: parent
                            text: "Mu"
                            font.pixelSize: 16
                            color: "#ffffff"
                        }
                    }
                    Text {
                        color: "#ffffff"
                        font.pixelSize: 16
                        text: "volume"
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        // Layout.preferredHeight: 30
                        // width: parent.width
                        radius: width / 3
                        color: "#2563EB"
                    }
                    Rectangle {
                        // id: toggleBrightnessBar
                        Layout.preferredHeight: 30
                        Layout.preferredWidth: height
                        Layout.rightMargin: 8
                        radius: width / 2
                        // anchors.left: parent.left
                        // anchors.leftMargin: 6
                        color: "#2563EB"
                        Text {
                            anchors.centerIn: parent
                            text: "Se"
                            font.pixelSize: 16
                            color: "#ffffff"
                        }
                    }
                }
            }
            Rectangle {
                Layout.fillHeight: false
                Layout.preferredHeight: 160
                Layout.fillWidth: true
                radius: cPCard.btnRadius
                // anchors.fill: parent
                color: cPCard.secColor
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 6
                    anchors.margins: 8
                    Row {
                        Layout.fillHeight: false
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        spacing: 10
                        Layout.leftMargin: 8
                        Layout.topMargin: 8
                        Rectangle {
                            id: toggleBrightnessBar
                            height: parent.height
                            width: 60
                            radius: width / 3
                            color: "#2563EB"
                            Text {
                                anchors.centerIn: parent
                                text: "⇆"
                                font.pixelSize: 28
                                color: "#ffffff"
                            }
                        }
                        Text {
                            // anchors.verticalCenter: parent.verticalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 5
                            font.pixelSize: 18
                            color: "#ffffff"
                            text: "Brightness"
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        SliderRow {
                            label: "laptop"
                        }
                        SliderRow {
                            label: "external"
                        }
                    }
                }
            }
        }
    }
}
