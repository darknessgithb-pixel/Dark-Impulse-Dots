// SystemTray.qml — Bandeja del sistema
// Quickshell gestiona el tray via StatusNotifier automáticamente
import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import "../common"

RowLayout {
    spacing: 6

    Repeater {
        model: SystemTray.items

        delegate: Item {
            required property SystemTrayItem modelData
            implicitWidth:  20
            implicitHeight: 20

            Image {
                anchors.fill: parent
                source:       modelData.icon
                smooth:       true
                mipmap:       true
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (event) => {
                    if (event.button === Qt.LeftButton)
                        modelData.activate()
                    else
                        modelData.secondaryActivate()
                }
                cursorShape: Qt.PointingHandCursor
            }
        }
    }
}
