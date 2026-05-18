// DashTabPerformance.qml — Pestaña: gráficos circulares animados
import QtQuick
import QtQuick.Layouts
import "../../common"
import "../../services"

Item {
    RowLayout {
        anchors.fill:    parent
        spacing:         0

        Repeater {
            model: [
                {
                    label:   "CPU",
                    icon:    "󰻠",
                    value:   SystemService.cpuUsage,
                    temp:    SystemService.cpuTemp,
                    color:   Theme.peach,
                    unit:    "%"
                },
                {
                    label:   "GPU",
                    icon:    "󰢮",
                    value:   SystemService.gpuUsage,
                    temp:    SystemService.gpuTemp,
                    color:   Theme.blue,
                    unit:    "%"
                },
                {
                    label:   "RAM",
                    icon:    "󰍛",
                    value:   SystemService.ramUsage,
                    temp:    0,
                    color:   Theme.lavender,
                    unit:    "%"
                }
            ]

            delegate: Item {
                required property var  modelData
                required property int  index
                Layout.fillWidth:  true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 10

                    // ── Gráfico circular ──────────────────────
                    Item {
                        Layout.alignment: Qt.AlignHCenter
                        width: 120; height: 120

                        // Pista de fondo
                        Canvas {
                            id: trackCanvas
                            anchors.fill: parent
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.beginPath()
                                ctx.arc(width/2, height/2, 48, -Math.PI*0.75, Math.PI*0.75)
                                ctx.strokeStyle = Qt.rgba(
                                    modelData.color.r,
                                    modelData.color.g,
                                    modelData.color.b, 0.12)
                                ctx.lineWidth   = 10
                                ctx.lineCap     = "round"
                                ctx.stroke()
                            }
                            Component.onCompleted: requestPaint()
                        }

                        // Arco de valor — animado
                        Canvas {
                            id: valueCanvas
                            anchors.fill: parent

                            property real displayValue: 0

                            // Animar el valor suavemente
                            Behavior on displayValue {
                                NumberAnimation {
                                    duration: Theme.animSlow
                                    easing.type: Easing.OutCubic
                                }
                            }

                            // Actualizar según el servicio
                            Connections {
                                target: SystemService
                                function onCpuUsageChanged() { if (modelData.label === "CPU") { valueCanvas.displayValue = SystemService.cpuUsage; valueCanvas.requestPaint() } }
                                function onGpuUsageChanged() { if (modelData.label === "GPU") { valueCanvas.displayValue = SystemService.gpuUsage; valueCanvas.requestPaint() } }
                                function onRamUsageChanged() { if (modelData.label === "RAM") { valueCanvas.displayValue = SystemService.ramUsage; valueCanvas.requestPaint() } }
                            }

                            onDisplayValueChanged: requestPaint()

                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)

                                var startAngle = -Math.PI * 0.75
                                var range      = Math.PI * 1.5
                                var endAngle   = startAngle + range * (displayValue / 100)

                                if (displayValue <= 0) return

                                // Arco principal
                                ctx.beginPath()
                                ctx.arc(width/2, height/2, 48, startAngle, endAngle)
                                ctx.strokeStyle = Qt.rgba(
                                    modelData.color.r,
                                    modelData.color.g,
                                    modelData.color.b, 0.9)
                                ctx.lineWidth = 10
                                ctx.lineCap   = "round"
                                ctx.stroke()

                                // Brillo en la punta
                                ctx.beginPath()
                                ctx.arc(width/2, height/2, 48,
                                        endAngle - 0.05, endAngle + 0.05)
                                ctx.strokeStyle = "white"
                                ctx.lineWidth   = 4
                                ctx.globalAlpha = 0.4
                                ctx.stroke()
                                ctx.globalAlpha = 1.0
                            }

                            Component.onCompleted: {
                                if      (modelData.label === "CPU") displayValue = SystemService.cpuUsage
                                else if (modelData.label === "GPU") displayValue = SystemService.gpuUsage
                                else                                displayValue = SystemService.ramUsage
                            }
                        }

                        // Contenido central
                        Column {
                            anchors.centerIn: parent
                            spacing: 2

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text:           modelData.icon
                                font.pixelSize: 18
                                font.family:    Theme.fontMono
                                color:          modelData.color

                                // Pulso cuando está alto
                                SequentialAnimation on scale {
                                    running: modelData.value > 80
                                    loops:   Animation.Infinite
                                    NumberAnimation { to: 1.15; duration: 400 }
                                    NumberAnimation { to: 1.0;  duration: 400 }
                                }
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text:           modelData.value + "%"
                                font.pixelSize: 16
                                font.weight:    Font.Bold
                                font.family:    Theme.fontUi
                                color:          modelData.value > 85 ? Theme.red
                                              : modelData.value > 65 ? Theme.yellow
                                              : Theme.text
                                Behavior on color { ColorAnimation { duration: Theme.animNormal } }
                            }

                            // Temperatura
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                visible:        modelData.temp > 0
                                text:           modelData.temp + "°C"
                                font.pixelSize: 10
                                font.family:    Theme.fontUi
                                color:          modelData.temp > 85 ? Theme.red
                                              : modelData.temp > 70 ? Theme.yellow
                                              : Theme.subtext
                                Behavior on color { ColorAnimation { duration: Theme.animNormal } }
                            }
                        }
                    }

                    // Etiqueta
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text:           modelData.label
                        color:          modelData.color
                        font.pixelSize: 11
                        font.weight:    Font.SemiBold
                        font.family:    Theme.fontUi
                        font.capitalization: Font.AllUppercase
                        letterSpacing:  2
                    }

                    // Mini barra extra
                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        width: 80; height: 3; radius: 2
                        color: Theme.surface1

                        Rectangle {
                            width:  parent.width * (modelData.value / 100)
                            height: parent.height
                            radius: parent.radius
                            color:  modelData.color
                            Behavior on width {
                                NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                }

                // Separador vertical entre columnas
                Rectangle {
                    visible:  index < 2
                    anchors.right:         parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1; height: 80
                    color: Theme.surface1
                    opacity: 0.5
                }
            }
        }
    }
}
