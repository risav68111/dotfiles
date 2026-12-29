import Quickshell
import QtQuick
import QtQuick.Controls

Rectangle {
    id: dateTime

    property bool use12h: false // click the clock to switch
    readonly property string shortFormat: use12h ? "hh:mm AP" : "HH:mm"
    readonly property string longFormat: use12h ? "hh:mm:ss AP" : "HH:mm:ss"

    readonly property date now: clock.date
    readonly property int dayOfYear: (Date.UTC(now.getFullYear(), now.getMonth(), now.getDate()) - Date.UTC(now.getFullYear(), 0, 0)) / 86400000
    readonly property int daysInYear: (Date.UTC(now.getFullYear() + 1, 0, 1) - Date.UTC(now.getFullYear(), 0, 1)) / 86400000
    readonly property int daysLeft: daysInYear - dayOfYear

    // the current wall-clock time at a UTC offset, whatever the system time zone is
    function inZone(offsetMinutes) {
        return new Date(now.getTime() + (offsetMinutes + now.getTimezoneOffset()) * 60000);
    }

    // ISO 8601 week number (weeks start on Monday)
    function isoWeek(d) {
        const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        t.setUTCDate(t.getUTCDate() + 4 - (t.getUTCDay() || 7));
        return Math.ceil(((t.getTime() - Date.UTC(t.getUTCFullYear(), 0, 1)) / 86400000 + 1) / 7);
    }

    implicitWidth: content.implicitWidth + 8
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    radius: height / 2 
    color: "#1a1b26"

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    HoverHandler {
        id: hover
    }

    // same square-cornered tile as the active apps
    component Tile: Rectangle {
        property alias text: label.text
        property alias textColor: label.color

        width: label.implicitWidth + 10
        height: 28
        radius: height / 2
        color: hover.hovered ? "#2f334d" : "#1a1b26"

        Text {
            id: label
            anchors.centerIn: parent
            font {
                pixelSize: 12
                bold: true
            }
        }
    }

    component ZoneRow: Row {
        id: zoneRow
        property string zone
        property int offsetMinutes
        readonly property date time: dateTime.inZone(offsetMinutes)
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 28
            text: zoneRow.zone
            color: "#a6adc8"
            font {
                pixelSize: 12
                bold: true
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 112
            text: Qt.formatDateTime(zoneRow.time, dateTime.longFormat)
            color: "#0db947"
            font {
                pixelSize: 16
                bold: true
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(zoneRow.time, "ddd d MMM")
            color: "#c6d0f5"
            font.pixelSize: 11
        }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Tile {
            text: Qt.formatDateTime(dateTime.now, dateTime.shortFormat)
            textColor: "#0db947"
        }

        Tile {
            text: Qt.formatDateTime(dateTime.now, "ddd dd-MM")
            textColor: "#7aa2f7"
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: dateTime.use12h = !dateTime.use12h
    }

    PopupWindow {
        visible: hover.hovered
        anchor.item: dateTime
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.margins.top: 6

        implicitWidth: card.implicitWidth + 32
        implicitHeight: card.implicitHeight + 24
        color: "transparent"
        mask: Region {}   // don't steal mouse events (prevents flicker)

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: "#ee1a1b26"
            border.color: "#3b4261"
            border.width: 1

            Column {
                id: card
                anchors.centerIn: parent
                spacing: 4

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDateTime(dateTime.now, "dddd")
                    color: "#7aa2f7"
                    font {
                        pixelSize: 16
                        bold: true
                    }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDateTime(dateTime.now, "d MMMM yyyy")
                    color: "#c6d0f5"
                    font.pixelSize: 13
                }
                ZoneRow {
                    anchors.horizontalCenter: parent.horizontalCenter
                    zone: "IST"
                    offsetMinutes: 330
                }
                ZoneRow {
                    anchors.horizontalCenter: parent.horizontalCenter
                    zone: "UTC"
                    offsetMinutes: 0
                }
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 4

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(dateTime.now, "MMMM yyyy")
                        color: "#7aa2f7"
                        font {
                            pixelSize: 13
                            bold: true
                        }
                    }

                    DayOfWeekRow {
                        width: monthGrid.width
                        locale: monthGrid.locale
                        spacing: monthGrid.spacing
                        padding: 0

                        delegate: Text {
                            required property string shortName
                            text: shortName
                            horizontalAlignment: Text.AlignHCenter
                            color: "#a6adc8"
                            font {
                                pixelSize: 11
                                bold: true
                            }
                        }
                    }

                    MonthGrid {
                        id: monthGrid
                        width: 220
                        height: 150
                        padding: 0
                        spacing: 2
                        locale: Qt.locale("en_GB") // weeks start on Monday
                        month: dateTime.now.getMonth()
                        year: dateTime.now.getFullYear()

                        delegate: Rectangle {
                            required property var model
                            radius: 6
                            color: model.today ? "#3b4261" : "transparent"
                            opacity: model.month === monthGrid.month ? 1 : 0.3

                            Text {
                                anchors.centerIn: parent
                                text: model.day
                                color: model.today ? "#0db947" : "#c6d0f5"
                                font {
                                    pixelSize: 11
                                    bold: model.today
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
