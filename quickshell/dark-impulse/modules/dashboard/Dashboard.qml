// ╔══════════════════════════════════════════════════════════╗
// ║  Dashboard.qml — Panel flotante estilo Dark Impulse        ║
// ║  3 pestañas: Dashboard · Media · Performance            ║
// ║  Se abre al hacer hover en el botón de la barra         ║
// ╚══════════════════════════════════════════════════════════╝
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../common"
import "../services"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: dashWin
        required property var modelData
        screen: modelData

        anchors.top:  true
        anchors.left: true

        // Posición: centrado horizontalmente
        margins.top:  0
        margins.left: Math.round((modelData.width - panelWidth) / 2)

        readonly property int panelWidth:  580
        readonly property int panelHeight: 320

        implicitWidth:  panelWidth
        implicitHeight: panelHeight + 8  // +8 zona sensible top

        color: "transparent"
        WlrLayershell.layer:         WlrLayer.Top
        WlrLayershell.exclusionZone: 0
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        // ── Estado ────────────────────────────────────────────
        property bool  revealed:    false
        property int   activeTab:   0   // 0=Dashboard 1=Media 2=Performance
        property bool  hoveringBar: false  // señal externa desde Bar.qml

        onRevealedChanged: SystemService.fastMode = revealed

        // ── Zona sensible superior (hover desde fuera) ────────
        Rectangle {
            id: triggerZone
            anchors.top:   parent.top
            anchors.left:  parent.left
            anchors.right: parent.right
            height: 8
            color: "transparent"

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered:    dashWin.revealed = true
            }
        }

        // ── Panel principal ───────────────────────────────────
        Rectangle {
            id: panel
            anchors.top:   triggerZone.bottom
            anchors.left:  parent.left
            anchors.right: parent.right
            height: dashWin.panelHeight

            color:        Theme.dashBg
            radius:       18
            border.color: Theme.border
            border.width: 1

            // Entrada suave desde arriba
            opacity:          dashWin.revealed ? 1.0 : 0.0
            transform: Translate {
                y: dashWin.revealed ? 0 : -20
                Behavior on y {
                    NumberAnimation {
                        duration: Theme.animSlow
                        easing.type: Easing.OutCubic
                    }
                }
            }
            Behavior on opacity {
                NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
            }

            layer.enabled: dashWin.revealed
            layer.effect: MultiEffect {
                blurEnabled: true
                blur:        0.3
                blurMax:     20
                shadowEnabled:        true
                shadowColor:          Qt.rgba(0,0,0,0.5)
                shadowBlur:           0.8
                shadowVerticalOffset: 8
            }

            // Cerrar al salir del panel
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                propagateComposedEvents: true
                onExited:  dashWin.revealed = false
                onPressed: (e) => e.accepted = false
            }

            ColumnLayout {
                anchors.fill:    parent
                anchors.margins: 0
                spacing:         0

                // ── Barra de pestañas ─────────────────────────
                Rectangle {
                    Layout.fillWidth: true
                    height: 44
                    color:  "transparent"
                    radius: 18

                    // Fondo sutil en la barra de tabs
                    Rectangle {
                        anchors.fill: parent
                        color: Qt.rgba(0,0,0,0.2)
                        radius: 18
                        // Solo esquinas superiores redondeadas
                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.left:   parent.left
                            anchors.right:  parent.right
                            height: 18
                            color:  parent.color
                        }
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: 4

                        Repeater {
                            model: [
                                { label: "Dashboard", icon: "󰕮" },
                                { label: "Media",     icon: "󰎆" },
                                { label: "Performance", icon: "󰻠" }
                            ]

                            delegate: Rectangle {
                                required property var  modelData
                                required property int  index
                                property bool isActive: dashWin.activeTab === index

                                width:  130; height: 34
                                radius: 10
                                color:  isActive
                                        ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.18)
                                        : "transparent"

                                Behavior on color {
                                    ColorAnimation { duration: Theme.animFast }
                                }

                                Row {
                                    anchors.centerIn: parent
                                    spacing: 7

                                    // Icono de pestaña — animado cuando está activo
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text:           modelData.icon
                                        font.pixelSize: 16
                                        font.family:    Theme.fontMono
                                        color:          isActive ? Theme.blue : Theme.overlay1

                                        // Icono de música gira cuando está activo y hay música
                                        rotation: (index === 1 && isActive && MediaService.playing)
                                                  ? musicRotation : 0

                                        Behavior on color    { ColorAnimation  { duration: Theme.animFast } }
                                        Behavior on rotation { NumberAnimation { duration: 300 } }
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text:           modelData.label
                                        font.pixelSize: 12
                                        font.weight:    isActive ? Font.SemiBold : Font.Normal
                                        font.family:    Theme.fontUi
                                        color:          isActive ? Theme.blue : Theme.overlay1
                                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                    }
                                }

                                // Indicador línea abajo
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width:  isActive ? 40 : 0
                                    height: 2
                                    radius: 1
                                    color:  Theme.blue
                                    Behavior on width {
                                        NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked:    dashWin.activeTab = index
                                    cursorShape:  Qt.PointingHandCursor
                                }
                            }
                        }
                    }

                    // Separador
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left:   parent.left
                        anchors.right:  parent.right
                        height: 1
                        color:  Theme.border
                    }
                }

                // ── Contenido de pestañas ─────────────────────
                Item {
                    Layout.fillWidth:  true
                    Layout.fillHeight: true

                    // Pestaña 0: Dashboard
                    DashTabDashboard {
                        anchors.fill: parent
                        anchors.margins: 16
                        opacity:  dashWin.activeTab === 0 ? 1.0 : 0.0
                        visible:  dashWin.activeTab === 0
                        Behavior on opacity {
                            NumberAnimation { duration: Theme.animFast }
                        }
                    }

                    // Pestaña 1: Media
                    DashTabMedia {
                        anchors.fill: parent
                        anchors.margins: 16
                        opacity:  dashWin.activeTab === 1 ? 1.0 : 0.0
                        visible:  dashWin.activeTab === 1
                        Behavior on opacity {
                            NumberAnimation { duration: Theme.animFast }
                        }
                    }

                    // Pestaña 2: Performance
                    DashTabPerformance {
                        anchors.fill: parent
                        anchors.margins: 16
                        opacity:  dashWin.activeTab === 2 ? 1.0 : 0.0
                        visible:  dashWin.activeTab === 2
                        Behavior on opacity {
                            NumberAnimation { duration: Theme.animFast }
                        }
                    }
                }
            }
        }
    }

    // Rotación continua del icono de música
    property real musicRotation: 0
    NumberAnimation on musicRotation {
        from:     0
        to:       360
        duration: 4000
        loops:    Animation.Infinite
        running:  MediaService.playing
    }
}
