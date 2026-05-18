// OsdOverlay.qml — OSD de volumen y brillo
import Quickshell
import QtQuick
import "../common"
import "../services"

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData

        anchors.bottom: true
        anchors.right:  true
        margins.bottom: 80
        margins.right:  24

        implicitWidth:  180
        implicitHeight: 56
        color:          "transparent"
        WlrLayershell.layer:         WlrLayer.Overlay
        WlrLayershell.exclusionZone: 0

        property bool visible_: false
        property string osdIcon:  AudioService.icon
        property int    osdValue: AudioService.volume

        // Mostrar al cambiar volumen
        Connections {
            target: AudioService
            function onVolumeChanged() {
                osdTimer.restart()
                parent.visible_  = true
                parent.osdIcon   = AudioService.muted ? "󰖁" : AudioService.icon
                parent.osdValue  = AudioService.volume
            }
            function onMutedChanged() {
                osdTimer.restart()
                parent.visible_ = true
                parent.osdIcon  = AudioService.muted ? "󰖁" : AudioService.icon
            }
        }

        Timer {
            id: osdTimer
            interval: 1800
            onTriggered: parent.visible_ = false
        }

        Rectangle {
            anchors.fill: parent
            color:        Theme.dashBg
            radius:       14
            border.color: Theme.border
            border.width: 1
            opacity:      parent.visible_ ? 1.0 : 0.0

            Behavior on opacity {
                NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
            }

            Row {
                anchors.centerIn: parent
                spacing: 12

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text:           parent.parent.parent.osdIcon
                    color:          Theme.sky
                    font.pixelSize: 22
                    font.family:    Theme.fontMono
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Text {
                        text:           parent.parent.parent.parent.osdValue + "%"
                        color:          Theme.text
                        font.pixelSize: 14
                        font.weight:    Font.SemiBold
                        font.family:    Theme.fontUi
                    }

                    Rectangle {
                        width:  120
                        height: 4
                        radius: 2
                        color:  Theme.surface1

                        Rectangle {
                            width:  parent.width * Math.min(parent.parent.parent.parent.parent.osdValue / 100, 1.5)
                            height: parent.height
                            radius: parent.radius
                            color:  Theme.sky
                            Behavior on width {
                                NumberAnimation { duration: Theme.animFast }
                            }
                        }
                    }
                }
            }
        }
    }
}
