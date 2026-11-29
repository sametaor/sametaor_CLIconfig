import QtQuick
import qs.services

// Square glyph button. Destructive ones (`confirm`) need a second click within 3 s.
Rectangle {
    id: root

    property string icon: ""
    property bool confirm: false
    property bool armed: false

    signal triggered

    width: 26
    height: 22
    color: area.containsMouse ? Theme.hoverFill : "transparent"
    border.width: 1
    border.color: armed ? Theme.magenta : Theme.cyan

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: root.armed ? Theme.magenta : Theme.cyan
        font.family: Theme.iconFont
        font.pixelSize: 13
    }

    Timer {
        id: disarm
        interval: 3000
        onTriggered: root.armed = false
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.confirm && !root.armed) {
                root.armed = true;
                disarm.restart();
                return;
            }
            root.armed = false;
            root.triggered();
        }
    }
}
