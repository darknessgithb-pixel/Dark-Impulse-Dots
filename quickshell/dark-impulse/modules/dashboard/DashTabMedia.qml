// DashTabMedia.qml — Reproductor completo con lyrics + CAVA + beat
import QtQuick
import QtQuick.Layouts
import "../../common"
import "../../services"

Item {
    RowLayout {
        anchors.fill: parent
        spacing: 16

        // ── Disco giratorio con beat ──────────────────────────
        Item {
            Layout.preferredWidth:  160
            Layout.preferredHeight: 160
            Layout.alignment: Qt.AlignVCenter

            // Anillo exterior — pulso en beat
            Rectangle {
                anchors.centerIn: parent
                property real sz: BeatService.onBeat
                                  ? 160 + BeatService.beatIntensity * 20
                                  : 160
                width: sz; height: sz; radius: sz / 2
                color: "transparent"
                border.color: Qt.rgba(Theme.mauve.r, Theme.mauve.g, Theme.mauve.b,
                                      BeatService.onBeat ? 0.35 : 0.12)
                border.width: BeatService.onBeat ? 2 : 1
                Behavior on sz           { NumberAnimation { duration: 100 } }
                Behavior on border.color { ColorAnimation  { duration: 100 } }

                NumberAnimation on rotation {
                    from: 0; to: 360; duration: 18000
                    loops: Animation.Infinite; running: MediaService.playing
                }
            }

            // Anillo medio
            Rectangle {
                anchors.centerIn: parent
                width: 140; height: 140; radius: 70
                color: "transparent"
                border.color: Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.22)
                border.width: 2
                NumberAnimation on rotation {
                    from: 0; to: 360; duration: 7000
                    loops: Animation.Infinite; running: MediaService.playing
                }
            }

            // Disco principal
            Rectangle {
                id: disc
                anchors.centerIn: parent
                width: 120; height: 120; radius: 60
                color: Theme.surface0
                border.color: Qt.rgba(Theme.mauve.r, Theme.mauve.g, Theme.mauve.b,
                                      BeatService.onBeat ? 0.8 : 0.45)
                border.width: BeatService.onBeat ? 3 : 2
                Behavior on border.color { ColorAnimation { duration: 100 } }
                Behavior on border.width { NumberAnimation { duration: 80 } }

                // Surcos
                Repeater {
                    model: 5
                    delegate: Rectangle {
                        required property int index
                        anchors.centerIn: parent
                        property int s: 28 + index * 14
                        width: s; height: s; radius: s/2
                        color: "transparent"
                        border.color: Qt.rgba(1,1,1, 0.035 - index * 0.005)
                        border.width: 1
                    }
                }

                // Icono con pulso beat
                Text {
                    anchors.centerIn: parent
                    text:           MediaService.hasPlayer ? MediaService.icon : "󰎆"
                    font.pixelSize: 28; font.family: Theme.fontMono
                    color:          BeatService.onBeat ? Theme.blue : Theme.mauve
                    Behavior on color { ColorAnimation { duration: 80 } }

                    scale: BeatService.onBeat ? 1.0 + BeatService.beatIntensity * 0.2 : 1.0
                    Behavior on scale { NumberAnimation { duration: 80 } }
                }

                // Agujero
                Rectangle {
                    anchors.centerIn: parent
                    width: 14; height: 14; radius: 7
                    color: Theme.mantle
                    border.color: Qt.rgba(Theme.mauve.r, Theme.mauve.g, Theme.mauve.b, 0.5)
                    border.width: 1
                }

                NumberAnimation on rotation {
                    from: 0; to: 360; duration: 4500
                    loops: Animation.Infinite; running: MediaService.playing
                }
            }
        }

        // ── Info + CAVA + Lyrics ──────────────────────────────
        ColumnLayout {
            Layout.fillWidth:  true
            Layout.fillHeight: true
            spacing: 8

            Item { Layout.fillHeight: true }

            // Reproductor
            Text {
                text:           (MediaService.playerName || "").toUpperCase()
                color:          Theme.overlay0
                font.pixelSize: 9; font.family: Theme.fontUi; letterSpacing: 1.5
            }

            // Título con fade en cambio
            Text {
                id: titleTxt
                Layout.fillWidth: true
                text:           MediaService.hasPlayer ? MediaService.title : "Sin música..."
                color:          Theme.text
                font.pixelSize: 17; font.weight: Font.Bold; font.family: Theme.fontUi
                elide:          Text.ElideRight
            }

            // Artista
            Text {
                Layout.fillWidth: true
                visible: MediaService.artist !== ""
                text:    MediaService.artist
                color:   Theme.subtext
                font.pixelSize: 12; font.family: Theme.fontUi; elide: Text.ElideRight
            }

            // ── CAVA Visualizer grande ────────────────────────
            Item {
                Layout.fillWidth: true
                height: 40
                visible: CavaService.bars.length > 0

                Row {
                    anchors.centerIn: parent
                    spacing: 3

                    Repeater {
                        model: Math.min(CavaService.bars.length, 24)
                        delegate: Rectangle {
                            required property int index
                            property real val: CavaService.bars[index] || 0.0
                            width:  4
                            height: Math.max(3, val * 36)
                            radius: 2
                            anchors.bottom: parent?.bottom
                            color: BeatService.onBeat
                                   ? Qt.rgba(Theme.mauve.r, Theme.mauve.g, Theme.mauve.b,
                                             0.5 + val * 0.5)
                                   : Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b,
                                             0.3 + val * 0.6)
                            Behavior on height { NumberAnimation { duration: 50 } }
                            Behavior on color  { ColorAnimation  { duration: 80 } }
                        }
                    }
                }
            }

            // ── Lyrics ────────────────────────────────────────
            Column {
                Layout.fillWidth: true
                spacing: 3
                visible: LyricsService.hasLyrics

                // Línea actual
                Text {
                    width: parent.width
                    text:  LyricsService.currentLine || ""
                    color: Theme.text
                    font.pixelSize: 13; font.weight: Font.SemiBold; font.family: Theme.fontUi
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    Behavior on text {
                        SequentialAnimation {
                            NumberAnimation { target: currentLyricTxt; property: "opacity"; to: 0; duration: 100 }
                            PropertyAction  {}
                            NumberAnimation { target: currentLyricTxt; property: "opacity"; to: 1; duration: 200 }
                        }
                    }
                    id: currentLyricTxt
                }

                // Siguiente línea (gris, anticipación)
                Text {
                    width: parent.width
                    text:  LyricsService.nextLine || ""
                    color: Theme.overlay0
                    font.pixelSize: 11; font.family: Theme.fontUi
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                }
            }

            // Sin lyrics — barra de progreso
            Item {
                Layout.fillWidth: true
                height: 20
                visible: !LyricsService.hasLyrics

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left; anchors.right: parent.right
                    height: 4; radius: 2; color: Theme.surface1

                    Rectangle {
                        height: parent.height; radius: parent.radius
                        width:  MediaService.playing ? parent.width * 0.45 : 0
                        color:  Theme.mauve
                        Behavior on width { NumberAnimation { duration: 1000; easing.type: Easing.Linear } }
                    }

                    Rectangle {
                        x: parent.width * 0.45 - 5; anchors.verticalCenter: parent.verticalCenter
                        width: 10; height: 10; radius: 5; color: Theme.mauve
                        visible: MediaService.playing
                        SequentialAnimation on scale {
                            running: MediaService.playing; loops: Animation.Infinite
                            NumberAnimation { to: 1.3; duration: 500 }
                            NumberAnimation { to: 1.0; duration: 500 }
                        }
                    }
                }
            }

            // Controles
            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10

                Repeater {
                    model: [
                        { icon: "󰒮", size: 18, action: "prev", color: Theme.subtext },
                        { icon: MediaService.playing ? "󰏤" : "󰐊", size: 26, action: "play", color: Theme.mauve },
                        { icon: "󰒭", size: 18, action: "next", color: Theme.subtext }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        property bool hov: ctrlMa.containsMouse
                        width: modelData.size + 16; height: width; radius: width/2
                        color: hov ? Qt.rgba(Theme.mauve.r, Theme.mauve.g, Theme.mauve.b, 0.22)
                                   : modelData.action === "play"
                                     ? Qt.rgba(Theme.mauve.r, Theme.mauve.g, Theme.mauve.b, 0.12)
                                     : "transparent"
                        border.color: modelData.action === "play" ? Theme.mauve : "transparent"
                        border.width: modelData.action === "play" ? 1 : 0
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text {
                            anchors.centerIn: parent
                            text:           modelData.icon
                            font.pixelSize: modelData.size; font.family: Theme.fontMono
                            color:          modelData.color
                        }
                        MouseArea {
                            id: ctrlMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if      (modelData.action === "prev") MediaService.previous()
                                else if (modelData.action === "play") MediaService.playPause()
                                else                                  MediaService.next()
                            }
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
