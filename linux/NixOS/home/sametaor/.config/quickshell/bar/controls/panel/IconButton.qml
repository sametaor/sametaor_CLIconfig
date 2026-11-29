import QtQuick
import qs.services

// One glyph of the quick-settings row. Click = primary action; the small chevron
// underneath unfolds that item's detail section.
Item {
    id: root

    property string icon: ""
    property bool on: true
    property bool expandable: false
    property bool expanded: false
    property color tint: on ? Theme.cyan : Theme.dim

    signal clicked
    signal expandClicked

    implicitHeight: 56

    Text {
        id: glyph
        anchors.horizontalCenter: parent.horizontalCenter
        y: 4
        text: root.icon
        color: area.containsMouse ? Theme.yellow : root.tint
        font.family: Theme.iconFont
        font.pixelSize: 28
    }

    Text {
        visible: root.expandable
        anchors.horizontalCenter: parent.horizontalCenter
        y: 38
        text: String.fromCodePoint(root.expanded ? 0xF0143 : 0xF0140)
        color: chevronArea.containsMouse || root.expanded ? Theme.yellow : Theme.dim
        font.family: Theme.iconFont
        font.pixelSize: 14

        MouseArea {
            id: chevronArea
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expandClicked()
        }
    }

    MouseArea {
        id: area
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 38
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
