// RamWidget.qml
import QtQuick
import "../common"
import "../services"

Rectangle {
    color:  hovered ? Qt.rgba(Theme.lavender.r, Theme.lavender.g, Theme.lavender.b, 0.14) : "transparent"
    radius: Theme.moduleRadius
    implicitWidth:  rtxt.implicitWidth + 20
    implicitHeight: Theme.barHeight - 8
    property bool hovered: false
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    Text {
        id: rtxt
        anchors.centerIn: parent
        text:  "󰍛 " + SystemService.ramUsage + "%"
        color: SystemService.ramUsage > 85 ? Theme.red
             : SystemService.ramUsage > 65 ? Theme.yellow
             : Theme.lavender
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
