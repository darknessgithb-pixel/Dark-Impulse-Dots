// NetworkWidget.qml
import QtQuick
import "../common"
import "../services"

Rectangle {
    color:  hovered ? Qt.rgba(Theme.teal.r, Theme.teal.g, Theme.teal.b, 0.14) : "transparent"
    radius: Theme.moduleRadius
    implicitWidth:  ntxt.implicitWidth + 20
    implicitHeight: Theme.barHeight - 8
    property bool hovered: false
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    Text {
        id: ntxt
        anchors.centerIn: parent
        text:  NetworkService.icon + " " +
               (NetworkService.wifi ? (NetworkService.ssid || "WiFi")
                                    : (NetworkService.ip   || "Ethernet"))
        color: NetworkService.connected ? Theme.teal : Theme.red
        font.pixelSize: Theme.fontSize
        font.family:    Theme.fontUi
        elide: Text.ElideRight
        maximumLineCount: 1
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered:    parent.hovered = true
        onExited:     parent.hovered = false
        onClicked:    Quickshell.exec("nm-connection-editor")
        cursorShape:  Qt.PointingHandCursor
    }
}
