// BrightnessSlider.qml — Control de brillo via brightnessctl
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../common"

RowLayout {
    spacing: 10

    property int brightness: 80

    function setBrightness(v) {
        var clamped = Math.max(5, Math.min(100, v))
        brightness = clamped
        brightnessProc.command = [
            "brightnessctl", "set", clamped + "%"
        ]
        brightnessProc.running = true
    }

    function increase() { setBrightness(brightness + 5) }
    function decrease() { setBrightness(brightness - 5) }

    Process {
        id: getProc
        command: ["bash", "-c",
            "brightnessctl get; brightnessctl max"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.trim().split("\n")
                if (lines.length >= 2) {
                    var cur = parseInt(lines[0])
                    var max = parseInt(lines[1])
                    if (max > 0) parent.parent.brightness = Math.round(cur / max * 100)
                }
            }
        }
    }

    Process {
        id: brightnessProc
        command: []
    }

    Text {
        text:           brightness > 50 ? "󰃠" : brightness > 20 ? "󰃟" : "󰃞"
        color:          Theme.yellow
        font.pixelSize: 18
        font.family:    Theme.fontMono
    }

    Item {
        Layout.fillWidth: true
        height: 20

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left:  parent.left
            anchors.right: parent.right
            height: 5; radius: 3
            color:  Theme.surface1

            Rectangle {
                width:  parent.width * (brightness / 100)
                height: parent.height; radius: parent.radius
                color:  Theme.yellow
                Behavior on width { NumberAnimation { duration: 80 } }
            }

            Rectangle {
                x:      parent.width * (brightness / 100) - 8
                anchors.verticalCenter: parent.verticalCenter
                width: 16; height: 16; radius: 8
                color: Theme.yellow
                Behavior on x { NumberAnimation { duration: 80 } }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: (e) => {
                    parent.parent.parent.setBrightness(Math.round((e.x / width) * 100))
                }
                onWheel: (e) => {
                    if (e.angleDelta.y > 0) parent.parent.parent.increase()
                    else parent.parent.parent.decrease()
                }
                cursorShape: Qt.SizeHorCursor
            }
        }
    }

    Text {
        text:           brightness + "%"
        color:          Theme.yellow
        font.pixelSize: 11
        font.family:    Theme.fontMono
        Layout.preferredWidth: 36
    }
}
