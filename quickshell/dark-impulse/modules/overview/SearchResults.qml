// SearchResults.qml — Resultados de búsqueda de apps
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../../common"
import "../../services"

Item {
    id: root
    implicitHeight: col.implicitHeight
    property var results: []

    Connections {
        target: GlobalStates
        function onSearchTextChanged() {
            if (GlobalStates.searchText.length > 0) searchProc.running = true
            else root.results = []
        }
    }

    Process {
        id: searchProc
        command: ["bash", "-c",
            "find /usr/share/applications ~/.local/share/applications -name '*.desktop' 2>/dev/null " +
            "| xargs grep -li " + JSON.stringify(GlobalStates.searchText) + " 2>/dev/null " +
            "| head -6 " +
            "| while read f; do " +
            "  name=$(grep -m1 '^Name=' \"$f\" | cut -d= -f2); " +
            "  icon=$(grep -m1 '^Icon=' \"$f\" | cut -d= -f2); " +
            "  exec=$(grep -m1 '^Exec=' \"$f\" | cut -d= -f2 | sed 's/ %[uUfF]//g'); " +
            "  [ -n \"$name\" ] && echo \"$name|$icon|$exec\"; " +
            "done"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.results = text.trim().split("\n")
                    .filter(l => l.length > 0)
                    .map(l => { var p = l.split("|"); return { name: p[0]||"", icon: p[1]||"", exec: p[2]||"" } })
            }
        }
    }

    Column {
        id: col
        anchors.left:  parent.left
        anchors.right: parent.right
        spacing: 6

        Text {
            visible: root.results.length === 0 && GlobalStates.searchText.length > 0
            width:   parent.width
            horizontalAlignment: Text.AlignHCenter
            text:    "Sin resultados para \"" + GlobalStates.searchText + "\""
            color:   Theme.overlay0
            font.pixelSize: 13; font.family: Theme.fontUi
        }

        Repeater {
            model: root.results
            delegate: Rectangle {
                required property var  modelData
                required property int  index
                width:   parent.width; height: 52; radius: 12
                color:   index === 0
                         ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.15)
                         : rMa.containsMouse
                           ? Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.6)
                           : Qt.rgba(Theme.surface0.r, Theme.surface0.g, Theme.surface0.b, 0.5)
                border.color: index === 0 ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.4) : "transparent"
                border.width: 1
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                opacity: 0
                Component.onCompleted: NumberAnimation { target: parent; property: "opacity"; to: 1; duration: 150 }.running = true

                RowLayout {
                    anchors.fill: parent; anchors.margins: 12; spacing: 12
                    Image {
                        Layout.preferredWidth: 28; Layout.preferredHeight: 28
                        source: modelData.icon.startsWith("/") ? "file://" + modelData.icon : "image://icon/" + modelData.icon
                        smooth: true; mipmap: true; fillMode: Image.PreserveAspectFit
                        Text {
                            anchors.centerIn: parent; visible: parent.status !== Image.Ready
                            text: "󰀻"; color: Theme.overlay0; font.pixelSize: 22; font.family: Theme.fontMono
                        }
                    }
                    Text {
                        Layout.fillWidth: true
                        text:  modelData.name; color: index === 0 ? Theme.blue : Theme.text
                        font.pixelSize: 14; font.weight: index === 0 ? Font.SemiBold : Font.Normal
                        font.family: Theme.fontUi
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    }
                    Rectangle {
                        visible: index === 0
                        width: 52; height: 22; radius: 6
                        color: Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.15)
                        border.color: Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.3); border.width: 1
                        Text { anchors.centerIn: parent; text: "Enter"; color: Theme.blue; font.pixelSize: 9; font.family: Theme.fontUi }
                    }
                }
                MouseArea {
                    id: rMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { Quickshell.exec(modelData.exec); GlobalStates.closeOverview() }
                }
            }
        }
    }
}
