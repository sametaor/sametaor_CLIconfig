import QtQuick
import Quickshell
import qs.components
import qs.services

// Click once to arm, again within 3 s to run
Item {
    id: root

    property string glyph
    property string label
    property var command: []
    property bool armed: false

    width: 130
    height: 112

    Timer {
        id: disarm
        interval: 3000
        onTriggered: root.armed = false
    }

    ChamferBox {
        id: box
        width: parent.width
        height: 84
        cutTL: 14
        cutBR: 14
        lineWidth: 2
        lineColor: root.armed || area.containsMouse ? Theme.magenta : Theme.cyan
        fillColor: root.armed ? "#33F809C9" : area.containsMouse ? Theme.hoverFill : Theme.tileFill

        Text {
            anchors.centerIn: parent
            text: root.glyph
            color: root.armed ? Theme.magenta : Theme.text
            font.family: Theme.iconFont
            font.pixelSize: 40
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: box.height + 10
        text: root.armed ? "CONFIRM" : root.label
        color: root.armed ? Theme.magenta : Theme.dim
        font.family: Theme.font
        font.pixelSize: 17
        font.bold: root.armed
    }

    MouseArea {
        id: area
        anchors.fill: box
        hoverEnabled: true
        onClicked: {
            if (!root.armed) {
                root.armed = true;
                disarm.restart();
                return;
            }
            Quickshell.execDetached(root.command);
        }
    }
}
