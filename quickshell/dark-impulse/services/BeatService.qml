// BeatService.qml — Lee el beat detector y expone los eventos
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool  onBeat:        false
    property real  beatIntensity: 0.0
    property bool  available:     false

    // También escucha a CavaService como fallback
    Connections {
        target: CavaService
        function onOnBeatChanged() {
            if (!root.available && CavaService.onBeat) {
                root.onBeat       = true
                root.beatIntensity = CavaService.beatIntensity
                resetTimer.restart()
            }
        }
    }

    Timer {
        id: resetTimer
        interval: 150
        onTriggered: { root.onBeat = false; root.beatIntensity = 0.0 }
    }

    // Intentar arrancar el beat detector compilado
    Component.onCompleted: checkProc.running = true

    Process {
        id: checkProc
        command: ["bash", "-c",
            "[ -f ~/.config/dark-impulse/beat_detector ] && echo 'ok' || " +
            "[ -f /usr/lib/dark-impulse/beat_detector ] && echo 'ok' || echo 'missing'"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() === "ok") {
                    root.available = true
                    bdProc.running = true
                }
                // Si no está compilado, CavaService hace de fallback
            }
        }
    }

    Process {
        id: bdProc
        command: ["bash", "-c",
            "BD=~/.config/dark-impulse/beat_detector; " +
            "[ ! -f $BD ] && BD=/usr/lib/dark-impulse/beat_detector; " +
            "$BD 2>/dev/null"]
        stdout: SplitParser {
            onRead: (line) => {
                if (!line.startsWith("beat")) return
                var parts = line.split(" ")
                root.beatIntensity = parts.length > 1 ? parseFloat(parts[1]) : 0.5
                root.onBeat = true
                resetTimer.restart()
            }
        }
    }
}
