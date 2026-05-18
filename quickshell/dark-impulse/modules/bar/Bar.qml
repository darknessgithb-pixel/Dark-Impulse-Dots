// ╔══════════════════════════════════════════════════════════╗
// ║  Bar.qml — Barra estilo dark-impulse               ║
// ║  Dock de iconos arriba · Info completa abajo            ║
// ║  Todo en Quickshell QML                                 ║
// ╚══════════════════════════════════════════════════════════╝
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import "../common"
import "../services"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar
        required property var modelData
        screen: modelData

        anchors.bottom: true
        anchors.left:   true
        anchors.right:  true
        margins.bottom: 8
        margins.left:   10
        margins.right:  10

        implicitHeight: 56
        color:          "transparent"
        WlrLayershell.layer:         WlrLayer.Top
        WlrLayershell.exclusionZone: 64

        Rectangle {
            anchors.fill: parent
            color:        Qt.rgba(0.08, 0.08, 0.14, 0.88)
            radius:       16
            border.color: Qt.rgba(1, 1, 1, 0.07)
            border.width: 1

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled:        true
                shadowColor:          Qt.rgba(0, 0, 0, 0.45)
                shadowBlur:           0.6
                shadowVerticalOffset: -3
            }

            RowLayout {
                anchors.fill:    parent
                anchors.leftMargin:  10
                anchors.rightMargin: 10
                anchors.topMargin:   0
                anchors.bottomMargin: 0
                spacing: 6

                // ── IZQUIERDA ──────────────────────────────────
                RowLayout {
                    spacing: 4

                    // Workspace indicator + nombre
                    RowLayout {
                        spacing: 6

                        Text {
                            text:           "󰣇"
                            color:          Theme.blue
                            font.pixelSize: 16
                            font.family:    Theme.fontMono
                        }

                        Column {
                            spacing: 0
                            Text {
                                text:           "Desktop"
                                color:          Theme.overlay0
                                font.pixelSize: 8
                                font.family:    Theme.fontUi
                                font.capitalization: Font.AllUppercase
                                letterSpacing:  1
                            }
                            Text {
                                text:           "Workspace " + (Hyprland.focusedWorkspace?.id ?? 1)
                                color:          Theme.text
                                font.pixelSize: 11
                                font.weight:    Font.SemiBold
                                font.family:    Theme.fontUi
                            }
                        }
                    }

                    // Separador
                    Rectangle { width: 1; height: 28; color: Theme.surface1; opacity: 0.6 }

                    // Workspaces pills
                    WorkspacePills {}

                    // Separador
                    Rectangle { width: 1; height: 28; color: Theme.surface1; opacity: 0.6 }

                    // Título ventana activa
                    WindowTitle {}
                }

                Item { Layout.fillWidth: true }

                // ── CENTRO: CAVA + Dock ───────────────────────
                RowLayout {
                    spacing: 8

                    // CAVA visualizer izquierda del dock
                    CavaWidget { visible: CavaService.bars.length > 0 }

                    // Dock de apps
                    AppDock {}

                    // CAVA visualizer derecha del dock
                    CavaWidget { visible: CavaService.bars.length > 0 }
                }

                Item { Layout.fillWidth: true }

                // ── DERECHA ────────────────────────────────────
                RowLayout {
                    spacing: 2

                    // Música
                    MediaWidget {}

                    // Separador
                    Rectangle { width: 1; height: 28; color: Theme.surface1; opacity: 0.6 }

                    // Workspaces dots (estilo ii)
                    WorkspaceDots {}

                    // Separador
                    Rectangle { width: 1; height: 28; color: Theme.surface1; opacity: 0.6 }

                    // Reloj + fecha
                    ClockWidget {}

                    // Separador
                    Rectangle { width: 1; height: 28; color: Theme.surface1; opacity: 0.6 }

                    // Stats rápidos
                    CpuWidget {}
                    RamWidget {}

                    // Separador
                    Rectangle { width: 1; height: 28; color: Theme.surface1; opacity: 0.6 }

                    // Clima
                    WeatherWidget {}

                    // Separador
                    Rectangle { width: 1; height: 28; color: Theme.surface1; opacity: 0.6 }

                    // Game mode badge
                    GameModeWidget {}

                    // Tray
                    SystemTrayWidget {}

                    // Botón panel lateral (foto 3)
                    BarButton {
                        text:      "󰂚"
                        textColor: panelMa.containsMouse ? Theme.blue : Theme.overlay1
                        bgColor:   panelMa.containsMouse
                                   ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.14)
                                   : "transparent"
                        fontSize:  16
                        onClicked: SidePanelState.toggle()

                        MouseArea {
                            id: panelMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked:    SidePanelState.toggle()
                            cursorShape:  Qt.PointingHandCursor
                        }
                    }
                }
            }
        }
    }
}
