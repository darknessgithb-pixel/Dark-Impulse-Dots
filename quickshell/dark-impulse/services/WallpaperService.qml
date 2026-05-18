// ╔══════════════════════════════════════════════════════════╗
// ║  WallpaperService.qml — Sistema de wallpapers           ║
// ║  Preview en hover en tiempo real · swww · colores       ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // ── Estado ────────────────────────────────────────────────
    property var    list:         []
    property int    currentIndex: 0
    property string current:      ""
    property string previewing:   ""   // ruta en preview hover
    property bool   isPreview:    false

    // Transiciones disponibles
    readonly property var transitions: [
        "grow", "outer", "wipe", "wave", "fade", "center"
    ]

    // ── API pública ───────────────────────────────────────────

    // Aplicar wallpaper definitivamente
    function set(path) {
        if (!path || path === root.current) return
        root.isPreview = false
        root.previewing = ""
        root.current   = path

        var idx = root.list.indexOf(path)
        if (idx >= 0) root.currentIndex = idx

        var trans = transitions[Math.floor(Math.random() * transitions.length)]
        _applyWallpaper(path, trans, 1.0)
        _saveState(path)
        _generateScheme(path, false)
    }

    // Preview en hover — aplica sin guardar, transición rápida
    function preview(path) {
        if (!path || path === root.previewing) return
        root.previewing = path
        root.isPreview  = true
        _applyWallpaper(path, "fade", 0.4)
        _generateScheme(path, true)
    }

    // Cancelar preview — volver al wallpaper actual
    function stopPreview() {
        if (!root.isPreview) return
        root.isPreview  = false
        root.previewing = ""
        if (root.current) {
            _applyWallpaper(root.current, "fade", 0.3)
            Colours.stopPreview()
        }
    }

    function next() {
        if (root.list.length === 0) return
        var idx = (root.currentIndex + 1) % root.list.length
        set(root.list[idx])
    }

    function previous() {
        if (root.list.length === 0) return
        var idx = (root.currentIndex - 1 + root.list.length) % root.list.length
        set(root.list[idx])
    }

    function random() {
        if (root.list.length === 0) return
        var idx = Math.floor(Math.random() * root.list.length)
        set(root.list[idx])
    }

    function reload() { scanProc.running = true }

    // ── Internos ──────────────────────────────────────────────
    function _applyWallpaper(path, transition, duration) {
        applyProc.command = [
            "swww", "img", path,
            "--transition-type",     transition,
            "--transition-pos",      "0.5,0.5",
            "--transition-duration", String(duration),
            "--transition-fps",      "60"
        ]
        applyProc.running = true
    }

    function _saveState(path) {
        saveProc.command = ["bash", "-c",
            "mkdir -p ~/.local/state/dark-impulse/wallpaper && " +
            "echo " + JSON.stringify(path) +
            " > ~/.local/state/dark-impulse/wallpaper/path.txt"]
        saveProc.running = true
    }

    // Generar esquema de colores desde el wallpaper
    // isPreview=true → colores temporales sin guardar
    function _generateScheme(path, isPreview) {
        schemeProc.isPreview = isPreview
        schemeProc.command   = ["bash", "-c",
            // Intentar matugen primero
            "if command -v matugen &>/dev/null; then " +
            "  OUT=$(matugen image " + JSON.stringify(path) +
            "  --json dark 2>/dev/null); " +
            "  [ -n \"$OUT\" ] && echo \"$OUT\" && exit 0; " +
            "fi; " +
            // Fallback: wal
            "if command -v wal &>/dev/null; then " +
            "  wal -i " + JSON.stringify(path) + " -n -q 2>/dev/null; " +
            "  cat ~/.cache/wal/colors.json 2>/dev/null && exit 0; " +
            "fi; " +
            "echo '{}'"]
        schemeProc.running = true
    }

    // ── Procesos ──────────────────────────────────────────────
    Process {
        id: scanProc
        command: ["bash", "-c",
            "find ~/Pictures/Wallpapers -maxdepth 3 -type f " +
            "\\( -iname '*.jpg' -o -iname '*.jpeg' " +
            "-o -iname '*.png' -o -iname '*.webp' \\) " +
            "| sort 2>/dev/null"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.trim().split("\n").filter(l => l.length > 0)
                root.list = lines
                if (lines.length > 0 && !root.current) {
                    stateFile.reload()
                }
            }
        }
    }

    // Leer último wallpaper guardado
    FileView {
        id: stateFile
        path: Qt.resolvedUrl(
            "file:///home/" + Qt.application.name + "/.local/state/dark-impulse/wallpaper/path.txt")
        onTextChanged: {
            var saved = text.trim()
            if (saved && root.list.includes(saved)) {
                root.current      = saved
                root.currentIndex = root.list.indexOf(saved)
            } else if (root.list.length > 0) {
                root.current = root.list[0]
            }
        }
    }

    Process { id: applyProc; command: [] }
    Process { id: saveProc;  command: [] }

    Process {
        id: schemeProc
        property bool isPreview: false
        command: []
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim() || text.trim() === "{}") return
                if (schemeProc.isPreview) {
                    Colours.loadPreview(text.trim())
                } else {
                    // Guardar scheme y dejar que FileView lo recargue
                    saveSchemeProc.command = ["bash", "-c",
                        "mkdir -p ~/.local/state/dark-impulse && " +
                        "echo " + JSON.stringify(text.trim()) +
                        " > ~/.local/state/dark-impulse/scheme.json"]
                    saveSchemeProc.running = true
                }
            }
        }
    }

    Process { id: saveSchemeProc; command: [] }

    // Refrescar lista periódicamente
    Timer {
        interval: 30000
        running:  true
        repeat:   true
        onTriggered: scanProc.running = true
    }
}
