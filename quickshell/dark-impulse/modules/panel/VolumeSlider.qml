// VolumeSlider.qml — Control de volumen con slider
import QtQuick
import QtQuick.Layouts
import "../common"
import "../services"

RowLayout {
    spacing: 10

    Text {
        text:           AudioService.muted ? "󰖁" : AudioService.icon
        color:          AudioService.muted ? Theme.overlay0 : Theme.sky
        font.pixelSize: 18
        font.family:    Theme.fontMono
        MouseArea {
            anchors.fill: parent
            onClicked:    AudioService.toggleMute()
            cursorShape:  Qt.PointingHandCursor
        }
    }

    // Track
    Item {
        Layout.fillWidth: true
        height: 20

        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            anchors.left:  parent.left
            anchors.right: parent.right
            height: 5; radius: 3
            color:  Theme.surface1

            // Fill
            Rectangle {
                width:  Math.min(parent.width * (AudioService.volume / 150), parent.width)
                height: parent.height; radius: parent.radius
                color:  AudioService.muted ? Theme.overlay0 : Theme.sky
                Behavior on width { NumberAnimation { duration: 80 } }
                Behavior on color { ColorAnimation  { duration: Theme.animFast } }
            }

            // Handle
            Rectangle {
                x:      Math.min(parent.width * (AudioService.volume / 150), parent.width) - 8
                anchors.verticalCenter: parent.verticalCenter
                width: 16; height: 16; radius: 8
                color: Theme.sky
                Behavior on x { NumberAnimation { duration: 80 } }

                // Pulso al cambiar
                SequentialAnimation on scale {
                    id: handlePulse; running: false
                    NumberAnimation { to: 1.3; duration: 80 }
                    NumberAnimation { to: 1.0; duration: 80 }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: (e) => {
                    var vol = Math.round((e.x / width) * 150)
                    AudioService.setVolume(vol)
                    handlePulse.running = true
                }
                onWheel: (e) => {
                    if (e.angleDelta.y > 0) AudioService.volUp()
                    else AudioService.volDown()
                }
                cursorShape: Qt.SizeHorCursor
            }
        }
    }

    Text {
        text:           AudioService.volume + "%"
        color:          Theme.sky
        font.pixelSize: 11
        font.family:    Theme.fontMono
        Layout.preferredWidth: 36
    }
}
