import QtQuick
import qs.components
import qs.services

// Headlines, one per row, with a hatched strip down the left side
ChamferBox {
    id: root

    property var headlines: []
    readonly property real strip: 50
    readonly property real headerHeight: 100
    readonly property real rowHeight: 88

    property real cut: 22
    property real bigCut: 66
    cutTL: bigCut
    cutBR: cut
    lineWidth: 2
    lineColor: Theme.cyan
    fillColor: "#b00a0612"

    Hatch {
        x: 2
        y: 76
        width: root.strip - 2
        height: 243
        color: "#8836F8EC"
        step: 9
        lineWidth: 1.5
    }

    Rectangle {
        x: root.strip
        y: Math.max(0, root.bigCut - root.strip)
        width: 2
        height: parent.height - y
        color: Theme.cyan
    }

    Text {
        x: root.strip + 2
        width: parent.width - root.strip - 2
        height: root.headerHeight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "NEWS"
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 40
    }

    Text {
        x: root.strip + 2
        y: root.headerHeight
        width: parent.width - root.strip - 2
        height: 60
        visible: root.headlines.length === 0
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "NO HEADLINES"
        color: Theme.dim
        font.family: Theme.font
        font.pixelSize: 18
    }

    Repeater {
        model: Math.min(root.headlines.length, Math.floor((root.height - root.headerHeight) / root.rowHeight))

        Item {
            required property int index
            x: root.strip + 2
            y: root.headerHeight + index * root.rowHeight
            width: root.width - x
            height: root.rowHeight

            Rectangle {
                width: parent.width
                height: 2
                color: Theme.cyan
            }

            Text {
                anchors.fill: parent
                anchors.margins: 14
                anchors.topMargin: 12
                text: root.headlines[parent.index]
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 16
                wrapMode: Text.WordWrap
                maximumLineCount: 4
                elide: Text.ElideRight
            }
        }
    }
}
