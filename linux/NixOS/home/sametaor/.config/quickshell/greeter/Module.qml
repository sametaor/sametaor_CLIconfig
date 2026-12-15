import QtQuick
import qs.components
import qs.services

// Chamfered pane with a title strip; children go below the strip
ChamferBox {
    id: root

    property string title
    property real headerHeight: 52
    default property alias content: body.data
    readonly property alias body: body

    fillColor: "#b00a0612"
    lineColor: Theme.cyan
    lineWidth: 2
    pattern: true
    patternUnit: Math.max(9, Math.min(18, height / 7))

    GlitchFx {
        outlinePath: root.outline
    }

    Decode {
        x: 18
        width: parent.width - 36
        height: root.headerHeight
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 11
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        value: root.title
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: root.headerHeight * 0.58
    }

    Rectangle {
        y: root.headerHeight
        x: 1
        width: parent.width - 2
        height: 2
        color: Theme.cyan
    }

    Item {
        id: body
        y: root.headerHeight + 2
        width: parent.width
        height: parent.height - y
    }
}
