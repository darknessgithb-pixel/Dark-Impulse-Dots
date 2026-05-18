// ╔══════════════════════════════════════════════════════════╗
// ║  GlobalStates.qml — Estado global del shell             ║
// ║  Super una vez → abre/cierra overview+buscador          ║
// ║  Mantener Super → muestra números en workspaces         ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    id: root

    // ── Overview + Search ─────────────────────────────────────
    property bool   overviewOpen: false
    property string searchText:   ""

    // Mantener Super → números en workspaces (bindit en hyprland)
    property bool superHeld: false

    function openOverview() {
        overviewOpen = true
        searchText   = ""
    }

    function closeOverview() {
        overviewOpen = false
        searchText   = ""
    }

    function toggleOverview() {
        if (overviewOpen) closeOverview()
        else              openOverview()
    }

    // Llamado desde los keybinds de letras cuando el overview está abierto
    function appendSearch(char) {
        if (!overviewOpen) overviewOpen = true
        searchText += char
    }

    function backspaceSearch() {
        if (searchText.length > 0)
            searchText = searchText.slice(0, -1)
    }

    // ── Panel lateral ─────────────────────────────────────────
    property bool sidePanelOpen: false
    function toggleSidePanel() { sidePanelOpen = !sidePanelOpen }
}
