// WorkspacePills.qml — Workspaces en la barra
// Normal: iconos/dots · Super mantenido: números
import Quickshell.Hyprland
import QtQuick
import "../common"
import "../services"

Row {
    spacing: 3
    anchors.verticalCenter: parent?.verticalCenter

    Repeater {
        model: 9
        delegate: Item {
            required property int index
            property int  wsId:     index + 1
            property bool isActive: Hyprland.focusedWorkspace?.id === wsId
            property bool hasWins:  {
                var ws = Hyprland.workspaces.values.find(w => w.id === wsId)
                return ws ? ws.windowCount > 0 : false
            }
            // Mostrar número si Super está pulsado, si no dot/icon
            property bool showNum: GlobalStates.superHeld

            width:  isActive ? (showNum ? 28 : 24) : (hasWins ? 18 : 12)
            height: 28
            anchors.verticalCenter: parent.verticalCenter

            Behavior on width { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }

            Rectangle {
                anchors.centerIn: parent
                width:  parent.width
                height: isActive ? 26 : (hasWins ? 16 : 8)
                radius: isActive ? 8 : (hasWins ? 8 : 4)
                color:  isActive
                        ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.22)
                        : hasWins
                          ? Qt.rgba(Theme.subtext.r, Theme.subtext.g, Theme.subtext.b, 0.15)
                          : Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.4)

                Behavior on height { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
                Behavior on radius { NumberAnimation { duration: Theme.animNormal } }
                Behavior on color  { ColorAnimation  { duration: Theme.animFast  } }

                // Contenido: número o dot
                Text {
                    anchors.centerIn: parent
                    visible: showNum || isActive || hasWins
                    text: {
                        if (showNum) return String(wsId)
                        var icons = ["󰲡","󰲣","󰲥","󰲧","󰲩","󰲫","󰲭","󰲯","󰲱"]
                        return isActive ? icons[index] : (hasWins ? "•" : "")
                    }
                    color:          isActive ? Theme.blue : Theme.subtext
                    font.pixelSize: showNum ? 12 : (isActive ? 15 : 9)
                    font.family:    Theme.fontMono
                    font.weight:    showNum && isActive ? Font.Bold : Font.Normal

                    Behavior on font.pixelSize { NumberAnimation { duration: Theme.animFast } }
                    Behavior on color          { ColorAnimation  { duration: Theme.animFast } }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape:  Qt.PointingHandCursor
                onClicked: {
                    Hyprland.dispatch("workspace " + wsId)
                    if (GlobalStates.overviewOpen) GlobalStates.closeOverview()
                }
                onWheel: (e) => {
                    if (e.angleDelta.y > 0) Hyprland.dispatch("workspace e+1")
                    else                    Hyprland.dispatch("workspace e-1")
                }
            }
        }
    }
}
