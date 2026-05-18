// MediaService.qml — MPRIS via Quickshell nativo
pragma Singleton
import Quickshell
import Quickshell.Services.Mpris
import QtQuick

Singleton {
    id: root

    property string title:      ""
    property string artist:     ""
    property string playerName: ""
    property bool   playing:    false
    property bool   hasPlayer:  false
    property string icon:       "󰎆"
    property string statusIcon: "󰐊"

    // Jugador activo (el primero que esté reproduciendo, o el primero disponible)
    readonly property var player: {
        var players = MprisController.players.values
        if (players.length === 0) return null
        for (var i = 0; i < players.length; i++) {
            if (players[i].playbackState === MprisPlaybackState.Playing)
                return players[i]
        }
        return players[0]
    }

    function playPause() { if (player) player.togglePlaying() }
    function next()      { if (player) player.next() }
    function previous()  { if (player) player.previous() }

    function _updateIcon(name) {
        var n = (name || "").toLowerCase()
        if (n.includes("spotify"))  return "󰓇"
        if (n.includes("firefox"))  return "󰈹"
        if (n.includes("chromium")) return "󰊯"
        if (n.includes("vlc"))      return "󰕼"
        if (n.includes("mpv"))      return "󰃽"
        return "󰎆"
    }

    // Reaccionar a cambios del jugador activo
    Connections {
        target: root.player ?? null
        function onTrackTitleChanged() { root._refresh() }
        function onTrackArtistsChanged() { root._refresh() }
        function onPlaybackStateChanged() { root._refresh() }
    }

    Connections {
        target: MprisController
        function onPlayersChanged() { root._refresh() }
    }

    function _refresh() {
        var p = root.player
        if (!p) {
            root.hasPlayer  = false
            root.title      = ""
            root.artist     = ""
            root.playerName = ""
            root.playing    = false
            root.icon       = "󰎆"
            root.statusIcon = "󰐊"
            return
        }
        root.hasPlayer  = true
        root.title      = p.trackTitle  || ""
        root.artist     = (p.trackArtists && p.trackArtists.length > 0)
                          ? p.trackArtists[0] : ""
        root.playerName = p.identity    || ""
        root.playing    = p.playbackState === MprisPlaybackState.Playing
        root.icon       = root._updateIcon(root.playerName)
        root.statusIcon = root.playing ? "󰏤" : "󰐊"
    }

    Component.onCompleted: root._refresh()
}
