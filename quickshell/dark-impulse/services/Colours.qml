// ╔══════════════════════════════════════════════════════════╗
// ║  Colours.qml — Sistema de colores Material 3            ║
// ║  Replica el sistema de Dark Impulse                        ║
// ║  Lee ~/.local/state/dark-impulse/scheme.json            ║
// ║  Se actualiza reactivamente al cambiar el wallpaper     ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // ── Estado ────────────────────────────────────────────────
    property bool   showPreview:   false
    property string schemeName:    "dark-impulse"
    property string schemeMode:    "dark"
    property real   wallLuminance: 0.5

    // ── Paleta activa (normal o preview) ──────────────────────
    readonly property var palette: showPreview ? previewPalette : mainPalette

    // Colores de acceso rápido (los más usados en QML)
    readonly property color primary:              palette.primary
    readonly property color onPrimary:            palette.onPrimary
    readonly property color primaryContainer:     palette.primaryContainer
    readonly property color onPrimaryContainer:   palette.onPrimaryContainer
    readonly property color secondary:            palette.secondary
    readonly property color onSecondary:          palette.onSecondary
    readonly property color secondaryContainer:   palette.secondaryContainer
    readonly property color tertiary:             palette.tertiary
    readonly property color onTertiary:           palette.onTertiary
    readonly property color surface:              palette.surface
    readonly property color onSurface:            palette.onSurface
    readonly property color surfaceVariant:       palette.surfaceVariant
    readonly property color onSurfaceVariant:     palette.onSurfaceVariant
    readonly property color surfaceContainer:     palette.surfaceContainer
    readonly property color surfaceContainerHigh: palette.surfaceContainerHigh
    readonly property color surfaceContainerLow:  palette.surfaceContainerLow
    readonly property color outline:              palette.outline
    readonly property color outlineVariant:       palette.outlineVariant
    readonly property color error:                palette.error
    readonly property color onError:              palette.onError
    readonly property color background:           palette.background
    readonly property color onBackground:         palette.onBackground

    // ── Función layer() — ajusta transparencia por luminancia ─
    // Replica el comportamiento de Dark Impulse
    function layer(color, alpha) {
        var lum = root.wallLuminance
        // Si el wallpaper es claro, oscurecer ligeramente; si es oscuro, aclarar
        var adj = lum > 0.6 ? 0.85 : lum < 0.3 ? 1.1 : 1.0
        return Qt.rgba(
            Math.min(color.r * adj, 1.0),
            Math.min(color.g * adj, 1.0),
            Math.min(color.b * adj, 1.0),
            alpha !== undefined ? alpha : color.a
        )
    }

    // ── Paleta principal ──────────────────────────────────────
    QtObject {
        id: mainPalette

        // Defaults: Catppuccin Mocha (se sobreescriben con scheme.json)
        property color primary:              "#89b4fa"
        property color onPrimary:            "#1e1e2e"
        property color primaryContainer:     "#313244"
        property color onPrimaryContainer:   "#cdd6f4"
        property color secondary:            "#cba6f7"
        property color onSecondary:          "#1e1e2e"
        property color secondaryContainer:   "#45475a"
        property color tertiary:             "#94e2d5"
        property color onTertiary:           "#1e1e2e"
        property color surface:              "#1e1e2e"
        property color onSurface:            "#cdd6f4"
        property color surfaceVariant:       "#313244"
        property color onSurfaceVariant:     "#a6adc8"
        property color surfaceContainer:     "#181825"
        property color surfaceContainerHigh: "#313244"
        property color surfaceContainerLow:  "#11111b"
        property color outline:              "#45475a"
        property color outlineVariant:       "#313244"
        property color error:                "#f38ba8"
        property color onError:              "#1e1e2e"
        property color background:           "#1e1e2e"
        property color onBackground:         "#cdd6f4"
    }

    // ── Paleta preview (wallpaper hover temporal) ─────────────
    QtObject {
        id: previewPalette
        property color primary:              mainPalette.primary
        property color onPrimary:            mainPalette.onPrimary
        property color primaryContainer:     mainPalette.primaryContainer
        property color onPrimaryContainer:   mainPalette.onPrimaryContainer
        property color secondary:            mainPalette.secondary
        property color onSecondary:          mainPalette.onSecondary
        property color secondaryContainer:   mainPalette.secondaryContainer
        property color tertiary:             mainPalette.tertiary
        property color onTertiary:           mainPalette.onTertiary
        property color surface:              mainPalette.surface
        property color onSurface:            mainPalette.onSurface
        property color surfaceVariant:       mainPalette.surfaceVariant
        property color onSurfaceVariant:     mainPalette.onSurfaceVariant
        property color surfaceContainer:     mainPalette.surfaceContainer
        property color surfaceContainerHigh: mainPalette.surfaceContainerHigh
        property color surfaceContainerLow:  mainPalette.surfaceContainerLow
        property color outline:              mainPalette.outline
        property color outlineVariant:       mainPalette.outlineVariant
        property color error:                mainPalette.error
        property color onError:              mainPalette.onError
        property color background:           mainPalette.background
        property color onBackground:         mainPalette.onBackground
    }

    // ── Watcher: recargar cuando cambie scheme.json ───────────
    FileView {
        id: schemeFile
        path: Qt.resolvedUrl(
            "file://" + StandardPaths.writableLocation(StandardPaths.HomeLocation) +
            "/.local/state/dark-impulse/scheme.json")
        onTextChanged: root._loadScheme(text, false)
    }

    // ── Parsear y aplicar esquema ─────────────────────────────
    function _applyToPalette(target, colours) {
        var map = {
            "primary":              "primary",
            "onPrimary":            "onPrimary",
            "primaryContainer":     "primaryContainer",
            "onPrimaryContainer":   "onPrimaryContainer",
            "secondary":            "secondary",
            "onSecondary":          "onSecondary",
            "secondaryContainer":   "secondaryContainer",
            "tertiary":             "tertiary",
            "onTertiary":           "onTertiary",
            "surface":              "surface",
            "onSurface":            "onSurface",
            "surfaceVariant":       "surfaceVariant",
            "onSurfaceVariant":     "onSurfaceVariant",
            "surfaceContainer":     "surfaceContainer",
            "surfaceContainerHigh": "surfaceContainerHigh",
            "surfaceContainerLow":  "surfaceContainerLow",
            "outline":              "outline",
            "outlineVariant":       "outlineVariant",
            "error":                "error",
            "onError":              "onError",
            "background":           "background",
            "onBackground":         "onBackground"
        }
        for (var key in map) {
            if (colours[key]) {
                var hex = colours[key].startsWith("#")
                         ? colours[key]
                         : "#" + colours[key]
                target[map[key]] = hex
            }
        }
    }

    function _loadScheme(text, isPreview) {
        try {
            var data = JSON.parse(text.trim())
            var colours = data.colours || data
            if (!isPreview) {
                root.schemeName = data.name || "dynamic"
                root.schemeMode = data.mode || "dark"
                root._applyToPalette(mainPalette, colours)
            } else {
                root._applyToPalette(previewPalette, colours)
                root.showPreview = true
            }
        } catch(e) {}
    }

    function loadPreview(jsonText) {
        _loadScheme(jsonText, true)
    }

    function stopPreview() {
        root.showPreview = false
    }

    Component.onCompleted: {
        // Intentar leer scheme.json al arrancar
        schemeFile.reload()
    }
}
