// ╔══════════════════════════════════════════════════════════╗
// ║  LyricsService.qml — Letras de canciones en tiempo real ║
// ║  Backend: lrclib.net (gratuito, sin API key)            ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // Letra actual
    property string currentLine:  ""
    property string nextLine:     ""
    property bool   hasLyrics:    false
    property bool   loading:      false
    property string errorMsg:     ""

    // Cache: { "artista - titulo": [{time, text}] }
    property var lyricsCache: ({})
    property var currentLyrics: []   // [{time_ms, text}]
    property int lastTrackPos:  0

    // Última pista cargada
    property string lastTitle:  ""
    property string lastArtist: ""

    // Actualizar cuando cambia la canción
    Connections {
        target: MediaService
        function onTitleChanged()  { root._checkTrack() }
        function onArtistChanged() { root._checkTrack() }
    }

    function _checkTrack() {
        var title  = MediaService.title
        var artist = MediaService.artist
        if (!title || (title === root.lastTitle && artist === root.lastArtist)) return
        root.lastTitle  = title
        root.lastArtist = artist
        root.currentLine = ""
        root.nextLine    = ""
        root.hasLyrics   = false
        root.currentLyrics = []

        var key = artist + " - " + title
        if (root.lyricsCache[key]) {
            root.currentLyrics = root.lyricsCache[key]
            root.hasLyrics = root.currentLyrics.length > 0
        } else {
            root._fetchLyrics(title, artist)
        }
    }

    function _fetchLyrics(title, artist) {
        root.loading = true
        root.errorMsg = ""
        var url = "https://lrclib.net/api/get?track_name=" +
                  encodeURIComponent(title) +
                  "&artist_name=" + encodeURIComponent(artist)
        fetchProc.command = ["bash", "-c",
            "curl -sf --max-time 5 " + JSON.stringify(url) + " 2>/dev/null"]
        fetchProc.running = true
    }

    Process {
        id: fetchProc
        command: []
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false
                try {
                    var data = JSON.parse(text.trim())
                    var lrc  = data.syncedLyrics || data.plainLyrics || ""
                    if (!lrc) {
                        root.hasLyrics = false
                        return
                    }
                    var parsed = root._parseLRC(lrc)
                    var key = root.lastArtist + " - " + root.lastTitle
                    root.lyricsCache[key] = parsed
                    root.currentLyrics = parsed
                    root.hasLyrics = parsed.length > 0
                } catch(e) {
                    root.hasLyrics = false
                }
            }
        }
    }

    // Parsear formato LRC [mm:ss.xx] texto
    function _parseLRC(lrc) {
        var lines  = lrc.split("\n")
        var result = []
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim()
            var match = line.match(/^\[(\d+):(\d+)\.(\d+)\](.*)$/)
            if (match) {
                var ms = parseInt(match[1]) * 60000 +
                         parseInt(match[2]) * 1000 +
                         parseInt(match[3]) * 10
                result.push({ time_ms: ms, text: match[4].trim() })
            }
        }
        return result.sort((a, b) => a.time_ms - b.time_ms)
    }

    // Actualizar línea actual según la posición del reproductor
    Timer {
        interval: 500
        running:  root.hasLyrics && MediaService.playing
        repeat:   true
        onTriggered: root._updateLine()
    }

    function _updateLine() {
        if (!root.currentLyrics.length) return

        // Obtener posición actual via playerctl
        posProc.running = true
    }

    Process {
        id: posProc
        command: ["bash", "-c",
            "playerctl position 2>/dev/null | awk '{printf \"%.0f\", $1*1000}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                var pos = parseInt(text.trim()) || 0
                var lyrics = root.currentLyrics

                // Encontrar la línea actual
                var current = ""
                var next    = ""
                for (var i = 0; i < lyrics.length; i++) {
                    if (lyrics[i].time_ms <= pos) {
                        current = lyrics[i].text
                        next    = i + 1 < lyrics.length ? lyrics[i + 1].text : ""
                    } else {
                        break
                    }
                }
                root.currentLine = current
                root.nextLine    = next
            }
        }
    }
}
