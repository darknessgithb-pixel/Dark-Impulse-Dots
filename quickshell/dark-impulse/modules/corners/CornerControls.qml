// ╔══════════════════════════════════════════════════════════╗
// ║  CornerControls.qml — Zonas de esquina con scroll       ║
// ║  Esquina inferior derecha → Volumen con rueda           ║
// ║  Esquina inferior izquierda → Brillo con rueda          ║
// ╚══════════════════════════════════════════════════════════╝
import Quickshell
import Quickshell.Io
import QtQuick
import "../common"
import "../services"

Variants {
    model: Quickshell.screens

    Item {
        required property var modelData

        // ── Esquina inferior derecha: Volumen ─────────────────
        PanelWindow {
            screen: modelData
            anchors.bottom: true
            anchors.right:  true
            implicitWidth:  80
            implicitHeight: 80
            color: "transparent"
            WlrLayershell.layer:         WlrLayer.Overlay
            WlrLayershell.exclusionZone: 0
            WlrLayershell.passthrough:   true

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
                onWheel: (e) => {
                    if (e.angleDelta.y > 0) AudioService.volUp()
                    else AudioService.volDown()
                    // Mostrar OSD
                    volumeOsd.show()
                }
            }
        }

        // ── Esquina inferior izquierda: Brillo ────────────────
        PanelWindow {
            screen: modelData
            anchors.bottom: true
            anchors.left:   true
            implicitWidth:  80
            implicitHeight: 80
            color: "transparent"
            WlrLayershell.layer:         WlrLayer.Overlay
            WlrLayershell.exclusionZone: 0
            WlrLayershell.passthrough:   true

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
                onWheel: (e) => {
                    brightnessCmd.command = [
                        "brightnessctl", "set",
                        e.angleDelta.y > 0 ? "5%+" : "5%-"
                    ]
                    brightnessCmd.running = true
                    brightnessOsd.show()
                }
            }

            Process {
                id: brightnessCmd
                command: []
            }
        }
    }
}
