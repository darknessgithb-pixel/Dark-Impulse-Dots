// ╔══════════════════════════════════════════════════════════╗
// ║  Theme.qml — Puente entre Colours.qml y el resto        ║
// ║  Todos los colores vienen de Colours.qml                ║
// ║  y se actualizan dinámicamente con el wallpaper         ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import QtQuick
import "../services"

QtObject {
    // ── Colores dinámicos desde Colours.qml ───────────────────
    readonly property color blue:     Colours.primary
    readonly property color mauve:    Colours.secondary
    readonly property color green:    Colours.tertiary
    readonly property color red:      Colours.error
    readonly property color lavender: Colours.primaryContainer
    readonly property color teal:     Colours.tertiary
    readonly property color sky:      Colours.primary
    readonly property color peach:    Colours.secondary
    readonly property color yellow:   Colours.secondaryContainer
    readonly property color pink:     Colours.onPrimaryContainer

    // Superficie y texto
    readonly property color base:     Colours.surface
    readonly property color mantle:   Colours.surfaceContainerLow
    readonly property color crust:    Colours.background
    readonly property color surface0: Colours.surfaceContainer
    readonly property color surface1: Colours.surfaceContainerHigh
    readonly property color surface2: Colours.surfaceVariant
    readonly property color overlay0: Colours.outlineVariant
    readonly property color overlay1: Colours.outline
    readonly property color text:     Colours.onSurface
    readonly property color subtext:  Colours.onSurfaceVariant

    // ── Glassmorphism ─────────────────────────────────────────
    readonly property color barBg:       Qt.rgba(
        Colours.surface.r, Colours.surface.g, Colours.surface.b, 0.85)
    readonly property color dashBg:      Qt.rgba(
        Colours.surfaceContainerLow.r,
        Colours.surfaceContainerLow.g,
        Colours.surfaceContainerLow.b, 0.92)
    readonly property color moduleHover: Qt.rgba(
        Colours.primary.r, Colours.primary.g, Colours.primary.b, 0.12)
    readonly property color border:      Qt.rgba(
        Colours.primary.r, Colours.primary.g, Colours.primary.b, 0.15)
    readonly property color wsActive:    Qt.rgba(
        Colours.primary.r, Colours.primary.g, Colours.primary.b, 0.22)

    // ── Tipografía ────────────────────────────────────────────
    readonly property string fontUi:   "Inter"
    readonly property string fontMono: "JetBrainsMono Nerd Font"
    readonly property int    fontSize:  13

    // ── Geometría ─────────────────────────────────────────────
    readonly property int barHeight:    44
    readonly property int barMargin:    8
    readonly property int barRadius:    16
    readonly property int moduleRadius: 10
    readonly property int modulepadH:   10
    readonly property int modulePadV:   4

    // ── Animaciones ───────────────────────────────────────────
    readonly property int animFast:   150
    readonly property int animNormal: 250
    readonly property int animSlow:   350
}
