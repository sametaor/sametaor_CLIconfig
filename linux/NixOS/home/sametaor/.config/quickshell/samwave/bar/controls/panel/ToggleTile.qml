import QtQuick
import qs.components
import qs.services

// A quick-settings tile: glyph, name and state text. Yellow while on.
Item {
    id: root

    property string icon: ""
    property string label: ""
    property string status: ""
    property bool on: false
    property bool available: true
    property bool expandable: false
    property bool expanded: false

    signal clicked
    signal expandClicked

    implicitHeight: 52
    opacity: available ? 1 : 0.4

    ChamferBox {
        anchors.fill: parent
        cutTR: 10
        cutBL: 10
        fillColor: area.containsMouse ? Theme.hoverFill : (root.on ? "#26FEF709" : Theme.tileFill)
        lineColor: root.on ? Theme.yellow : Theme.cyan
    }

    Text {
        x: 12
        y: 8
        text: root.icon
        color: root.on ? Theme.yellow : Theme.cyan
        font.family: Theme.iconFont
        font.pixelSize: 16
    }

    Text {
        x: 12
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 7
        width: parent.width - 20
        text: root.label
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 11
        elide: Text.ElideRight
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 14
        y: 9
        text: root.status
        color: root.on ? Theme.yellow : Theme.dim
        font.family: Theme.font
        font.pixelSize: 10
    }

    // chevron that unfolds the tile's detail section
    Text {
        visible: root.expandable
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 7
        text: root.expanded ? "󰅃" : "󰅀"
        color: chevronArea.containsMouse ? Theme.yellow : Theme.cyan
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

    ButtonFx {
        source: area
        enabled: root.available
        hoverScale: 1.02
        pressScale: 0.95
    }

    MouseArea {
        id: area
        z: -1
        anchors.fill: parent
        enabled: root.available
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
