// ╔══════════════════════════════════════════════════════════╗
// ║  WallpaperPicker.qml — Selector visual de wallpapers    ║
// ║  Preview en hover en tiempo real                        ║
// ║  Número impar de miniaturas · Búsqueda fuzzy            ║
// ╚══════════════════════════════════════════════════════════╝
import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "../common"
import "../services"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: picker
        required property var modelData
        screen: modelData

        anchors.left:   true
        anchors.right:  true
        anchors.bottom: true
        margins.bottom: Math.round((modelData.height - panelH) / 2)
        margins.left:   Math.round((modelData.width  - panelW) / 2)
        margins.right:  Math.round((modelData.width  - panelW) / 2)

        readonly property int panelW: 740
        readonly property int panelH: 360

        implicitWidth:  panelW
        implicitHeight: panelH
        color:          "transparent"

        WlrLayershell.layer:         WlrLayer.Overlay
        WlrLayershell.exclusionZone: 0
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        property bool   open:       false
        property int    viewIndex:  WallpaperService.currentIndex
        property string searchText: ""

        // Número impar de miniaturas visibles (como el original)
        readonly property int visibleCount: 5
        readonly property int half:         Math.floor(visibleCount / 2)

        // Lista filtrada por búsqueda
        property var filteredList: {
            if (!searchText.trim()) return WallpaperService.list
            var q = searchText.toLowerCase()
            return WallpaperService.list.filter(p => {
                var name = p.split("/").pop().toLowerCase()
                return name.includes(q)
            })
        }

        function show() {
            open      = true
            viewIndex = WallpaperService.currentIndex
            searchText = ""
            WallpaperService.reload()
        }

        function hide() {
            open = false
            searchText = ""
            WallpaperService.stopPreview()
        }

        function apply() {
            WallpaperService.set(filteredList[viewIndex] || "")
            hide()
        }

        function navigateLeft() {
            if (filteredList.length === 0) return
            viewIndex = (viewIndex - 1 + filteredList.length) % filteredList.length
        }

        function navigateRight() {
            if (filteredList.length === 0) return
            viewIndex = (viewIndex + 1) % filteredList.length
        }

        // ── Panel ─────────────────────────────────────────────
        Rectangle {
            anchors.fill: parent
            color:        Qt.rgba(
                Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.94)
            radius:       20
            border.color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.2)
            border.width: 1

            opacity: picker.open ? 1.0 : 0.0
            scale:   picker.open ? 1.0 : 0.93
            Behavior on opacity { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
            Behavior on scale   { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }

            layer.enabled: picker.open
            layer.effect: MultiEffect {
                shadowEnabled:        true
                shadowColor:          Qt.rgba(0,0,0,0.55)
                shadowBlur:           0.9
                shadowVerticalOffset: 10
            }

            Keys.onLeftPressed:   picker.navigateLeft()
            Keys.onRightPressed:  picker.navigateRight()
            Keys.onReturnPressed: picker.apply()
            Keys.onEscapePressed: picker.hide()
            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_R) { WallpaperService.random(); picker.hide() }
                if (e.key === Qt.Key_Backspace && picker.searchText.length > 0)
                    picker.searchText = picker.searchText.slice(0, -1)
                else if (e.text && e.text >= ' ' && e.text.length === 1)
                    picker.searchText += e.text
            }

            ColumnLayout {
                anchors.fill:    parent
                anchors.margins: 20
                spacing:         14

                // ── Header ────────────────────────────────────
                RowLayout {
                    Layout.fillWidth: true

                    // Icono + título
                    Row {
                        spacing: 8
                        Text {
                            text:           "󰸉"
                            color:          Theme.primary
                            font.pixelSize: 18
                            font.family:    Theme.fontMono
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text:           "Wallpapers"
                            color:          Theme.onSurface
                            font.pixelSize: 15
                            font.weight:    Font.SemiBold
                            font.family:    Theme.fontUi
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    // Búsqueda
                    Rectangle {
                        Layout.fillWidth: true
                        height: 28; radius: 14
                        color:  Qt.rgba(Theme.surfaceVariant.r, Theme.surfaceVariant.g, Theme.surfaceVariant.b, 0.6)
                        border.color: picker.searchText.length > 0
                                      ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.5)
                                      : "transparent"
                        border.width: 1
                        Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                        Row {
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                text:           "󰍉"
                                color:          Theme.onSurfaceVariant
                                font.pixelSize: 13
                                font.family:    Theme.fontMono
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text:  picker.searchText.length > 0
                                       ? picker.searchText
                                       : "Buscar..."
                                color: picker.searchText.length > 0
                                       ? Theme.onSurface
                                       : Theme.onSurfaceVariant
                                font.pixelSize: 12
                                font.family:    Theme.fontUi
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }

                    // Contador
                    Text {
                        text:  (picker.viewIndex + 1) + " / " + picker.filteredList.length
                        color: Theme.onSurfaceVariant
                        font.pixelSize: 11
                        font.family:    Theme.fontMono
                    }

                    // Botón aleatorio
                    Rectangle {
                        width: 78; height: 26; radius: 13
                        color: rMa.containsMouse
                               ? Qt.rgba(Theme.secondary.r, Theme.secondary.g, Theme.secondary.b, 0.25)
                               : Qt.rgba(Theme.surfaceVariant.r, Theme.surfaceVariant.g, Theme.surfaceVariant.b, 0.5)
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text {
                            anchors.centerIn: parent
                            text:  "󰒝  Aleatorio"
                            color: Theme.secondary
                            font.pixelSize: 10
                            font.family:    Theme.fontUi
                        }
                        MouseArea {
                            id: rMa; anchors.fill: parent; hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { WallpaperService.random(); picker.hide() }
                        }
                    }

                    // Cerrar
                    Rectangle {
                        width: 26; height: 26; radius: 13
                        color: cMa.containsMouse
                               ? Qt.rgba(Theme.error.r, Theme.error.g, Theme.error.b, 0.2)
                               : "transparent"
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text { anchors.centerIn: parent; text: "✕"; color: Theme.error; font.pixelSize: 12 }
                        MouseArea {
                            id: cMa; anchors.fill: parent; hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: picker.hide()
                        }
                    }
                }

                // ── Miniaturas con preview en hover ───────────
                Item {
                    Layout.fillWidth:  true
                    Layout.fillHeight: true

                    // Sin wallpapers
                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        visible: picker.filteredList.length === 0
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "󰸉"; color: Theme.onSurfaceVariant
                            font.pixelSize: 40; font.family: Theme.fontMono
                        }
                        Text {
                            text:  picker.searchText ? "Sin resultados" : "Pon wallpapers en ~/Pictures/Wallpapers"
                            color: Theme.onSurfaceVariant
                            font.pixelSize: 12; font.family: Theme.fontUi
                        }
                    }

                    // Flecha izquierda
                    Rectangle {
                        anchors.left:           parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34; height: 34; radius: 17
                        visible: picker.filteredList.length > 1
                        color:   lArr.containsMouse
                                 ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.22)
                                 : Qt.rgba(Theme.surfaceVariant.r, Theme.surfaceVariant.g, Theme.surfaceVariant.b, 0.5)
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        z: 10
                        Text { anchors.centerIn: parent; text: "󰄿"; color: Theme.primary; font.pixelSize: 18; font.family: Theme.fontMono }
                        MouseArea {
                            id: lArr; anchors.fill: parent; hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked:   picker.navigateLeft()
                        }
                    }

                    // Flecha derecha
                    Rectangle {
                        anchors.right:          parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34; height: 34; radius: 17
                        visible: picker.filteredList.length > 1
                        color:   rArr.containsMouse
                                 ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.22)
                                 : Qt.rgba(Theme.surfaceVariant.r, Theme.surfaceVariant.g, Theme.surfaceVariant.b, 0.5)
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        z: 10
                        Text { anchors.centerIn: parent; text: "󰅀"; color: Theme.primary; font.pixelSize: 18; font.family: Theme.fontMono }
                        MouseArea {
                            id: rArr; anchors.fill: parent; hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked:   picker.navigateRight()
                        }
                    }

                    // Miniaturas — número impar centradas en viewIndex
                    Row {
                        anchors.centerIn: parent
                        spacing: 10

                        Repeater {
                            model: picker.visibleCount

                            delegate: Item {
                                required property int index
                                property int offset:  index - picker.half
                                property int wallIdx: {
                                    var total = picker.filteredList.length
                                    if (total === 0) return -1
                                    return ((picker.viewIndex + offset) % total + total) % total
                                }
                                property bool isCenter:  offset === 0
                                property bool isCurrent: wallIdx === WallpaperService.currentIndex &&
                                                         picker.filteredList[wallIdx] === WallpaperService.current
                                property string wallPath: wallIdx >= 0 && wallIdx < picker.filteredList.length
                                                          ? picker.filteredList[wallIdx] : ""

                                // La central más grande
                                property int thumbW: isCenter ? 190 : (Math.abs(offset) === 1 ? 130 : 90)
                                property int thumbH: isCenter ? 126 : (Math.abs(offset) === 1 ? 86 : 60)

                                width:  thumbW
                                height: thumbH + 26
                                anchors.verticalCenter: parent.verticalCenter

                                Behavior on thumbW { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
                                Behavior on thumbH { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }

                                // Miniatura
                                Rectangle {
                                    id: thumb
                                    width:  parent.thumbW
                                    height: parent.thumbH
                                    radius: isCenter ? 14 : 10
                                    color:  Theme.surfaceContainerHigh
                                    clip:   true
                                    anchors.horizontalCenter: parent.horizontalCenter

                                    border.color: isCenter
                                                  ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.7)
                                                  : Qt.rgba(1,1,1,0.06)
                                    border.width: isCenter ? 2 : 1

                                    Behavior on radius { NumberAnimation { duration: Theme.animNormal } }

                                    // Imagen del wallpaper
                                    Image {
                                        anchors.fill: parent
                                        source:       wallPath ? "file://" + wallPath : ""
                                        fillMode:     Image.PreserveAspectCrop
                                        smooth:       true
                                        asynchronous: true
                                        opacity:      status === Image.Ready ? 1.0 : 0.0
                                        Behavior on opacity { NumberAnimation { duration: Theme.animNormal } }
                                    }

                                    // Placeholder cargando
                                    Text {
                                        anchors.centerIn: parent
                                        visible: !wallPath || parent.children[0].status !== Image.Ready
                                        text:    "󰸉"
                                        color:   Theme.onSurfaceVariant
                                        font.pixelSize: 22; font.family: Theme.fontMono
                                    }

                                    // Oscurecer no-centrales
                                    Rectangle {
                                        anchors.fill: parent
                                        radius:       parent.radius
                                        color:        Qt.rgba(0,0,0, isCenter ? 0 : 0.38)
                                        Behavior on color { ColorAnimation { duration: Theme.animNormal } }
                                    }

                                    // Badge "activo"
                                    Rectangle {
                                        visible: isCurrent && isCenter
                                        anchors.top:   parent.top
                                        anchors.right: parent.right
                                        anchors.margins: 6
                                        width: 48; height: 18; radius: 9
                                        color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.25)
                                        border.color: Theme.primary; border.width: 1
                                        Text {
                                            anchors.centerIn: parent
                                            text: "activo"; color: Theme.primary
                                            font.pixelSize: 9; font.family: Theme.fontUi
                                        }
                                    }

                                    // Overlay hover en la central — "Aplicar"
                                    Rectangle {
                                        anchors.fill: parent
                                        radius:       parent.radius
                                        visible:      isCenter && tMa.containsMouse
                                        color:        Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.18)
                                        Text {
                                            anchors.centerIn: parent
                                            text:  "󰄬  Aplicar"
                                            color: Theme.onPrimary
                                            font.pixelSize: 13; font.weight: Font.SemiBold; font.family: Theme.fontUi
                                        }
                                    }
                                }

                                // Nombre del archivo
                                Text {
                                    anchors.top:              thumb.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.topMargin:        5
                                    text: {
                                        if (!wallPath) return ""
                                        var n = wallPath.split("/").pop().replace(/\.[^.]+$/, "")
                                        return n.length > 18 ? n.substring(0, 17) + "…" : n
                                    }
                                    color:          isCenter ? Theme.onSurface : Theme.onSurfaceVariant
                                    font.pixelSize: isCenter ? 11 : 9
                                    font.weight:    isCenter ? Font.SemiBold : Font.Normal
                                    font.family:    Theme.fontUi
                                    Behavior on color { ColorAnimation { duration: Theme.animNormal } }
                                }

                                // MouseArea con hover preview
                                MouseArea {
                                    id: tMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape:  Qt.PointingHandCursor

                                    // ── PREVIEW EN HOVER EN TIEMPO REAL ──────
                                    onEntered: {
                                        if (wallPath && wallPath !== WallpaperService.current) {
                                            previewTimer.path = wallPath
                                            previewTimer.restart()
                                        }
                                    }
                                    onExited: {
                                        previewTimer.stop()
                                        // Pequeño delay antes de restaurar
                                        restoreTimer.restart()
                                    }

                                    onClicked: {
                                        previewTimer.stop()
                                        restoreTimer.stop()
                                        if (isCenter) {
                                            picker.apply()
                                        } else {
                                            picker.viewIndex = wallIdx
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Timer: delay de 300ms antes de activar preview
                    // Evita previews accidentales al mover el ratón
                    Timer {
                        id: previewTimer
                        property string path: ""
                        interval: 300
                        onTriggered: {
                            if (path) WallpaperService.preview(path)
                        }
                    }

                    // Timer: restaurar wallpaper al salir
                    Timer {
                        id: restoreTimer
                        interval: 200
                        onTriggered: WallpaperService.stopPreview()
                    }
                }

                // ── Footer: instrucciones ─────────────────────
                RowLayout {
                    Layout.fillWidth: true

                    Repeater {
                        model: [
                            { key: "←  →",  desc: "Navegar"   },
                            { key: "Enter", desc: "Aplicar"   },
                            { key: "R",     desc: "Aleatorio"  },
                            { key: "Texto", desc: "Buscar"     },
                            { key: "Esc",   desc: "Cerrar"     }
                        ]
                        delegate: Row {
                            required property var modelData
                            spacing: 5
                            Rectangle {
                                width:  kTxt.implicitWidth + 8; height: 18; radius: 5
                                color:  Theme.surfaceContainerHigh
                                Text {
                                    id: kTxt; anchors.centerIn: parent
                                    text: modelData.key; color: Theme.onSurface
                                    font.pixelSize: 9; font.family: Theme.fontMono
                                }
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text:  modelData.desc; color: Theme.onSurfaceVariant
                                font.pixelSize: 10; font.family: Theme.fontUi
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text:  "swww · preview en hover"
                        color: Theme.onSurfaceVariant
                        font.pixelSize: 10; font.family: Theme.fontMono
                    }
                }
            }
        }

        // Exponer estado para IPC desde keybinds
        Connections {
            target: WallpaperPickerState
            function onToggleRequested() {
                if (picker.open) picker.hide()
                else picker.show()
            }
            function onNextRequested()   { WallpaperService.next() }
            function onPrevRequested()   { WallpaperService.previous() }
            function onRandomRequested() { WallpaperService.random() }
        }
    }
}
