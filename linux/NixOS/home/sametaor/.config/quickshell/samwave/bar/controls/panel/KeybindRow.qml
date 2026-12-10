import QtQuick
import qs.services

// One module and its key combination. Click the key box, then press the new combination
// (Esc cancels, Backspace clears). A modifier is required so typing is never hijacked.
Rectangle {
    id: root

    property string label: ""
    property string combo: ""
    property bool capturing: false

    signal picked(string combo)
    signal released

    implicitHeight: 24
    color: "transparent"

    readonly property var named: ({
            [Qt.Key_Print]: "Print",
            [Qt.Key_Return]: "Return",
            [Qt.Key_Enter]: "Return",
            [Qt.Key_Space]: "space",
            [Qt.Key_Tab]: "Tab",
            [Qt.Key_Left]: "Left",
            [Qt.Key_Right]: "Right",
            [Qt.Key_Up]: "Up",
            [Qt.Key_Down]: "Down",
            [Qt.Key_Comma]: "comma",
            [Qt.Key_Period]: "period",
            [Qt.Key_Slash]: "slash",
            [Qt.Key_Semicolon]: "semicolon",
            [Qt.Key_Minus]: "minus",
            [Qt.Key_Equal]: "equal",
            [Qt.Key_Home]: "Home",
            [Qt.Key_End]: "End",
            [Qt.Key_PageUp]: "Prior",
            [Qt.Key_PageDown]: "Next"
        })
    readonly property string shifted: ")!@#$%^&*("

    function nameOf(key) {
        if (key >= Qt.Key_A && key <= Qt.Key_Z)
            return String.fromCharCode(key).toLowerCase();
        if (key >= Qt.Key_0 && key <= Qt.Key_9)
            return String.fromCharCode(key);
        if (key >= Qt.Key_F1 && key <= Qt.Key_F12)
            return "F" + (key - Qt.Key_F1 + 1);
        if (named[key])
            return named[key];
        const i = shifted.indexOf(String.fromCharCode(key));
        return i >= 0 ? String(i) : "";
    }

    Text {
        anchors.left: parent.left
        anchors.right: keyBox.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 12
        elide: Text.ElideRight
    }

    Rectangle {
        id: keyBox
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 128
        height: 22
        color: root.capturing ? "#26FEF709" : (area.containsMouse ? Theme.hoverFill : "transparent")
        border.width: 1
        border.color: root.capturing ? Theme.yellow : "#4036F8EC"
        focus: root.capturing

        Text {
            anchors.centerIn: parent
            text: root.capturing ? "PRESS KEYS..." : (root.combo !== "" ? root.combo.replace(/\+/g, " + ").toUpperCase() : "NOT SET")
            color: root.capturing ? Theme.yellow : (root.combo !== "" ? Theme.cyan : Theme.dim)
            font.family: Theme.font
            font.pixelSize: 10
        }

        Keys.onPressed: event => {
            event.accepted = true;
            if (event.key === Qt.Key_Escape) {
                root.capturing = false;
            } else if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) {
                root.picked("");
                root.capturing = false;
            } else {
                const mods = [];
                if (event.modifiers & Qt.MetaModifier)
                    mods.push("SUPER");
                if (event.modifiers & Qt.ControlModifier)
                    mods.push("CTRL");
                if (event.modifiers & Qt.AltModifier)
                    mods.push("ALT");
                if (event.modifiers & Qt.ShiftModifier)
                    mods.push("SHIFT");
                const name = root.nameOf(event.key);
                if (name !== "" && mods.length > 0) {
                    root.picked(mods.concat([name]).join("+"));
                    root.capturing = false;
                }
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.capturing = !root.capturing
        }
    }

    onCapturingChanged: {
        if (capturing)
            keyBox.forceActiveFocus();
        else
            released();
    }
}
