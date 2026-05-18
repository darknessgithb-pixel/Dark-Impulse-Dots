// WeatherWidget.qml — Clima en la barra
import Quickshell.Io
import QtQuick
import "../common"

Rectangle {
    property string weatherText: "..."
    property bool   hov: wMa.containsMouse

    color:          hov ? Qt.rgba(Theme.sky.r, Theme.sky.g, Theme.sky.b, 0.12) : "transparent"
    radius:         Theme.moduleRadius
    implicitWidth:  wTxt.implicitWidth + 16
    implicitHeight: Theme.barHeight - 10
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    Text {
        id: wTxt
        anchors.centerIn: parent
        text:           weatherText
        color:          Theme.sky
        font.pixelSize: 12
        font.family:    Theme.fontUi
    }

    // Actualizar cada 15 minutos
    Timer {
        interval: 900000
        running:  true
        repeat:   true
        triggeredOnStart: true
        onTriggered: fetchProc.running = true
    }

    Process {
        id: fetchProc
        command: ["bash", "-c",
            "curl -sf 'wttr.in/?format=%c+%t' 2>/dev/null | head -1 || echo '󰖐 --°'"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var t = text.trim()
                parent.parent.weatherText = t || "󰖐 --°"
            }
        }
    }

    MouseArea {
        id: wMa
        anchors.fill: parent
        hoverEnabled: true
        cursorShape:  Qt.PointingHandCursor
    }
}
