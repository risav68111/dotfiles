import QtQuick
import QtQuick.Layouts

Rectangle {
    id: statusPill

    implicitWidth: row.implicitWidth + 12
    implicitHeight: 32
    radius: height / 2
    color: "#1a1b26"

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4

        // add new widgets here; they show left to right
        Brightness { Layout.alignment: Qt.AlignVCenter }
        Volume { Layout.alignment: Qt.AlignVCenter }
        BluetoothButton {}
        WarpButton {}
        Wifi {}
        Battery {}
    }
}
