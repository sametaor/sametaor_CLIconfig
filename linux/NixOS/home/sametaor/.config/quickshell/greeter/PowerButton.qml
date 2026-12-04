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
    property bool flip: false

    width: 80
    height: 72

    Timer {
        id: disarm
        interval: 3000
        onTriggered: root.armed = false
    }

    ChamferBox {
        anchors.fill: parent
        cutTL: root.flip ? 0 : 14
        cutBR: root.flip ? 0 : 14
        cutTR: root.flip ? 14 : 0
        cutBL: root.flip ? 14 : 0
        lineWidth: 2
        lineColor: root.armed || area.containsMouse ? Theme.magenta : Theme.text
        fillColor: root.armed ? "#33F809C9" : area.containsMouse ? Theme.hoverFill : "#b00a0612"

        Text {
            anchors.centerIn: parent
            text: root.glyph
            color: root.armed ? Theme.magenta : Theme.text
            font.family: Theme.iconFont
            font.pixelSize: 38
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: -28
        visible: root.armed || area.containsMouse
        text: root.armed ? "CONFIRM " + root.label : root.label
        color: root.armed ? Theme.magenta : Theme.dim
        font.family: Theme.font
        font.pixelSize: 17
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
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
