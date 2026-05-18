// BarButton.qml — Botón reutilizable con hover suave
import QtQuick
import QtQuick.Controls
import "../common"

Rectangle {
    id: root

    property string text:      ""
    property color  textColor: Theme.text
    property color  bgColor:   "transparent"
    property real   fontSize:  Theme.fontSize
    signal clicked()

    implicitWidth:  label.implicitWidth + Theme.modulepadH * 2
    implicitHeight: Theme.barHeight - 8
    radius:         Theme.moduleRadius
    color:          hovered ? Qt.rgba(
                        Theme.moduleHover.r,
                        Theme.moduleHover.g,
                        Theme.moduleHover.b, 0.18) : bgColor

    property bool hovered: false

    Behavior on color {
        ColorAnimation { duration: Theme.animFast }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text:             root.text
        color:            root.textColor
        font.pixelSize:   root.fontSize
        font.family:      Theme.fontUi
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered:    root.hovered = true
        onExited:     root.hovered = false
        onClicked:    root.clicked()
        cursorShape:  Qt.PointingHandCursor
    }
}
