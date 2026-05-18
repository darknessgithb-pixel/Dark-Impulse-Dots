// ╔══════════════════════════════════════════════════════════╗
// ║  SidePanel.qml — Panel lateral derecho                  ║
// ║  Quick toggles · Notificaciones · To-do                 ║
// ║  Estilo foto 3 — dark-impulse                      ║
// ╚══════════════════════════════════════════════════════════╝
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../common"
import "../services"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: panel
        required property var modelData
        screen: modelData

        anchors.top:    true
        anchors.right:  true
        anchors.bottom: true
        margins.top:    8
        margins.right:  8
        margins.bottom: 72   // Sobre la barra

        implicitWidth: 320
        color: "transparent"
        WlrLayershell.layer:         WlrLayer.Top
        WlrLayershell.exclusionZone: 0
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        // Conectar al estado global
        Connections {
            target: SidePanelState
            function onVisible_Changed() {
                panelRect.visible = SidePanelState.visible_
            }
        }

        Rectangle {
            id: panelRect
            anchors.fill: parent
            color:        Qt.rgba(0.07, 0.07, 0.13, 0.94)
            radius:       18
            border.color: Theme.border
            border.width: 1
            visible:      SidePanelState.visible_
            clip:         true

            // Entrada animada desde la derecha
            transform: Translate {
                x: panelRect.visible ? 0 : 340
                Behavior on x {
                    NumberAnimation {
                        duration: Theme.animSlow
                        easing.type: Easing.OutCubic
                    }
                }
            }
            opacity: panelRect.visible ? 1.0 : 0.0
            Behavior on opacity {
                NumberAnimation { duration: Theme.animNormal }
            }

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled:       true
                shadowColor:         Qt.rgba(0,0,0,0.5)
                shadowBlur:          0.8
                shadowHorizontalOffset: -6
            }

            // Cerrar al hacer click fuera
            Keys.onEscapePressed: SidePanelState.hide()

            ColumnLayout {
                anchors.fill:    parent
                anchors.margins: 16
                spacing:         12

                // ── Header: uptime + botones acción ───────────
                RowLayout {
                    Layout.fillWidth: true

                    Column {
                        spacing: 1
                        Text {
                            text:           "▲ " + uptimeStr
                            color:          Theme.text
                            font.pixelSize: 14
                            font.weight:    Font.SemiBold
                            font.family:    Theme.fontUi
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // Botones: editar, reload, settings, power
                    Repeater {
                        model: [
                            { icon: "󰏫", tip: "Editar config",  cmd: "kitty --title=editor nano ~/.config/hypr/custom/userprefs.conf" },
                            { icon: "󰑓", tip: "Reload shell",   cmd: "qs -c dark-impulse --reload" },
                            { icon: "󰒓", tip: "Settings",       cmd: "qs-settings" },
                            { icon: "⏻",  tip: "Apagar",        cmd: "wlogout --protocol layer-shell" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            width: 30; height: 30; radius: 15
                            color: hMa.containsMouse
                                   ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.2)
                                   : Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.5)
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                            Text {
                                anchors.centerIn: parent
                                text:           modelData.icon
                                color:          Theme.text
                                font.pixelSize: 14
                                font.family:    Theme.fontMono
                            }
                            MouseArea {
                                id: hMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape:  Qt.PointingHandCursor
                                onClicked:    Quickshell.exec(modelData.cmd)
                            }
                        }
                    }
                }

                // Separador
                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.surface1 }

                // ── Quick Toggles ─────────────────────────────
                Text {
                    text:           "Control rápido"
                    color:          Theme.overlay0
                    font.pixelSize: 10
                    font.family:    Theme.fontUi
                    font.capitalization: Font.AllUppercase
                    letterSpacing:  1.5
                }

                // Red + Bluetooth (fila ancha)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    QuickToggle {
                        Layout.fillWidth: true
                        icon:  "󰤨"
                        label: NetworkService.wifi ? (NetworkService.ssid || "WiFi") : "Ethernet"
                        sublabel: NetworkService.ip || "sin IP"
                        active: NetworkService.connected
                        activeColor: Theme.teal
                        onToggled: Quickshell.exec("nm-connection-editor")
                    }

                    QuickToggle {
                        Layout.fillWidth: true
                        icon:  "󰂯"
                        label: "Bluetooth"
                        sublabel: "No conectado"
                        active: false
                        activeColor: Theme.blue
                        onToggled: Quickshell.exec("blueman-manager")
                    }
                }

                // Audio + Night light + Game mode (fila)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    QuickToggle {
                        Layout.fillWidth: true
                        icon:  AudioService.muted ? "󰖁" : "󰕾"
                        label: "Audio"
                        sublabel: AudioService.muted ? "silenciado" : AudioService.volume + "%"
                        active: !AudioService.muted
                        activeColor: Theme.sky
                        onToggled: AudioService.toggleMute()
                    }

                    QuickToggle {
                        Layout.fillWidth: true
                        icon:  "󰌖"
                        label: "Night Light"
                        sublabel: nlActive ? "activo" : "apagado"
                        active: nlActive
                        activeColor: Theme.peach
                        property bool nlActive: false
                        onToggled: {
                            nlActive = !nlActive
                            Quickshell.exec(nlActive
                                ? "hyprctl keyword decoration:screen_shader ~/.config/hypr/shaders/nightlight.glsl"
                                : "hyprctl keyword decoration:screen_shader ''")
                        }
                    }

                    QuickToggle {
                        Layout.fillWidth: true
                        icon:  "󰊗"
                        label: "Game Mode"
                        sublabel: gmActive ? "activo" : "normal"
                        active: gmActive
                        activeColor: Theme.yellow
                        property bool gmActive: false
                        onToggled: Quickshell.exec("~/.config/hypr/scripts/gamemode.sh")
                    }
                }

                // Volumen slider
                VolumeSlider {}

                // Brillo slider
                BrightnessSlider {}

                // Separador
                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.surface1 }

                // ── Notificaciones ────────────────────────────
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text:           "󰂚  Notificaciones"
                        color:          Theme.overlay0
                        font.pixelSize: 10
                        font.family:    Theme.fontUi
                        font.capitalization: Font.AllUppercase
                        letterSpacing:  1.5
                    }
                    Item { Layout.fillWidth: true }
                    // Limpiar todo
                    Rectangle {
                        visible: notifServer.trackedNotifications.length > 0
                        width: 50; height: 18; radius: 9
                        color: clearMa.containsMouse
                               ? Qt.rgba(Theme.red.r, Theme.red.g, Theme.red.b, 0.2)
                               : Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.5)
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text {
                            anchors.centerIn: parent
                            text:  "Limpiar"
                            color: Theme.red
                            font.pixelSize: 9
                            font.family:    Theme.fontUi
                        }
                        MouseArea {
                            id: clearMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape:  Qt.PointingHandCursor
                            onClicked: {
                                for (var i = 0; i < notifServer.trackedNotifications.length; i++)
                                    notifServer.trackedNotifications[i].expire()
                            }
                        }
                    }
                }

                NotificationServer { id: notifServer; keepOnReload: true }

                // Lista de notificaciones
                Item {
                    Layout.fillWidth:  true
                    Layout.preferredHeight: Math.min(notifColumn.implicitHeight, 200)
                    clip: true

                    // Sin notificaciones
                    Column {
                        anchors.centerIn: parent
                        spacing: 6
                        visible: notifServer.trackedNotifications.length === 0

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text:  "󰂚"
                            color: Theme.overlay0
                            font.pixelSize: 32
                            font.family:    Theme.fontMono
                        }
                        Text {
                            text:  "Nothing"
                            color: Theme.overlay0
                            font.pixelSize: 12
                            font.family:    Theme.fontUi
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text:  "0 notifications"
                            color: Theme.surface2
                            font.pixelSize: 10
                            font.family:    Theme.fontUi
                        }
                    }

                    Column {
                        id: notifColumn
                        anchors.left:  parent.left
                        anchors.right: parent.right
                        spacing: 6

                        Repeater {
                            model: notifServer.trackedNotifications
                            delegate: Rectangle {
                                required property Notification modelData
                                width:         parent.width
                                height:        nRow.implicitHeight + 16
                                color:         Qt.rgba(Theme.surface0.r, Theme.surface0.g, Theme.surface0.b, 0.6)
                                radius:        10
                                border.color:  Theme.border
                                border.width:  1

                                RowLayout {
                                    id: nRow
                                    anchors {
                                        left:  parent.left
                                        right: parent.right
                                        top:   parent.top
                                        margins: 10
                                    }
                                    spacing: 8

                                    Image {
                                        visible: modelData.appIcon !== ""
                                        source:  modelData.appIcon
                                        Layout.preferredWidth:  28
                                        Layout.preferredHeight: 28
                                        Layout.alignment: Qt.AlignTop
                                        smooth: true; mipmap: true
                                    }

                                    Column {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text {
                                            width:          parent.width
                                            text:           modelData.summary
                                            color:          Theme.text
                                            font.pixelSize: 12
                                            font.weight:    Font.SemiBold
                                            font.family:    Theme.fontUi
                                            elide:          Text.ElideRight
                                        }
                                        Text {
                                            visible:        modelData.body !== ""
                                            width:          parent.width
                                            text:           modelData.body
                                            color:          Theme.subtext
                                            font.pixelSize: 11
                                            font.family:    Theme.fontUi
                                            wrapMode:       Text.WordWrap
                                            maximumLineCount: 2
                                            elide:          Text.ElideRight
                                        }
                                    }

                                    Text {
                                        text:  "✕"
                                        color: Theme.overlay0
                                        font.pixelSize: 11
                                        Layout.alignment: Qt.AlignTop
                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked:    modelData.expire()
                                            cursorShape:  Qt.PointingHandCursor
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Separador
                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.surface1 }

                // ── To-do list ────────────────────────────────
                TodoWidget { Layout.fillWidth: true }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // Uptime
    property string uptimeStr: "..."
    Process {
        id: uptimeProc
        command: ["bash", "-c", "uptime -p | sed 's/up //'"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: parent.parent.uptimeStr = text.trim()
        }
    }
    Timer {
        interval: 60000; running: true; repeat: true
        onTriggered: uptimeProc.running = true
    }
}
