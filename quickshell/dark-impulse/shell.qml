// ╔══════════════════════════════════════════════════════════╗
// ║  shell.qml — Dark Impulse · Punto de entrada            ║
// ╚══════════════════════════════════════════════════════════╝
import Quickshell
import QtQuick

ShellRoot {
    // ── Barra inferior ────────────────────────────────────────
    Bar {}

    // ── Overview: workspaces + búsqueda ──────────────────────
    Overview {}

    // ── Dashboard superior hover ──────────────────────────────
    Dashboard {}

    // ── Panel lateral derecho ─────────────────────────────────
    SidePanel {}

    // ── Selector de wallpapers con preview en hover ───────────
    WallpaperPicker {}

    // ── OSD: volumen y brillo ─────────────────────────────────
    OsdOverlay {}

    // ── Notificaciones flotantes ──────────────────────────────
    NotificationPopups {}

    // ── Esquinas: scroll para volumen/brillo ──────────────────
    CornerControls {}
}
