// WallpaperPickerState.qml — Estado global del selector de wallpapers
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    signal toggleRequested()
    signal nextRequested()
    signal prevRequested()
    signal randomRequested()

    Process {
        id: ipcListener
        command: ["bash", "-c",
            "mkdir -p /tmp/dark-impulse && " +
            "rm -f /tmp/dark-impulse/wallpaper-ipc && " +
            "mkfifo /tmp/dark-impulse/wallpaper-ipc && " +
            "while true; do cat /tmp/dark-impulse/wallpaper-ipc; done"]
        running: true
        stdout: SplitParser {
            onRead: (line) => {
                var cmd = line.trim()
                if      (cmd === "toggle") root.toggleRequested()
                else if (cmd === "next")   root.nextRequested()
                else if (cmd === "prev")   root.prevRequested()
                else if (cmd === "random") root.randomRequested()
            }
        }
    }
}
