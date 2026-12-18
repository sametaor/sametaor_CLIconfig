import QtQuick
import Quickshell
import qs.components
import qs.services

// To-do list for the date picked in the calendar (`dateKey`, "YYYY-MM-DD"): type a title and
// press Enter (or "+") to add, click a task to open its notes card, hover for a delete "x".
// Items live in Todos (persistent); notes are also exported to ~/Documents/Notes.
// Layout: bordered header + scrollable list box, with the clock pinned below it.
Item {
    id: root
    clip: true

    implicitWidth: 205
    width: implicitWidth
    implicitHeight: 400

    property string dateKey: Todos.keyOf(new Date())
    readonly property bool isToday: dateKey === Todos.keyOf(clockNow)
    readonly property var tasks: Todos.forDate(dateKey)    // [{id, title, body, createdAt}]
    property int selectedIndex: -1

    onDateKeyChanged: {
        selectedIndex = -1;
        taskChanged();
    }

    property color lineColor: "#36F8EC"
    property string fontFamily: Theme.font

    // each row's Item, so the flyout can anchor the detail card to it
    property var buttonItems: []

    signal taskClicked(int index, var buttonItem)
    signal taskChanged

    // Set by DateFlyout (panel coordinates). Negative = fall back to defaults.
    property real frameTop: -1      // outer top edge of the list frame
    property real frameBottom: -1   // outer bottom edge of the list frame
    property real clockBottom: -1   // bottom border (centre line) of the clock strip
    property real clockCenterX: -1  // horizontal centre of the clock text

    readonly property real frameGap: 4
    // outer left/right edges of the list frame
    readonly property real frameLeft: listBox.x - frameGap
    readonly property real frameRight: listBox.x + listBox.width + frameGap

    property date clockNow: new Date()
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.clockNow = new Date()
    }

    function addTask(title) {
        const t = title.trim();
        if (t === "")
            return;
        Todos.add(root.dateKey, t);
        root.selectedIndex = -1;
        root.taskChanged();
    }

    function removeTask(index) {
        if (index < 0 || index >= root.tasks.length)
            return;
        Todos.remove(root.tasks[index].id);
        if (root.selectedIndex === index)
            root.selectedIndex = -1;
        else if (root.selectedIndex > index)
            root.selectedIndex--;
        root.taskChanged();
    }

    function updateBody(index, body) {
        if (index < 0 || index >= root.tasks.length)
            return;
        Todos.setBody(root.tasks[index].id, body);
        saveTimer.pendingIndex = index;
        saveTimer.restart();
    }

    function select(index, buttonItem) {
        root.selectedIndex = root.selectedIndex === index ? -1 : index;
        root.taskClicked(root.selectedIndex, root.selectedIndex === index ? buttonItem : null);
    }

    // debounced so a burst of keystrokes writes to disk once
    Timer {
        id: saveTimer
        interval: 600
        repeat: false
        property int pendingIndex: -1
        onTriggered: root.saveTaskNotes(pendingIndex)
    }

    function saveTaskNotes(index) {
        if (index < 0 || index >= root.tasks.length)
            return;
        const t = root.tasks[index];
        const slug = (t.title || "task").toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_+|_+$/g, "") || "task";
        const fname = slug + "_" + t.id + ".txt";
        const content = "Title: " + t.title + "\n" + "Created: " + t.createdAt + "\n" + "Updated: " + new Date().toString() + "\n" + "----\n" + t.body + "\n";
        // "$1"/"$2" are real argv entries ("_" fills $0), so quotes in the text can't break the script
        Quickshell.execDetached(["sh", "-c", "mkdir -p \"$HOME/Documents/Notes\" && printf '%s' \"$2\" > \"$HOME/Documents/Notes/$1\"", "_", fname, content]);
    }

    // clock strip under the list frame
    Item {
        id: clockArea
        y: root.frameBottom >= 0 ? root.frameBottom : parent.height - 44
        width: parent.width
        height: (root.clockBottom >= 0 ? root.clockBottom : parent.height - root.frameGap) - y

        Text {
            x: root.clockCenterX >= 0 ? root.clockCenterX - width / 2 : 34
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatTime(root.clockNow, "HH:mm:ss")
            color: root.lineColor
            font.family: root.fontFamily
            font.pixelSize: 22
            font.bold: true
        }
    }

    // header + task list
    Item {
        id: listBox
        x: 14
        y: root.frameTop >= 0 ? root.frameTop + root.frameGap : 14
        width: parent.width - 28
        // the frame's outer bottom edge (listBox bottom + frameGap) lands on frameBottom
        height: Math.max(0, (root.frameBottom >= 0 ? root.frameBottom : clockArea.y - 10) - root.frameGap - y)
        clip: true

        Decode {
            id: header
            x: 10
            y: 8
            value: "TO-DO"
            color: root.lineColor
            font.family: root.fontFamily
            font.pixelSize: 21
            font.letterSpacing: 1
            font.bold: true
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.baseline: header.baseline
            anchors.left: header.right
            anchors.leftMargin: 8
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            text: root.isToday ? "TODAY" : Qt.formatDate(Date.fromLocaleDateString(Qt.locale(), root.dateKey, "yyyy-MM-dd"), "d MMM").toUpperCase()
            color: "#FEF709"
            font.family: root.fontFamily
            font.pixelSize: 12
        }

        Flickable {
            x: 10
            y: header.y + header.height + 8
            width: parent.width - 20
            height: Math.max(0, parent.height - y - 8)
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentWidth: width
            contentHeight: tasksColumn.implicitHeight

            Column {
                id: tasksColumn
                width: parent.width
                spacing: 8

                Repeater {
                    model: root.tasks
                    delegate: TaskButton {
                        id: btn
                        required property var modelData
                        required property int index
                        width: parent.width
                        label: modelData.title
                        selected: root.selectedIndex === index
                        lineColor: root.lineColor
                        Component.onCompleted: {
                            const arr = root.buttonItems.slice();
                            arr[index] = btn;
                            root.buttonItems = arr;
                        }
                        onClicked: root.select(index, btn)
                        onDeleteRequested: root.removeTask(index)
                    }
                }

                // add-task row
                Item {
                    width: parent.width
                    height: 34

                    ChamferBox {
                        anchors.fill: parent
                        cutTL: 9
                        cutBR: 9
                        lineColor: input.activeFocus ? root.lineColor : "#5536F8EC"
                        fillColor: "#140f22"
                    }

                    TextInput {
                        id: input
                        anchors.left: parent.left
                        anchors.leftMargin: 15
                        anchors.right: addBtn.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        color: "#36F8EC"
                        font.family: root.fontFamily
                        font.pixelSize: 13
                        clip: true
                        selectByMouse: true
                        onAccepted: {
                            root.addTask(text);
                            text = "";
                        }
                    }
                    Text {
                        visible: input.text === "" && !input.activeFocus
                        anchors.left: input.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "+ new task"
                        color: "#5a5470"
                        font.family: root.fontFamily
                        font.pixelSize: 13
                    }
                    Text {
                        id: addBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: "+"
                        color: addArea.containsMouse ? "#FEF709" : root.lineColor
                        font.family: root.fontFamily
                        font.pixelSize: 18

                        MouseArea {
                            id: addArea
                            anchors.fill: parent
                            anchors.margins: -8
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.addTask(input.text);
                                input.text = "";
                                input.forceActiveFocus();
                            }
                        }
                    }
                }
            }
        }
    }

    // border around the header + list, outset from listBox like the calendar's grid frame
    Rectangle {
        x: listBox.x - root.frameGap
        y: listBox.y - root.frameGap
        width: listBox.width + 2 * root.frameGap
        height: listBox.height + 2 * root.frameGap
        color: "transparent"
        border.width: 3
        border.color: root.lineColor
    }
}
