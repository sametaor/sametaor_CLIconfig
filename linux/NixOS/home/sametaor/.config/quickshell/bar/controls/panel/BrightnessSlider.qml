import QtQuick
import qs.components
import qs.services

// Sun glyph + a bar with a chamfered right end and a hatched start, as in the concept.
Item {
    id: root

    property real value: 0              // 0..1

    signal moved(real value)

    implicitHeight: 34

    Text {
        id: sun
        anchors.verticalCenter: parent.verticalCenter
        text: String.fromCodePoint(0xF00E0)
        color: Theme.cyan
        font.family: Theme.iconFont
        font.pixelSize: 26
    }

    Item {
        id: track
        anchors.left: sun.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: 26

        ChamferBox {
            anchors.fill: parent
            cutBR: 10
            fillColor: "transparent"
            lineColor: Theme.cyan
            lineWidth: 2
        }

        Rectangle {
            x: 4
            y: 4
            width: Math.max(0, (track.width - 8) * root.value)
            height: track.height - 8
            color: Theme.cyan
            opacity: 0.85

            Hatch {
                width: Math.min(parent.width, 14)
                height: parent.height
                color: Theme.panelFill
                step: 5
                lineWidth: 1
            }
        }

        MouseArea {
            anchors.fill: parent
            preventStealing: true
            cursorShape: Qt.PointingHandCursor
            onPressed: mouse => root.moved(Math.max(0, Math.min(1, (mouse.x - 4) / (width - 8))))
            onPositionChanged: mouse => {
                if (pressed)
                    root.moved(Math.max(0, Math.min(1, (mouse.x - 4) / (width - 8))));
            }
        }
    }
}
