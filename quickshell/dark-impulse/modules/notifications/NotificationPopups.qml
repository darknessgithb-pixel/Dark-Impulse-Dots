// NotificationPopups.qml — Notificaciones nativas
import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../common"

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData

        anchors.top:   true
        anchors.right: true
        margins.top:   12
        margins.right: 16

        implicitWidth:  360
        implicitHeight: notifColumn.implicitHeight + 8
        color:          "transparent"
        WlrLayershell.layer:         WlrLayer.Overlay
        WlrLayershell.exclusionZone: 0

        NotificationServer {
            id: notifServer
            keepOnReload: true
        }

        Column {
            id: notifColumn
            anchors.top:   parent.top
            anchors.left:  parent.left
            anchors.right: parent.right
            spacing: 8

            Repeater {
                model: notifServer.trackedNotifications

                delegate: Rectangle {
                    required property Notification modelData
                    property var notif: modelData

                    width:         parent.width
                    implicitHeight: notifContent.implicitHeight + 20
                    color:         Theme.dashBg
                    radius:        14
                    border.color:  {
                        switch(notif.urgency) {
                            case NotificationUrgency.Critical: return Theme.red
                            case NotificationUrgency.Normal:   return Theme.blue
                            default: return Theme.border
                        }
                    }
                    border.width: 1

                    // Entrada animada
                    opacity: 0.0
                    Component.onCompleted: opAnim.running = true
                    NumberAnimation on opacity {
                        id: opAnim
                        to: 1.0
                        duration: Theme.animNormal
                        easing.type: Easing.OutCubic
                    }

                    RowLayout {
                        id: notifContent
                        anchors {
                            left:  parent.left
                            right: parent.right
                            top:   parent.top
                            margins: 12
                        }
                        spacing: 10

                        // Ícono app
                        Image {
                            visible:       notif.appIcon !== ""
                            source:        notif.appIcon
                            Layout.preferredWidth:  32
                            Layout.preferredHeight: 32
                            Layout.alignment: Qt.AlignTop
                            smooth: true
                            mipmap: true
                        }

                        Column {
                            Layout.fillWidth: true
                            spacing: 3

                            Text {
                                width:  parent.width
                                text:   notif.summary
                                color:  Theme.text
                                font.pixelSize: 13
                                font.weight:    Font.SemiBold
                                font.family:    Theme.fontUi
                                elide: Text.ElideRight
                            }
                            Text {
                                visible: notif.body !== ""
                                width:   parent.width
                                text:    notif.body
                                color:   Theme.subtext
                                font.pixelSize: 12
                                font.family:    Theme.fontUi
                                wrapMode:  Text.WordWrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }

                        // Cerrar
                        Text {
                            text:  "✕"
                            color: Theme.overlay0
                            font.pixelSize: 12
                            Layout.alignment: Qt.AlignTop
                            MouseArea {
                                anchors.fill: parent
                                onClicked:    notif.expire()
                                cursorShape:  Qt.PointingHandCursor
                            }
                        }
                    }

                    // Auto-dismiss
                    Timer {
                        interval: notif.expireTimeout > 0
                                  ? notif.expireTimeout
                                  : (notif.urgency === NotificationUrgency.Critical ? 0 : 6000)
                        running:  interval > 0
                        onTriggered: notif.expire()
                    }
                }
            }
        }
    }
}
