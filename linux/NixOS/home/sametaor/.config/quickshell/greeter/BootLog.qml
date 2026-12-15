import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Live system journal filling a chamfered pane, newest line at the bottom.
// cutTR and cutBL describe the pane's cut corners so the text stays inside them.
Item {
    id: root

    property real cutTR: 0
    property real cutBL: 0
    property var lines: []

    readonly property real margin: 11
    readonly property real rowHeight: 13
    readonly property int rowCount: Math.floor((height - 2 * margin) / rowHeight)
    readonly property var shown: lines.slice(-rowCount)

    Process {
        running: true
        command: [Quickshell.env("SAMWAVE_JOURNALCTL") || "journalctl", "-b", "-f", "-n", "300", "-a", "-p", "debug", "-o", "short-monotonic", "--no-hostname", "--no-pager"]
        stdout: SplitParser {
            onRead: data => {
                root.lines = root.lines.concat([data]).slice(-400);
            }
        }
    }

    Repeater {
        model: root.shown

        Text {
            id: row
            required property int index
            required property string modelData

            // row index counted from the bottom, so new lines push the old ones up
            readonly property real rowTop: root.height - root.margin - (root.shown.length - index) * root.rowHeight
            readonly property real rowLeft: Math.max(root.margin, rowTop + root.rowHeight - (root.height - root.cutBL) + 4)
            readonly property real rowRight: Math.min(root.width - root.margin, root.width - root.cutTR + rowTop - 4)

            x: rowLeft
            y: rowTop
            width: Math.max(0, rowRight - rowLeft)
            visible: rowTop >= root.margin
            text: modelData
            elide: Text.ElideRight
            color: /fail|error|fatal|denied|crit|alert|emerg/i.test(modelData) ? Theme.magenta : /warn/i.test(modelData) ? Theme.yellow : Theme.cyan
            font.family: Theme.ttyFont
            font.pixelSize: 11
        }
    }
}
