import QtQuick
import Quickshell
import QtQuick.Layouts
import "../component"

//buttons for:  wifi, bluetooth, hotspot, hyprpicker,
//screenshot, screnrecoder, hypr reload, powermenu
Item {
    id: controlPanelRoot
    signal drawerClose
    component LargeXRectangle: Rectangle {
        id: mainParent
        property string label: "LABEL_HERE"
        property int outerRadius
        signal arrowClicked
        radius: outerRadius
        Layout.fillHeight: true
        Layout.fillWidth: true
        color: "#2563EB"
        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 30
            text: parent.label
            font.pixelSize: 30
            color: "#ffffff"
        }
        Rectangle {
            HoverHandler {
                id: lightComp
            }
            MouseArea {
                anchors.fill: parent
                onClicked: mainParent.arrowClicked()
            }
            anchors.right: parent.right
            topRightRadius: parent.outerRadius
            bottomRightRadius: parent.outerRadius
            height: parent.height
            width: parent.width / 4
            color: "#4C8DFF"
            opacity: lightComp.hovered ? 0.6 : 1
            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }
        }
    }
    component SqButton: Rectangle {
        id: sqArea
        property string icon
        property string label
        Layout.margins: 3
        signal clicked
        Layout.fillHeight: true
        Layout.fillWidth: true
        radius: 10
        color: "#161B24"
        Text {
            anchors.centerIn: parent
            text: sqArea.label
            color: "#ffffff"
        }

        opacity: mouseArea.containsMouse ? 0.7 : 1
        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: sqArea.clicked()
        }
    }

    Rectangle {
        id: cPCard
        readonly property int btnRadius: 10
        readonly property string secColor: "#161B24"
        property bool wifiBluetoohCompomentHidden: true
        anchors.fill: parent
        radius: 30
        color: "#0B0E14"
        ColumnLayout {
            spacing: 10
            anchors.fill: parent
            anchors.leftMargin: cPCard.radius
            anchors.rightMargin: cPCard.radius
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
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
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                ColumnLayout {
                    id: defaultComponent
                    anchors.fill: parent
                    opacity: cPCard.wifiBluetoohCompomentHidden ? 1 : 0
                    visible: opacity > 0
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: false
                        Layout.preferredHeight: 120
                        spacing: 20
                        LargeXRectangle {
                            label: "WIFI"
                            outerRadius: cPCard.btnRadius
                            onArrowClicked: cPCard.wifiBluetoohCompomentHidden = !cPCard.wifiBluetoohCompomentHidden
                        }
                        LargeXRectangle {
                            label: "bluetooth"
                            outerRadius: cPCard.btnRadius
                            onArrowClicked: cPCard.wifiBluetoohCompomentHidden = !cPCard.wifiBluetoohCompomentHidden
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
                                SqButton {

                                    icon: "H"
                                    label: "Hypr Picker"
                                    onClicked: {
                                        controlPanelRoot.drawerClose();
                                        Quickshell.execDetached(["sh", "-c", "sleep 0.4; hyprpicker", "-a"]);
                                    }
                                }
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
                            SliderRow {
                                label: "Volume"
                                value: .3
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
                                    value: 0.7
                                }
                                SliderRow {
                                    label: "external"
                                    value: 0.4
                                }
                            }
                        }
                    }
                    Behavior on opacity {
                        id: mainFade
                        SequentialAnimation {
                            PauseAnimation {
                                duration: mainFade.targetValue === 1 ? 200 : 0
                            }
                            NumberAnimation {
                                duration: 200
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }
                }
                ColumnLayout {
                    anchors.fill: parent
                    opacity: cPCard.wifiBluetoohCompomentHidden ? 0 : 1
                    visible: opacity > 0
                    Behavior on opacity {
                        id: otherFade
                        SequentialAnimation {
                            PauseAnimation {
                                duration: otherFade.targetValue === 1 ? 200 : 0
                            }
                            NumberAnimation {
                                duration: 200
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: "#161B24"

                        MouseArea {
                            anchors.fill: parent
                            onClicked: cPCard.wifiBluetoohCompomentHidden = !cPCard.wifiBluetoohCompomentHidden
                        }
                    }
                }
            }
        }
    }
}
