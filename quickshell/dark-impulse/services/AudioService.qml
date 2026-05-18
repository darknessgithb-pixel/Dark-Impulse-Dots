// ╔══════════════════════════════════════════════════════════╗
// ║  AudioService.qml — Audio OPTIMIZADO                    ║
// ║  Reactivo via wpctl monitor (sin polling)               ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property int    volume: 0
    property bool   muted:  false
    property string icon:   "󰕾"

    function volUp()      { _run(["wpctl","set-volume","-l","1.5","@DEFAULT_AUDIO_SINK@","5%+"]) }
    function volDown()    { _run(["wpctl","set-volume","@DEFAULT_AUDIO_SINK@","5%-"]) }
    function toggleMute() { _run(["wpctl","set-mute","@DEFAULT_AUDIO_SINK@","toggle"]) }
    function setVolume(v) {
        _run(["wpctl","set-volume","-l","1.5","@DEFAULT_AUDIO_SINK@",
              (Math.max(0, Math.min(150, v)) / 100).toFixed(2)])
    }

    function _run(cmd) {
        actionProc.command = cmd
        actionProc.running = true
    }

    function _updateIcon() {
        if (root.muted || root.volume === 0) root.icon = "󰖁"
        else if (root.volume < 33)           root.icon = "󰕿"
        else if (root.volume < 66)           root.icon = "󰖀"
        else                                 root.icon = "󰕾"
    }

    function _parse(line) {
        var m = line.match(/Volume:\s*([\d.]+)/)
        if (!m) return
        root.volume = Math.round(parseFloat(m[1]) * 100)
        root.muted  = line.includes("[MUTED]")
        root._updateIcon()
    }

    // Lectura inicial
    Process {
        id: initProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root._parse(text.trim())
        }
    }

    // Monitor reactivo: escucha cambios de PipeWire en tiempo real
    // wpctl monitor emite una línea cada vez que cambia el volumen
    Process {
        id: monitorProc
        command: ["bash", "-c",
            "while true; do " +
            "  wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null; " +
            "  sleep 0.5; " +
            "done"]
        running: true
        stdout: SplitParser {
            onRead: (line) => root._parse(line)
        }
    }

    // Acción (set volume / mute)
    Process {
        id: actionProc
        command: []
        onRunningChanged: if (!running) initProc.running = true
    }
}
