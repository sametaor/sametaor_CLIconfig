import QtQuick
import qs.services
import qs.components

// Notes card that opens off a selected task's bottom-right corner: title, divider, editable body.
// A plain Item (not a PopupWindow): a second popup grab kept stealing the notes field's focus.
Item {
    id: root

    property Item anchorItem: null
    property string taskTitle: ""
    property string taskBody: ""

    signal bodyEdited(string text)

    property real panelWidth: 220
    property real cut: 14
    property real gap: 6

    property color fillColor: "#f01a1030"
    property color lineColor: "#36F8EC"
    property color textColor: "#36F8EC"
    property color dimColor: "#8a7fa8"
    property string fontFamily: Theme.font

    visible: anchorItem !== null
    width: panelWidth
    height: col.implicitHeight + 2 * cut

    // focus the notes field as soon as the card opens
    onVisibleChanged: if (visible)
        Qt.callLater(() => body.forceActiveFocus())

    ChamferBox {
        glitch: true
        anchors.fill: parent
        cutTL: root.cut
        cutBR: root.cut
        pattern: true
        fillColor: root.fillColor
        lineColor: root.lineColor
    }

    Column {
        id: col
        x: root.cut + 2
        y: root.cut - 4
        width: root.panelWidth - root.cut - 14
        spacing: 8

        Text {
            width: parent.width
            text: root.taskTitle
            color: root.lineColor
            font.family: root.fontFamily
            font.pixelSize: 15
            font.bold: true
            elide: Text.ElideRight
        }
        Rectangle {
            width: parent.width + 8
            x: -4
            height: 1
            color: root.lineColor
            opacity: 0.5
        }
        Item {
            width: parent.width
            height: Math.max(60, body.implicitHeight)

            Text {
                visible: body.text === "" && !body.activeFocus
                anchors.fill: parent
                text: "notes..."
                color: "#5a5470"
                font.family: root.fontFamily
                font.pixelSize: 13
                font.italic: true
            }

            TextEdit {
                id: body
                width: parent.width
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 13
                wrapMode: TextEdit.WordWrap
                selectByMouse: true
                text: root.taskBody
                // reflect outside changes (switching tasks) without fighting the user's typing
                onTextChanged: if (text !== root.taskBody)
                    root.bodyEdited(text)
                Connections {
                    target: root
                    function onTaskBodyChanged() {
                        if (body.text !== root.taskBody)
                            body.text = root.taskBody;
                    }
                }
            }
        }
    }
}
