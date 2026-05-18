// SidePanelState.qml — Estado global del panel lateral
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    id: root
    property bool visible_: false

    function toggle() { root.visible_ = !root.visible_ }
    function show()   { root.visible_ = true  }
    function hide()   { root.visible_ = false }
}
