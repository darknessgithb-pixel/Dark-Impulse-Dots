// QuickToggle.qml — Toggle reutilizable estilo Material 3
import QtQuick
import QtQuick.Layouts
import "../common"

Rectangle {
    property string icon:        ""
    property string label:       ""
    property string sublabel:    ""
    property bool   active:      false
    property color  activeColor: Theme.blue
    signal toggled()

    height: 64
    radius: 14
    color:  active
            ? Qt.rgba(activeColor.r, activeColor.g, activeColor.b, 0.18)
            : Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.35)
    border.color: active ? Qt.rgba(activeColor.r, activeColor.g, activeColor.b, 0.4) : "transparent"
    border.width: 1

    Behavior on color        { ColorAnimation  { duration: Theme.animNormal } }
    Behavior on border.color { ColorAnimation  { duration: Theme.animNormal } }

    ColumnLayout {
        anchors {
            left:  parent.left
            right: parent.right
            top:   parent.top
            margins: 10
        }
        spacing: 2

        Text {
            text:           icon
            color:          active ? activeColor : Theme.overlay1
            font.pixelSize: 20
            font.family:    Theme.fontMono
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
        }
        Text {
            text:           label
            color:          active ? Theme.text : Theme.subtext
            font.pixelSize: 11
            font.weight:    Font.SemiBold
            font.family:    Theme.fontUi
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
        }
        Text {
            text:           sublabel
            color:          Theme.overlay0
            font.pixelSize: 9
            font.family:    Theme.fontUi
            elide:          Text.ElideRight
            width:          parent.width
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape:  Qt.PointingHandCursor
        onClicked:    parent.toggled()
    }
}
