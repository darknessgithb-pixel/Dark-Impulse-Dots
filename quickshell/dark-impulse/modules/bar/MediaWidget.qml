// MediaWidget.qml — Música MPRIS en la barra
import QtQuick
import "../common"
import "../services"

Rectangle {
    visible:       MediaService.hasPlayer
    color:         Qt.rgba(Theme.green.r, Theme.green.g, Theme.green.b, hovered ? 0.18 : 0.08)
    radius:        Theme.moduleRadius
    implicitWidth: mediaText.implicitWidth + 20
    implicitHeight: Theme.barHeight - 8
    clip: true

    property bool hovered: false
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    Text {
        id: mediaText
        anchors.centerIn: parent
        text: {
            var icon = MediaService.icon
            var st   = MediaService.statusIcon
            var t    = MediaService.title
            var a    = MediaService.artist
            var label = t.length > 25 ? t.substring(0, 24) + "…" : t
            return icon + " " + st + "  " + (a ? label + " — " + a.substring(0, 15) : label)
        }
        color:          Theme.green
        font.pixelSize: Theme.fontSize
        font.family:    Theme.fontUi
        maximumLineCount: 1
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered:    parent.hovered = true
        onExited:     parent.hovered = false
        onClicked:    MediaService.playPause()
        onWheel: (event) => {
            if (event.angleDelta.y > 0) MediaService.next()
            else MediaService.previous()
        }
        cursorShape: Qt.PointingHandCursor
    }
}
