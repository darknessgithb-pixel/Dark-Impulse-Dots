// GameModeWidget.qml — OPTIMIZADO: FileWatcher en vez de proceso bash
import Quickshell
import Quickshell.Io
import QtQuick
import "../common"

Rectangle {
    id: root
    property bool gameModeActive: false

    visible:        gameModeActive
    color:          Qt.rgba(Theme.yellow.r, Theme.yellow.g, Theme.yellow.b, 0.12)
    radius:         Theme.moduleRadius
    implicitWidth:  gtxt.implicitWidth + 20
    implicitHeight: Theme.barHeight - 8

    Text {
        id: gtxt
        anchors.centerIn: parent
        text:           "󰊗 GAME"
        color:          Theme.yellow
        font.pixelSize: Theme.fontSize
        font.family:    Theme.fontUi
        font.weight:    Font.Bold
    }

    // FileWatcher: reacciona al crear/borrar el archivo flag
    // sin lanzar ningún proceso bash
    FileView {
        id: flagFile
        path:         "/tmp/dark-impulse-gamemode"
        // onPathChanged se dispara cuando el archivo aparece o desaparece
        onPathChanged: root.gameModeActive = flagFile.fileExists
    }

    Component.onCompleted: {
        root.gameModeActive = flagFile.fileExists
    }
}
