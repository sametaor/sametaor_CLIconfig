import QtQuick
import qs.components
import qs.services

// One line of a detail section: optional glyph, text, right-aligned detail. Yellow when marked.
Rectangle {
    id: root

    property string icon: ""
    property string text: ""
    property string detail: ""
    property bool marked: false
    property bool clickable: true

    signal clicked

    implicitHeight: 26
    color: area.containsMouse && clickable ? Theme.hoverFill : (marked ? "#26FEF709" : "transparent")
    border.width: 1
    border.color: marked ? Theme.yellow : "#4036F8EC"
    opacity: enabled ? 1 : 0.4

    Text {
        id: glyph
        visible: root.icon !== ""
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        color: root.marked ? Theme.yellow : Theme.cyan
        font.family: Theme.iconFont
        font.pixelSize: 14
    }

    Decode {
        anchors.left: glyph.visible ? glyph.right : parent.left
        anchors.leftMargin: 8
        anchors.right: meta.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        value: root.text
        color: root.marked ? Theme.yellow : Theme.text
        font.family: Theme.font
        font.pixelSize: 12
        elide: Text.ElideRight
    }

    Text {
        id: meta
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: root.detail
        color: Theme.dim
        font.family: Theme.font
        font.pixelSize: 10
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.clickable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
