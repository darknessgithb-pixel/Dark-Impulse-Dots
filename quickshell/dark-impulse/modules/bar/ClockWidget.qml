// ClockWidget.qml — Reloj central
import QtQuick
import QtQuick.Controls
import "../common"
import "../services"

Rectangle {
    property bool showDate: false
    color:   Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.08)
    radius:  Theme.barRadius
    implicitWidth:  clockText.implicitWidth + 36
    implicitHeight: Theme.barHeight - 8

    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    Text {
        id: clockText
        anchors.centerIn: parent
        text:  showDate
               ? "󰸗  " + ClockService.dateShort
               : "󰥔  " + ClockService.timeShort
        color: Theme.text
        font.pixelSize: 14
        font.weight:    Font.SemiBold
        font.family:    Theme.fontUi
        letterSpacing:  0.4
    }

    MouseArea {
        anchors.fill: parent
        onClicked:    parent.showDate = !parent.showDate
        hoverEnabled: true
        onEntered: parent.color = Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.16)
        onExited:  parent.color = Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.08)
        cursorShape: Qt.PointingHandCursor
    }
}
