// ╔══════════════════════════════════════════════════════════╗
// ║  CavaService.qml — Visualizador de audio                ║
// ║  Lee stdout de cava en tiempo real                      ║
// ║  Compatible con plugin Dark Impulse si está instalado      ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // Número de barras (configurable)
    property int   barCount: 20
    // Valores de las barras 0.0-1.0
    property var   bars:     []
    // Beat detector: true en el beat
    property bool  onBeat:   false
    property real  beatIntensity: 0.0

    // Estado
    property bool  running_: false

    function start() {
        if (running_) return
        running_ = true
        _writeCavaConfig()
        cavaProc.running = true
    }

    function stop() {
        running_ = false
        cavaProc.running = false
    }

    // Generar config temporal de cava
    function _writeCavaConfig() {
        configProc.command = ["bash", "-c",
            "mkdir -p /tmp/dark-impulse && cat > /tmp/dark-impulse/cava.cfg << 'CAVCFG'\n" +
            "[general]\n" +
            "bars = " + barCount + "\n" +
            "framerate = 60\n" +
            "sleep_timer = 0\n\n" +
            "[input]\n" +
            "method = pipewire\n" +
            "source = auto\n\n" +
            "[output]\n" +
            "method = raw\n" +
            "raw_target = /dev/stdout\n" +
            "data_format = ascii\n" +
            "ascii_max_range = 100\n" +
            "CAVCFG"
        ]
        configProc.running = true
    }

    Process {
        id: configProc
        command: []
    }

    // Proceso cava — lee barras ASCII en tiempo real
    Process {
        id: cavaProc
        command: ["bash", "-c",
            "sleep 0.2 && cava -p /tmp/dark-impulse/cava.cfg 2>/dev/null"]
        stdout: SplitParser {
            onRead: (line) => {
                var trimmed = line.trim()
                if (!trimmed) return

                // Parsear valores separados por ;
                var parts = trimmed.split(";").filter(p => p.length > 0)
                if (parts.length === 0) return

                var newBars = parts.map(p => Math.min(parseInt(p) / 100.0, 1.0))
                root.bars = newBars

                // Beat detection: si el promedio sube rápido es un beat
                var avg = newBars.reduce((a, b) => a + b, 0) / newBars.length
                var maxBar = Math.max(...newBars)
                if (maxBar > 0.75 && !root.onBeat) {
                    root.onBeat = true
                    root.beatIntensity = maxBar
                    beatTimer.restart()
                }
            }
        }
    }

    // Reset beat después de 150ms
    Timer {
        id: beatTimer
        interval: 150
        onTriggered: {
            root.onBeat = false
            root.beatIntensity = 0.0
        }
    }

    // Iniciar automáticamente
    Component.onCompleted: {
        // Pequeño delay para que cava config esté lista
        startTimer.running = true
    }

    Timer {
        id: startTimer
        interval: 1500
        onTriggered: root.start()
    }
}
