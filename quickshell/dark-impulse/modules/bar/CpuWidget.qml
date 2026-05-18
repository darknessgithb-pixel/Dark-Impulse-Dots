// CpuWidget.qml
import QtQuick
import "../common"
import "../services"

Rectangle {
    color:  hovered ? Qt.rgba(Theme.peach.r, Theme.peach.g, Theme.peach.b, 0.14) : "transparent"
    radius: Theme.moduleRadius
    implicitWidth:  ctxt.implicitWidth + 20
    implicitHeight: Theme.barHeight - 8
    property bool hovered: false
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    Text {
        id: ctxt
        anchors.centerIn: parent
        text:  "󰻠 " + SystemService.cpuUsage + "%"
        color: SystemService.cpuUsage > 85 ? Theme.red
             : SystemService.cpuUsage > 60 ? Theme.yellow
             : Theme.peach
        font.pixelSize: Theme.fontSize
        font.family:    Theme.fontUi
        Behavior on color { ColorAnimation { duration: Theme.animFast } }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered:    parent.hovered = true
        onExited:     parent.hovered = false
        onClicked:    Quickshell.exec("kitty --title=btop btop")
        cursorShape:  Qt.PointingHandCursor
    }
}
