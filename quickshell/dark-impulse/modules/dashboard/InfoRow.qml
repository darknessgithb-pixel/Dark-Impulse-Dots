// InfoRow.qml — Fila de información sistema
import QtQuick
import QtQuick.Layouts
import "../../common"

RowLayout {
    property string icon:      ""
    property string label:     ""
    property string value:     ""
    property color  iconColor: Theme.blue

    spacing: 6
    height:  18

    Text {
        text:           icon
        color:          iconColor
        font.pixelSize: 14
        font.family:    Theme.fontMono
        Layout.preferredWidth: 18
    }
    Text {
        text:           label + ":"
        color:          Theme.overlay1
        font.pixelSize: 10
        font.family:    Theme.fontUi
        Layout.preferredWidth: 22
    }
    Text {
        text:           value
        color:          Theme.text
        font.pixelSize: 10
        font.family:    Theme.fontMono
        elide:          Text.ElideRight
        Layout.fillWidth: true
    }
}
