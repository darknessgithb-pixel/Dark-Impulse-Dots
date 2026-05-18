// DashTabDashboard.qml — Pestaña: información general
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../../common"
import "../../services"

Item {
    id: root

    // Info del sistema via proceso
    property string hostname:  "arch"
    property string wm:        "Hyprland"
    property string uptime:    "..."
    property string weather:   "..."
    property string weatherIcon: "󰖐"
    property int    temp:      0

    Process {
        id: infoProc
        command: ["bash", "-c", `
            echo "HOST:$(hostname)"
            echo "UP:$(uptime -p | sed 's/up //')"
            # Intentar wttr.in para el clima (requiere internet)
            w=$(curl -sf 'wttr.in/?format=%c+%t' 2>/dev/null | head -1)
            [ -n "$w" ] && echo "WTR:$w" || echo "WTR:󰖐 --°C"
        `]
        running: true
        stdout: SplitParser {
            onRead: (line) => {
                if (line.startsWith("HOST:")) root.hostname = line.substring(5)
                else if (line.startsWith("UP:"))   root.uptime   = line.substring(3)
                else if (line.startsWith("WTR:"))  root.weather  = line.substring(4)
            }
        }
    }

    // Refrescar uptime cada 60s
    Timer {
        interval: 60000; running: true; repeat: true
        onTriggered: infoProc.running = true
    }

    RowLayout {
        anchors.fill: parent
        spacing: 16

        // ── Columna izquierda: hora grande + info sistema ─────
        ColumnLayout {
            Layout.preferredWidth: 160
            Layout.fillHeight:     true
            spacing: 10

            // Hora grande
            Column {
                spacing: 2
                Text {
                    text:           ClockService.timeShort
                    color:          Theme.mauve
                    font.pixelSize: 42
                    font.weight:    Font.Bold
                    font.family:    Theme.fontUi
                    lineHeight:     1.0
                }
                Text {
                    text:           ClockService.dateLong
                    color:          Theme.subtext
                    font.pixelSize: 10
                    font.family:    Theme.fontUi
                    wrapMode:       Text.WordWrap
                    width:          160
                }
            }

            // Separador
            Rectangle { width: 120; height: 1; color: Theme.surface1 }

            // Info sistema
            Column {
                spacing: 6

                InfoRow { icon: "󰣇"; label: "OS";   value: "Arch Linux";     iconColor: Theme.blue   }
                InfoRow { icon: "󱄅"; label: "WM";   value: "Hyprland";       iconColor: Theme.mauve  }
                InfoRow { icon: "󰔛"; label: "Up";   value: root.uptime;      iconColor: Theme.green  }
                InfoRow { icon: "󰖐"; label: "Met";  value: root.weather;     iconColor: Theme.sky    }
            }

            Item { Layout.fillHeight: true }
        }

        // ── Separador vertical ────────────────────────────────
        Rectangle {
            width: 1; Layout.fillHeight: true
            color: Theme.surface1
            opacity: 0.6
        }

        // ── Columna central: calendario ───────────────────────
        CalendarWidget {
            Layout.fillWidth:  true
            Layout.fillHeight: true
        }

        // ── Separador vertical ────────────────────────────────
        Rectangle {
            width: 1; Layout.fillHeight: true
            color: Theme.surface1
            opacity: 0.6
        }

        // ── Columna derecha: música compacta ──────────────────
        ColumnLayout {
            Layout.preferredWidth: 130
            Layout.fillHeight:     true
            spacing: 8

            // Mini carátula animada
            Item {
                Layout.alignment: Qt.AlignHCenter
                width: 72; height: 72

                Rectangle {
                    anchors.fill: parent
                    radius:       36
                    color:        Theme.surface0
                    border.color: Qt.rgba(Theme.mauve.r, Theme.mauve.g, Theme.mauve.b, 0.4)
                    border.width: 2

                    // Anillo giratorio
                    Rectangle {
                        anchors.centerIn: parent
                        width: 72; height: 72
                        radius: 36
                        color: "transparent"
                        border.color: Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.3)
                        border.width: 2

                        NumberAnimation on rotation {
                            from: 0; to: 360
                            duration: 6000
                            loops: Animation.Infinite
                            running: MediaService.playing
                        }
                    }

                    // Icono centro
                    Text {
                        anchors.centerIn: parent
                        text:           MediaService.hasPlayer ? MediaService.icon : "󰎆"
                        font.pixelSize: 26
                        font.family:    Theme.fontMono
                        color:          Theme.mauve

                        // Pulso al cambiar canción
                        SequentialAnimation on scale {
                            running: MediaService.playing
                            loops:   Animation.Infinite
                            NumberAnimation { to: 1.08; duration: 800; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1.0;  duration: 800; easing.type: Easing.InOutSine }
                        }
                    }
                }
            }

            // Título y artista
            Text {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                text:           MediaService.hasPlayer
                                ? MediaService.title.substring(0, 18) + (MediaService.title.length > 18 ? "…" : "")
                                : "Sin música"
                color:          Theme.green
                font.pixelSize: 11
                font.weight:    Font.SemiBold
                font.family:    Theme.fontUi
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.NoWrap
            }
            Text {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                visible:        MediaService.artist !== ""
                text:           MediaService.artist.substring(0, 18)
                color:          Theme.subtext
                font.pixelSize: 10
                font.family:    Theme.fontUi
                horizontalAlignment: Text.AlignHCenter
            }

            // Controles compactos
            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8

                Repeater {
                    model: [
                        { icon: "󰒮", action: "prev" },
                        { icon: MediaService.playing ? "󰏤" : "󰐊", action: "play" },
                        { icon: "󰒭", action: "next" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        width: 28; height: 28
                        radius: 14
                        color: maHov.containsMouse
                               ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.2)
                               : Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.5)
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        Text {
                            anchors.centerIn: parent
                            text:           modelData.icon
                            font.pixelSize: 14
                            font.family:    Theme.fontMono
                            color:          Theme.text
                        }
                        MouseArea {
                            id: maHov
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape:  Qt.PointingHandCursor
                            onClicked: {
                                if (modelData.action === "prev") MediaService.previous()
                                else if (modelData.action === "play") MediaService.playPause()
                                else MediaService.next()
                            }
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
