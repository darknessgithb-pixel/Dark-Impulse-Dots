// CavaWidget.qml — Visualizador CAVA en la barra
import QtQuick
import "../common"
import "../services"

Item {
    implicitWidth:  barsRow.implicitWidth + 16
    implicitHeight: Theme.barHeight - 8

    // Pulso en el beat
    scale: BeatService.onBeat
           ? 1.0 + (BeatService.beatIntensity * 0.08)
           : 1.0
    Behavior on scale {
        NumberAnimation { duration: 80; easing.type: Easing.OutCubic }
    }

    Row {
        id: barsRow
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: Math.min(CavaService.bars.length, 16)
            delegate: Rectangle {
                required property int index
                property real barVal: CavaService.bars[index] || 0.0

                width:  3
                height: Math.max(3, barVal * (Theme.barHeight - 16))
                radius: 2
                anchors.bottom: parent?.bottom

                // Color reactivo al beat
                color: BeatService.onBeat
                       ? Qt.rgba(
                           Theme.mauve.r * (1 + BeatService.beatIntensity * 0.3),
                           Theme.mauve.g,
                           Theme.mauve.b,
                           0.6 + barVal * 0.4)
                       : Qt.rgba(
                           Theme.blue.r,
                           Theme.blue.g,
                           Theme.blue.b,
                           0.3 + barVal * 0.5)

                Behavior on height { NumberAnimation { duration: 60; easing.type: Easing.OutCubic } }
                Behavior on color  { ColorAnimation  { duration: 80 } }
            }
        }
    }
}
