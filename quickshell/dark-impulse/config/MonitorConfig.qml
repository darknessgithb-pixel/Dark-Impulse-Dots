// ╔══════════════════════════════════════════════════════════╗
// ║  MonitorConfig.qml — Config por monitor                 ║
// ║  Lee ~/.config/dark-impulse/monitors/<name>/config.json ║
// ║  Override por pantalla de cualquier opción global       ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // Config global cargada de ~/.config/dark-impulse/config.json
    property var global: ({
        bar: {
            position: "bottom",
            height: 56,
            margin: 8,
            showDock: true,
            showWeather: true,
            showCava: true
        },
        dashboard: {
            enabled: true,
            showLyrics: true,
            showBeatVisualizer: true
        },
        appearance: {
            blur: true,
            transparency: 0.88,
            roundness: 16,
            animSpeed: 1.0
        },
        services: {
            weatherLocation: "",
            useFahrenheit: false,
            gpuType: "amd",
            cavaBarCount: 20,
            lyricsBackend: "lrclib"
        }
    })

    // Cache de configs por monitor: { "DP-1": {...}, "HDMI-1": {...} }
    property var monitors: ({})

    // Obtener config para un monitor específico (merge global + override)
    function forMonitor(screenName) {
        var override = monitors[screenName] || {}
        return mergeDeep(JSON.parse(JSON.stringify(global)), override)
    }

    // Deep merge de objetos
    function mergeDeep(target, source) {
        for (var key in source) {
            if (source[key] !== null && typeof source[key] === 'object'
                && !Array.isArray(source[key])) {
                if (!target[key]) target[key] = {}
                mergeDeep(target[key], source[key])
            } else {
                target[key] = source[key]
            }
        }
        return target
    }

    // Cargar config global al iniciar
    Component.onCompleted: {
        globalLoader.running = true
        monitorScanner.running = true
    }

    Process {
        id: globalLoader
        command: ["bash", "-c",
            "cat ~/.config/dark-impulse/config.json 2>/dev/null || echo '{}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var parsed = JSON.parse(text.trim())
                    root.global = root.mergeDeep(root.global, parsed)
                } catch(e) {}
            }
        }
    }

    // Escanear configs de monitores disponibles
    Process {
        id: monitorScanner
        command: ["bash", "-c",
            "find ~/.config/dark-impulse/monitors -name 'config.json' 2>/dev/null " +
            "| while read f; do " +
            "  name=$(basename $(dirname $f)); " +
            "  echo \"$name|$(cat $f)\"; " +
            "done"]
        stdout: SplitParser {
            onRead: (line) => {
                var sep = line.indexOf("|")
                if (sep < 0) return
                var name = line.substring(0, sep)
                var json = line.substring(sep + 1)
                try {
                    var cfg = root.monitors
                    cfg[name] = JSON.parse(json)
                    root.monitors = cfg
                } catch(e) {}
            }
        }
    }

    // Watcher: recargar si cambia la config
    Timer {
        interval: 5000
        running:  true
        repeat:   true
        onTriggered: {
            globalLoader.running  = true
            monitorScanner.running = true
        }
    }
}
