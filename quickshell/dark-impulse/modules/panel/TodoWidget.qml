// TodoWidget.qml — Lista de tareas simple
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../common"

ColumnLayout {
    spacing: 8
    property var todos: []
    property string newTodo: ""

    function load() {
        loadProc.running = true
    }
    function save() {
        saveProc.command = ["bash", "-c",
            "echo " + JSON.stringify(JSON.stringify(todos)) +
            " > ~/.config/dark-impulse/todos.json"]
        saveProc.running = true
    }
    function addTodo(text) {
        if (!text.trim()) return
        todos = todos.concat([{ text: text.trim(), done: false }])
        save()
        newTodo = ""
    }
    function toggleTodo(idx) {
        var t = todos.slice()
        t[idx] = { text: t[idx].text, done: !t[idx].done }
        todos = t
        save()
    }
    function removeTodo(idx) {
        var t = todos.slice()
        t.splice(idx, 1)
        todos = t
        save()
    }

    Process { id: loadProc; command: ["bash","-c","cat ~/.config/dark-impulse/todos.json 2>/dev/null || echo '[]'"]; running: true
        stdout: StdioCollector { onStreamFinished: { try { parent.parent.todos = JSON.parse(text.trim()) } catch(e) {} } }
    }
    Process { id: saveProc; command: [] }

    // Header
    RowLayout {
        Layout.fillWidth: true
        Text {
            text:           "󰄲  To Do"
            color:          Theme.overlay0
            font.pixelSize: 10
            font.family:    Theme.fontUi
            font.capitalization: Font.AllUppercase
            letterSpacing:  1.5
        }
        Item { Layout.fillWidth: true }
        Text {
            visible: todos.filter(t => t.done).length > 0
            text:    todos.filter(t => t.done).length + " done"
            color:   Theme.green
            font.pixelSize: 9
            font.family:    Theme.fontUi
        }
    }

    // Input nueva tarea
    Rectangle {
        Layout.fillWidth: true
        height: 32; radius: 8
        color:  Theme.surface0
        border.color: inputField.activeFocus ? Theme.blue : Theme.surface1
        border.width: 1
        Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

        RowLayout {
            anchors.fill:    parent
            anchors.margins: 8
            spacing: 6

            Text { text: "󰐕"; color: Theme.overlay0; font.pixelSize: 14; font.family: Theme.fontMono }

            TextInput {
                id: inputField
                Layout.fillWidth: true
                text:           newTodo
                color:          Theme.text
                font.pixelSize: 12
                font.family:    Theme.fontUi
                placeholderText: "Nueva tarea..."
                placeholderTextColor: Theme.overlay0
                onTextChanged:  parent.parent.parent.newTodo = text
                onAccepted: {
                    parent.parent.parent.addTodo(text)
                    text = ""
                }
                Keys.onEscapePressed: focus = false
            }
        }
    }

    // Lista de tareas
    Column {
        Layout.fillWidth: true
        spacing: 4

        Repeater {
            model: todos
            delegate: Rectangle {
                required property var  modelData
                required property int  index
                width:  parent.width
                height: 30; radius: 8
                color:  itemMa.containsMouse
                        ? Qt.rgba(Theme.surface1.r, Theme.surface1.g, Theme.surface1.b, 0.6)
                        : Qt.rgba(Theme.surface0.r, Theme.surface0.g, Theme.surface0.b, 0.4)
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                RowLayout {
                    anchors.fill:    parent
                    anchors.margins: 8
                    spacing: 8

                    // Checkbox
                    Rectangle {
                        width: 16; height: 16; radius: 4
                        color:        modelData.done ? Theme.green : "transparent"
                        border.color: modelData.done ? Theme.green : Theme.overlay0
                        border.width: 1
                        Behavior on color        { ColorAnimation { duration: Theme.animFast } }
                        Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                        Text {
                            anchors.centerIn: parent
                            visible: modelData.done
                            text:  "✓"; color: Theme.base
                            font.pixelSize: 10
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked:    parent.parent.parent.parent.parent.toggleTodo(index)
                            cursorShape:  Qt.PointingHandCursor
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text:           modelData.text
                        color:          modelData.done ? Theme.overlay0 : Theme.text
                        font.pixelSize: 11
                        font.family:    Theme.fontUi
                        font.strikeout: modelData.done
                        elide:          Text.ElideRight
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    }

                    Text {
                        text:  "✕"; color: Theme.overlay0; font.pixelSize: 10
                        MouseArea {
                            anchors.fill: parent
                            onClicked:    parent.parent.parent.parent.parent.removeTodo(index)
                            cursorShape:  Qt.PointingHandCursor
                        }
                    }
                }

                MouseArea { id: itemMa; anchors.fill: parent; hoverEnabled: true; propagateComposedEvents: true; onClicked: (e) => e.accepted = false }
            }
        }
    }
}
