// ClockService.qml — Hora y fecha en tiempo real
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    id: root

    property string timeShort: ""   // "14:32"
    property string timeLong:  ""   // "14:32:05"
    property string dateShort: ""   // "Sáb 09 May"
    property string dateLong:  ""   // "Sábado, 09 de Mayo de 2025"

    function _update() {
        var d       = new Date()
        var hh      = String(d.getHours()).padStart(2, "0")
        var mm      = String(d.getMinutes()).padStart(2, "0")
        var ss      = String(d.getSeconds()).padStart(2, "0")
        var days    = ["Domingo","Lunes","Martes","Miércoles","Jueves","Viernes","Sábado"]
        var months  = ["Enero","Febrero","Marzo","Abril","Mayo","Junio",
                       "Julio","Agosto","Septiembre","Octubre","Noviembre","Diciembre"]
        var dayShortNames = ["Dom","Lun","Mar","Mié","Jue","Vie","Sáb"]
        var monthShort    = ["Ene","Feb","Mar","Abr","May","Jun",
                             "Jul","Ago","Sep","Oct","Nov","Dic"]

        root.timeShort = hh + ":" + mm
        root.timeLong  = hh + ":" + mm + ":" + ss
        root.dateShort = dayShortNames[d.getDay()] + " " +
                         String(d.getDate()).padStart(2,"0") + " " +
                         monthShort[d.getMonth()]
        root.dateLong  = days[d.getDay()] + ", " +
                         String(d.getDate()).padStart(2,"0") + " de " +
                         months[d.getMonth()] + " de " + d.getFullYear()
    }

    Timer {
        interval: 1000
        running:  true
        repeat:   true
        onTriggered: root._update()
    }

    Component.onCompleted: root._update()
}
