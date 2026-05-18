// SystemTrayWidget.qml — Bandeja del sistema
import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import "../common"

Row {
    spacing: 6
    anchors.verticalCenter: parent?.verticalCenter

    Repeater {
        model: SystemTray.items
        delegate: Item {
            required property SystemTrayItem modelData
            width: 20; height: 20
            anchors.verticalCenter: parent?.verticalCenter

            Image {
                anchors.fill: parent
                source:       modelData.icon
                smooth:       true
                mipmap:       true
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (e) => e.button === Qt.LeftButton
                           ? modelData.activate()
                           : modelData.secondaryActivate()
                cursorShape: Qt.PointingHandCursor
            }
        }
    }
}
