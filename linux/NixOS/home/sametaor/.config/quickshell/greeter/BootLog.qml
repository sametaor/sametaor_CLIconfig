import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Live system journal, newest line at the bottom
Item {
    id: root

    property var lines: []
    readonly property int maxLines: 40

    clip: true

    Process {
        running: true
        command: [Quickshell.env("SAMWAVE_JOURNALCTL") || "journalctl", "-b", "-f", "-n", "60", "-o", "short-monotonic", "--no-hostname"]
        stdout: SplitParser {
            onRead: data => {
                const next = root.lines.concat([data]);
                root.lines = next.slice(-root.maxLines);
            }
        }
    }

    Column {
        anchors.bottom: parent.bottom
        width: parent.width

        Repeater {
            model: root.lines

            Text {
                required property string modelData

                width: root.width
                text: modelData
                elide: Text.ElideRight
                color: /fail|error|fatal|denied/i.test(modelData) ? Theme.magenta : /warn/i.test(modelData) ? Theme.yellow : Theme.dim
                font.family: "monospace"
                font.pixelSize: 11
            }
        }
    }
}
