// CalendarWidget.qml — Calendario mini
import QtQuick
import QtQuick.Layouts
import "../../common"

Item {
    property var  _now:       new Date()
    property int  _year:      _now.getFullYear()
    property int  _month:     _now.getMonth()
    property int  _today:     _now.getDate()
    property int  _firstDay:  new Date(_year, _month, 1).getDay()
    property int  _daysInMonth: new Date(_year, _month + 1, 0).getDate()

    readonly property var dayNames:    ["Dom","Lun","Mar","Mié","Jue","Vie","Sáb"]
    readonly property var monthNames:  ["Enero","Febrero","Marzo","Abril","Mayo","Junio",
                                        "Julio","Agosto","Sep","Octubre","Nov","Diciembre"]

    Timer {
        interval: 60000; running: true; repeat: true
        onTriggered: {
            var n = new Date()
            parent._year  = n.getFullYear()
            parent._month = n.getMonth()
            parent._today = n.getDate()
            parent._firstDay = new Date(parent._year, parent._month, 1).getDay()
            parent._daysInMonth = new Date(parent._year, parent._month+1, 0).getDate()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 4

        // Mes y año
        Text {
            Layout.alignment: Qt.AlignHCenter
            text:           monthNames[_month] + " " + _year
            color:          Theme.mauve
            font.pixelSize: 12
            font.weight:    Font.SemiBold
            font.family:    Theme.fontUi
        }

        // Cabecera días
        Row {
            Layout.alignment: Qt.AlignHCenter
            Repeater {
                model: dayNames
                delegate: Text {
                    required property string modelData
                    width:          28
                    text:           modelData
                    color:          Theme.overlay0
                    font.pixelSize: 9
                    font.family:    Theme.fontUi
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }

        // Separador
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color:  Theme.surface1
            opacity: 0.5
        }

        // Grid de días
        Grid {
            Layout.alignment: Qt.AlignHCenter
            columns: 7
            spacing: 0

            Repeater {
                // 6 filas × 7 días = 42 celdas
                model: 42
                delegate: Item {
                    required property int index
                    property int dayNum: index - _firstDay + 1
                    property bool isValid: dayNum >= 1 && dayNum <= _daysInMonth
                    property bool isToday: dayNum === _today && isValid

                    width: 28; height: 22

                    Rectangle {
                        anchors.centerIn: parent
                        width:  isToday ? 22 : 0
                        height: isToday ? 22 : 0
                        radius: 11
                        color:  Qt.rgba(Theme.mauve.r, Theme.mauve.g, Theme.mauve.b, 0.25)
                        border.color: Theme.mauve
                        border.width: isToday ? 1 : 0
                        visible: isToday
                    }

                    Text {
                        anchors.centerIn: parent
                        visible:        isValid
                        text:           String(dayNum)
                        color:          isToday ? Theme.mauve
                                      : (index % 7 === 0 ? Theme.red  // domingo
                                      : (index % 7 === 6 ? Qt.rgba(Theme.blue.r, Theme.blue.g, Theme.blue.b, 0.7)  // sábado
                                      : Theme.text))
                        font.pixelSize: 10
                        font.weight:    isToday ? Font.Bold : Font.Normal
                        font.family:    Theme.fontUi
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}
