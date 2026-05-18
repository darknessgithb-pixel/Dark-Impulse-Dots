// ╔══════════════════════════════════════════════════════════╗
// ║  NetworkService.qml — Red OPTIMIZADA                    ║
// ║  Polling cada 10s (la red no cambia tan rápido)         ║
// ║  Lectura inicial inmediata                              ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property string ssid:      ""
    property string ip:        ""
    property int    signal:    0
    property bool   connected: false
    property bool   wifi:      false
    property string icon:      "󰤭"

    function _updateIcon() {
        if (!root.connected)        { root.icon = "󰤭"; return }
        if (!root.wifi)             { root.icon = "󰈀"; return }
        if (root.signal >= 75)        root.icon = "󰤨"
        else if (root.signal >= 50)   root.icon = "󰤥"
        else if (root.signal >= 25)   root.icon = "󰤢"
        else                          root.icon = "󰤟"
    }

    function _parse(text) {
        var lines = text.trim().split("\n")
        root.connected = false
        root.wifi      = false
        root.ssid      = ""
        root.ip        = ""
        root.signal    = 0

        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim()
            if (line.startsWith("WIFI:")) {
                var parts = line.substring(5).split("|")
                root.wifi      = true
                root.connected = true
                root.ssid      = parts[0] || ""
                root.signal    = parseInt(parts[1]) || 0
            } else if (line.startsWith("IP:")) {
                root.ip        = line.substring(3)
                root.connected = true
            } else if (line === "ETH") {
                root.wifi      = false
                root.connected = true
            }
        }
        root._updateIcon()
    }

    Timer {
        interval: 10000   // 10s — la red no cambia cada segundo
        running:  true
        repeat:   true
        triggeredOnStart: true
        onTriggered: netProc.running = true
    }

    Process {
        id: netProc
        command: ["bash", "-c", """
            # WiFi activo
            wifi=$(nmcli -t -f IN-USE,SSID,SIGNAL dev wifi 2>/dev/null | grep '^\\*' | head -1)
            if [ -n "$wifi" ]; then
                ssid=$(echo "$wifi" | cut -d: -f2)
                sig=$(echo "$wifi"  | cut -d: -f3)
                echo "WIFI:${ssid}|${sig}"
            fi

            # IP del gateway por defecto
            dev=$(ip route 2>/dev/null | awk '/default/{print $5}' | head -1)
            if [ -n "$dev" ]; then
                ip=$(ip -4 addr show "$dev" 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1)
                [ -n "$ip" ] && echo "IP:$ip"
                # Si no es wifi, es ethernet
                [ -z "$wifi" ] && echo "ETH"
            fi
        """]
        stdout: StdioCollector {
            onStreamFinished: root._parse(text)
        }
    }
}
