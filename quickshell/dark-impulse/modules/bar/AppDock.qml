// AppDock.qml — Dock de aplicaciones centrado (estilo dark-impulse)
// Edita la lista de apps en ~/.config/dark-impulse/dock.json
// o directamente aquí en la propiedad apps
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../common"

Row {
    spacing: 4

    // Apps del dock — edita esta lista o usa dock.json
    property var apps: [
        { icon: "󰍜", name: "Files",     cmd: "nautilus"                  },
        { icon: "󰆍", name: "Terminal",  cmd: "kitty"                     },
        { icon: "󰈹", name: "Firefox",   cmd: "firefox"                   },
        { icon: "󰨞", name: "VSCode",    cmd: "code"                      },
        { icon: "󰓓", name: "Steam",     cmd: "steam"                     },
        { icon: "󰙯", name: "Discord",   cmd: "discord"                   },
        { icon: "󰎆", name: "Spotify",   cmd: "spotify"                   },
        { icon: "󰕾", name: "Pavucontrol",cmd:"pavucontrol"               },
    ]

    // Cargar apps desde archivo de configuración
    FileView {
        id: dockConfig
        path: Qt.resolvedUrl("~/.config/dark-impulse/dock.json")
        onTextChanged: {
            try {
                var parsed = JSON.parse(text)
                if (parsed.apps) parent.apps = parsed.apps
            } catch(e) {}
        }
    }

    Repeater {
        model: parent.apps

        delegate: Item {
            required property var modelData
            property bool hovered: dockMa.containsMouse

            width:  hovered ? 44 : 36
            height: 44
            anchors.verticalCenter: parent?.verticalCenter

            Behavior on width {
                NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
            }

            // Fondo hover
            Rectangle {
                anchors.centerIn: parent
                width:  parent.hovered ? 38 : 32
                height: width
                radius: width / 2
                color:  parent.hovered
                        ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.15)
                        : "transparent"
                Behavior on width { NumberAnimation { duration: Theme.animFast } }
                Behavior on color { ColorAnimation  { duration: Theme.animFast } }
            }

            // Icono
            Text {
                anchors.centerIn: parent
                text:           modelData.icon
                font.pixelSize: parent.hovered ? 22 : 18
                font.family:    Theme.fontMono
                color:          parent.hovered ? Theme.blue : Theme.subtext

                Behavior on font.pixelSize { NumberAnimation { duration: Theme.animFast } }
                Behavior on color          { ColorAnimation  { duration: Theme.animFast } }

                // Rebote al hacer click
                SequentialAnimation on scale {
                    id: clickAnim
                    running: false
                    NumberAnimation { to: 0.75; duration: 80  }
                    NumberAnimation { to: 1.1;  duration: 100 }
                    NumberAnimation { to: 1.0;  duration: 80  }
                }
            }

            // Tooltip nombre
            Rectangle {
                anchors.bottom:           parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottomMargin:     6
                visible:  parent.hovered
                color:    Qt.rgba(Theme.mantle.r, Theme.mantle.g, Theme.mantle.b, 0.95)
                border.color: Theme.border
                border.width: 1
                radius:   6
                width:    tipTxt.implicitWidth + 12
                height:   tipTxt.implicitHeight + 6

                opacity: parent.hovered ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }

                Text {
                    id: tipTxt
                    anchors.centerIn: parent
                    text:           modelData.name
                    color:          Theme.text
                    font.pixelSize: 10
                    font.family:    Theme.fontUi
                }
            }

            MouseArea {
                id: dockMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape:  Qt.PointingHandCursor
                onClicked: {
                    clickAnim.running = true
                    Quickshell.exec(modelData.cmd)
                }
            }
        }
    }
}
