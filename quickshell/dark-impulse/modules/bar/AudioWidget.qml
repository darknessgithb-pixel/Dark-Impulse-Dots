// AudioWidget.qml
import QtQuick
import "../common"
import "../services"

Rectangle {
    color:   hovered ? Qt.rgba(Theme.sky.r, Theme.sky.g, Theme.sky.b, 0.14) : "transparent"
    radius:  Theme.moduleRadius
    implicitWidth:  txt.implicitWidth + 20
    implicitHeight: Theme.barHeight - 8
    property bool hovered: false
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    Text {
        id: txt
        anchors.centerIn: parent
        text:  AudioService.muted
               ? "󰖁 silencio"
               : AudioService.icon + " " + AudioService.volume + "%"
        color: AudioService.muted ? Theme.overlay0 : Theme.sky
        font.pixelSize: Theme.fontSize
        font.family:    Theme.fontUi
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered:    parent.hovered = true
        onExited:     parent.hovered = false
        onClicked:    AudioService.toggleMute()
        onWheel: (event) => {
            if (event.angleDelta.y > 0) AudioService.volUp()
            else AudioService.volDown()
        }
        cursorShape: Qt.PointingHandCursor
    }
}
