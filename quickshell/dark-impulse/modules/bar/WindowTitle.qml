// WindowTitle.qml — Título de la ventana activa
import Quickshell.Hyprland
import QtQuick
import "../common"

Text {
    property string rawTitle: Hyprland.focusedToplevel?.title ?? ""
    text: {
        var t = rawTitle
        if (!t) return "󰇄 Escritorio"
        if (t.includes("Firefox"))  return "󰈹 " + t.replace(/ — Mozilla Firefox$/, "")
        if (t.includes("Steam"))    return "󰓓 Steam"
        if (t.includes("Code"))     return "󰨞 " + t
        if (t.includes("kitty"))    return "󰄛 Terminal"
        return t
    }
    elide:          Text.ElideRight
    maximumLineCount: 1
    color:          Theme.subtext
    font.pixelSize: 12
    font.family:    Theme.fontUi
    implicitWidth:  Math.min(implicitWidth, 200)
}
