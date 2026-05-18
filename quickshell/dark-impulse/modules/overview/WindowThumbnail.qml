// WindowThumbnail.qml — Miniatura de ventana draggable
import QtQuick
import "../../common"

Item {
    property var    client:    null
    property real   maxWidth:  100
    property real   maxHeight: 60
    signal startDrag(string addr)

    width:  maxWidth
    height: maxHeight

    Rectangle {
        anchors.fill: parent
        radius: 6
        color:  thumbMa.containsMouse
                ? Qt.rgba(Theme.surface2.r, Theme.surface2.g, Theme.surface2.b, 0.8)
                : Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.6)
        border.color: thumbMa.containsMouse
                      ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.5)
                      : Qt.rgba(1,1,1,0.06)
        border.width: 1
        clip: true
        Behavior on color { ColorAnimation { duration: Theme.animFast } }

        // Nombre de la app
        Column {
            anchors.centerIn: parent
            spacing: 2

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: {
                    if (!client) return ""
                    var cls = client.class || ""
                    if (cls.includes("firefox"))  return "󰈹"
                    if (cls.includes("kitty"))    return "󰄛"
                    if (cls.includes("code"))     return "󰨞"
                    if (cls.includes("steam"))    return "󰓓"
                    if (cls.includes("discord"))  return "󰙯"
                    if (cls.includes("spotify"))  return "󰓇"
                    if (cls.includes("nautilus")) return "󰉋"
                    return "󰖲"
                }
                color:          Theme.subtext
                font.pixelSize: 18
                font.family:    Theme.fontMono
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: {
                    if (!client) return ""
                    var t = client.title || client.class || ""
                    return t.length > 12 ? t.substring(0, 11) + "…" : t
                }
                color:          Theme.overlay0
                font.pixelSize: 8
                font.family:    Theme.fontUi
                elide:          Text.ElideRight
            }
        }

        // Cursor mover al hover
        Text {
            anchors.top:   parent.top
            anchors.right: parent.right
            anchors.margins: 3
            visible: thumbMa.containsMouse
            text:    "󰆾"
            color:   Theme.overlay0
            font.pixelSize: 10
            font.family:    Theme.fontMono
        }
    }

    // Drag
    Drag.active:     thumbMa.drag.active
    Drag.hotSpot.x:  width / 2
    Drag.hotSpot.y:  height / 2
    Drag.mimeData:   ({ "text/plain": client ? client.address : "" })

    MouseArea {
        id: thumbMa
        anchors.fill: parent
        hoverEnabled: true
        drag.target:  parent
        cursorShape:  drag.active ? Qt.DragMoveCursor : Qt.PointingHandCursor

        onDoubleClicked: {
            if (client) {
                Quickshell.exec("hyprctl dispatch focuswindow address:" + client.address)
                GlobalStates.closeOverview()
            }
        }

        onReleased: {
            if (drag.active) parent.Drag.drop()
            parent.x = 0; parent.y = 0
        }
    }
}
