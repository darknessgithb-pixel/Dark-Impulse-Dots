// WorkspaceCard.qml — Tarjeta de workspace con ventanas reales
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "../../common"
import "../../services"

Rectangle {
    id: card

    property int  wsId:      1
    property var  wsClients: []
    property bool isActive:  Hyprland.focusedWorkspace?.id === wsId
    property bool isDragTarget: false

    signal moveWindow(string addr, int toWs)

    radius: 12
    color:  isDragTarget
            ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.25)
            : isActive
              ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.15)
              : cardMa.containsMouse
                ? Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.7)
                : Qt.rgba(Theme.surface0.r, Theme.surface0.g, Theme.surface0.b, 0.5)

    border.color: isDragTarget ? Theme.blue
                : isActive     ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.5)
                :                Qt.rgba(1, 1, 1, 0.07)
    border.width: isDragTarget ? 2 : isActive ? 2 : 1

    Behavior on color        { ColorAnimation { duration: Theme.animFast } }
    Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

    // Animación de entrada
    opacity: 0; scale: 0.88
    Component.onCompleted: entryAnim.running = true
    SequentialAnimation {
        id: entryAnim
        PauseAnimation { duration: (wsId - 1) * 25 }
        ParallelAnimation {
            NumberAnimation { target: card; property: "opacity"; to: 1.0; duration: 180; easing.type: Easing.OutCubic }
            NumberAnimation { target: card; property: "scale";   to: 1.0; duration: 180; easing.type: Easing.OutCubic }
        }
    }

    ColumnLayout {
        anchors.fill:    parent
        anchors.margins: 8
        spacing: 6

        // Header: número + badge activo
        RowLayout {
            Layout.fillWidth: true

            Text {
                text:           wsId
                color:          isActive ? Theme.blue : Theme.subtext
                font.pixelSize: 13
                font.weight:    Font.Bold
                font.family:    Theme.fontUi
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                visible: isActive
                width: 38; height: 16; radius: 8
                color: Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.2)
                border.color: Theme.blue; border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: "activo"; color: Theme.blue
                    font.pixelSize: 8; font.family: Theme.fontUi
                }
            }

            Text {
                visible: wsClients.length > 0
                text:    wsClients.length + " 󰖲"
                color:   Theme.overlay0
                font.pixelSize: 9; font.family: Theme.fontUi
            }
        }

        // Ventanas
        Item {
            Layout.fillWidth:  true
            Layout.fillHeight: true

            // Sin ventanas
            Text {
                anchors.centerIn: parent
                visible: wsClients.length === 0
                text:    wsId <= 9 ? String(wsId) : "10"
                color:   Theme.surface2
                font.pixelSize: 28; font.weight: Font.Bold; font.family: Theme.fontUi
            }

            // Grid de ventanas (máx 6 visibles)
            Grid {
                anchors.fill:  parent
                columns:       wsClients.length <= 2 ? 1 : 2
                spacing:       3
                visible:       wsClients.length > 0

                Repeater {
                    model: Math.min(wsClients.length, 6)
                    delegate: WindowThumbnail {
                        required property int index
                        client:    wsClients[index]
                        maxWidth:  wsClients.length <= 2
                                   ? parent.width
                                   : (parent.width - 3) / 2
                        maxHeight: wsClients.length <= 2
                                   ? (parent.height - 3 * (Math.min(wsClients.length,2) - 1)) / Math.min(wsClients.length, 2)
                                   : (parent.height - 3) / Math.ceil(Math.min(wsClients.length, 6) / 2)

                        onStartDrag: (addr) => {
                            dragLayer.startDrag(addr, wsId)
                        }
                    }
                }

                // Indicador "+N más"
                Rectangle {
                    visible: wsClients.length > 6
                    width:   (parent.width - 3) / 2
                    height:  30; radius: 6
                    color:   Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.5)
                    Text {
                        anchors.centerIn: parent
                        text:    "+" + (wsClients.length - 6) + " más"
                        color:   Theme.overlay0
                        font.pixelSize: 9; font.family: Theme.fontUi
                    }
                }
            }
        }
    }

    // Drop target
    DropArea {
        anchors.fill: parent
        onEntered: (drag) => card.isDragTarget = true
        onExited:  card.isDragTarget = false
        onDropped: (drop) => {
            card.isDragTarget = false
            var addr = drop.getDataAsString("text/plain")
            if (addr) card.moveWindow(addr, card.wsId)
        }
    }

    MouseArea {
        id: cardMa
        anchors.fill: parent
        hoverEnabled: true
        propagateComposedEvents: true
        onClicked: (e) => {
            if (e.accepted) return
            Hyprland.dispatch("workspace " + wsId)
            GlobalStates.closeOverview()
        }
    }
}
