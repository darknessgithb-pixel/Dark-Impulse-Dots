// WorkspaceDots.qml — Puntos de workspace estilo dark-impulse
import Quickshell.Hyprland
import QtQuick
import "../common"

Row {
    spacing: 5
    anchors.verticalCenter: parent?.verticalCenter

    Repeater {
        model: 9
        delegate: Rectangle {
            required property int index
            property int wsId:      index + 1
            property bool isActive: Hyprland.focusedWorkspace?.id === wsId
            property bool hasWins:  {
                var ws = Hyprland.workspaces.values.find(w => w.id === wsId)
                return ws ? ws.windowCount > 0 : false
            }

            width:  isActive ? 18 : (hasWins ? 6 : 4)
            height: isActive ? 6  : (hasWins ? 6 : 4)
            radius: isActive ? 3  : (hasWins ? 3 : 2)

            color: isActive ? Theme.blue
                 : hasWins  ? Theme.subtext
                 :            Theme.surface1

            anchors.verticalCenter: parent.verticalCenter

            Behavior on width  { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
            Behavior on color  { ColorAnimation  { duration: Theme.animFast } }

            MouseArea {
                anchors.fill: parent
                cursorShape:  Qt.PointingHandCursor
                onClicked:    Hyprland.dispatch("workspace " + wsId)
            }
        }
    }
}
