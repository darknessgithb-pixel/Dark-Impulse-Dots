// ╔══════════════════════════════════════════════════════════╗
// ║  Overview.qml — Overview completo                       ║
// ║  Ventanas reales · Drag entre workspaces · Búsqueda     ║
// ╚══════════════════════════════════════════════════════════╝
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../common"
import "../services"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: overview
        required property var modelData
        screen: modelData

        anchors.top:    true
        anchors.left:   true
        anchors.right:  true
        anchors.bottom: true

        color:   "transparent"
        visible: GlobalStates.overviewOpen
        WlrLayershell.layer:         WlrLayer.Overlay
        WlrLayershell.exclusionZone: 0
        WlrLayershell.keyboardFocus: GlobalStates.overviewOpen
                                     ? WlrKeyboardFocus.Exclusive
                                     : WlrKeyboardFocus.None

        property var clients: []

        function refreshClients() { clientsProc.running = true }

        Process {
            id: clientsProc
            command: ["hyprctl", "clients", "-j"]
            stdout: StdioCollector {
                onStreamFinished: {
                    try { overview.clients = JSON.parse(text.trim()) || [] }
                    catch(e) { overview.clients = [] }
                }
            }
        }

        Connections {
            target: GlobalStates
            function onOverviewOpenChanged() {
                if (GlobalStates.overviewOpen) overview.refreshClients()
            }
        }

        Rectangle {
            anchors.fill: parent
            color:   Qt.rgba(0, 0, 0, 0.62)
            opacity: GlobalStates.overviewOpen ? 1.0 : 0.0
            Behavior on opacity {
                NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
            }

            focus: GlobalStates.overviewOpen
            Keys.onEscapePressed:    GlobalStates.closeOverview()
            Keys.onReturnPressed:    { if (GlobalStates.searchText.length > 0) overview.launchFirst() }
            Keys.onBackspacePressed: GlobalStates.backspaceSearch()
            Keys.onPressed: (e) => {
                if (e.text && e.text.length === 1 && e.text >= ' ') {
                    GlobalStates.appendSearch(e.text)
                    e.accepted = true
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: GlobalStates.closeOverview()
            }

            ColumnLayout {
                anchors.fill:         parent
                anchors.topMargin:    24
                anchors.bottomMargin: 80
                anchors.leftMargin:   32
                anchors.rightMargin:  32
                spacing: 18

                // ── Barra de búsqueda ─────────────────────────
                Rectangle {
                    Layout.alignment:      Qt.AlignHCenter
                    Layout.preferredWidth: Math.min(580, parent.width * 0.5)
                    height: 52
                    radius: 26
                    color:  Qt.rgba(Theme.base.r, Theme.base.g, Theme.base.b, 0.95)
                    border.color: GlobalStates.searchText.length > 0
                                  ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.7)
                                  : Theme.border
                    border.width: 1
                    Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                    RowLayout {
                        anchors.fill:    parent
                        anchors.margins: 16
                        spacing: 12

                        Text {
                            text:           GlobalStates.searchText.length > 0 ? "󰍉" : "󱇤"
                            color:          GlobalStates.searchText.length > 0 ? Theme.blue : Theme.overlay0
                            font.pixelSize: 20; font.family: Theme.fontMono
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        }

                        Text {
                            Layout.fillWidth: true
                            text:  GlobalStates.searchText.length > 0
                                   ? GlobalStates.searchText
                                   : "Buscar apps, calcular o ejecutar..."
                            color: GlobalStates.searchText.length > 0 ? Theme.text : Theme.overlay0
                            font.pixelSize: 16; font.family: Theme.fontUi
                            elide: Text.ElideRight
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        }

                        Rectangle {
                            visible: GlobalStates.overviewOpen
                            width: 2; height: 22; radius: 1; color: Theme.blue
                            SequentialAnimation on opacity {
                                running: GlobalStates.overviewOpen; loops: Animation.Infinite
                                NumberAnimation { to: 0; duration: 500 }
                                NumberAnimation { to: 1; duration: 500 }
                            }
                        }

                        Rectangle {
                            visible: GlobalStates.searchText.length > 0
                            width: 22; height: 22; radius: 11
                            color: clrMa.containsMouse
                                   ? Qt.rgba(Theme.red.r, Theme.red.g, Theme.red.b, 0.2)
                                   : Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.5)
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                            Text { anchors.centerIn: parent; text: "✕"; color: Theme.subtext; font.pixelSize: 10 }
                            MouseArea {
                                id: clrMa; anchors.fill: parent; hoverEnabled: true
                                onClicked: GlobalStates.clearSearch(); cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }
                }

                // ── Resultados búsqueda ───────────────────────
                SearchResults {
                    Layout.alignment:      Qt.AlignHCenter
                    Layout.preferredWidth: Math.min(580, parent.width * 0.5)
                    visible: GlobalStates.searchText.length > 0
                }

                // ── Grid 5×2 de workspaces ────────────────────
                GridLayout {
                    Layout.fillWidth:  true
                    Layout.fillHeight: true
                    visible: GlobalStates.searchText.length === 0
                    columns: 5
                    rowSpacing:    10
                    columnSpacing: 10

                    Repeater {
                        model: 10
                        delegate: WorkspaceCard {
                            required property int index
                            wsId:       index + 1
                            wsClients:  overview.clients.filter(c => c.workspace && c.workspace.id === (index + 1))
                            Layout.fillWidth:  true
                            Layout.fillHeight: true
                            onMoveWindow: (addr, toWs) => {
                                moveProc.command = ["hyprctl","dispatch",
                                    "movetoworkspacesilent", toWs + ",address:" + addr]
                                moveProc.running = true
                                Qt.callLater(() => overview.refreshClients())
                            }
                        }
                    }
                }
            }
        }

        function launchFirst() {
            Quickshell.exec("hyprctl dispatch exec " + GlobalStates.searchText)
            GlobalStates.closeOverview()
        }

        Process { id: moveProc; command: [] }
    }
}
