import QtQuick
import qs.components
import qs.services

// The results as rows, or as a grid of tiles (emoji, or app icons when `icons` is set).
Item {
    id: root

    property var results: []
    property int sel: 0
    property bool emoji: false
    property bool icons: false
    readonly property bool grid: emoji || icons

    readonly property real cellMinW: emoji ? 58 : 98
    readonly property real cellH: emoji ? 58 : 92
    readonly property int cols: Math.max(1, Math.floor(width / cellMinW))
    readonly property real captionH: emoji ? 26 : 0

    signal activated(int index)
    signal hovered(int index)

    onSelChanged: {
        if (grid)
            tiles.positionViewAtIndex(sel, GridView.Contain);
        else
            rows.positionViewAtIndex(sel, ListView.Contain);
    }

    ListView {
        id: rows
        anchors.fill: parent
        visible: !root.grid
        clip: true
        spacing: 6
        model: root.grid ? [] : root.results
        boundsBehavior: Flickable.StopAtBounds

        delegate: MenuRow {
            required property var modelData
            required property int index

            width: ListView.view.width
            item: modelData
            selected: root.sel === index
            onMoved: root.hovered(index)
            onClicked: root.activated(index)
        }
    }

    GridView {
        id: tiles
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: parent.height - root.captionH
        visible: root.grid
        clip: true
        cellWidth: width / root.cols
        cellHeight: root.cellH
        model: root.grid ? root.results : []
        boundsBehavior: Flickable.StopAtBounds

        delegate: Item {
            id: cell

            required property var modelData
            required property int index
            readonly property bool on: root.sel === index

            width: tiles.cellWidth
            height: tiles.cellHeight

            ChamferBox {
                anchors.fill: parent
                anchors.margins: 3
                cutTR: 8
                cutBL: 8
                fillColor: cell.on ? Theme.hoverFill : Theme.tileFill
                lineColor: cell.on ? Theme.yellow : Qt.alpha(Theme.cyan, 0.4)
                lineWidth: cell.on ? 2 : 1

                MenuIcon {
                    x: 0
                    y: root.emoji ? 0 : 6
                    width: parent.width
                    height: root.emoji ? parent.height : 46
                    item: cell.modelData
                    iconSize: root.emoji ? 30 : 40
                    glyphColor: cell.on ? Theme.yellow : Theme.cyan
                }

                Text {
                    visible: !root.emoji
                    x: 6
                    y: 54
                    width: parent.width - 12
                    horizontalAlignment: Text.AlignHCenter
                    text: cell.modelData.title
                    color: cell.on ? Theme.yellow : Theme.text
                    elide: Text.ElideRight
                    font.family: Theme.font
                    font.pixelSize: 12
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: root.hovered(cell.index)
                onClicked: root.activated(cell.index)
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: root.captionH
        visible: root.emoji && root.results.length > 0
        verticalAlignment: Text.AlignVCenter
        text: root.results[root.sel] ? root.results[root.sel].title.toUpperCase() + "   ·   " + root.results.length + " EMOJI" : ""
        color: Theme.yellow
        elide: Text.ElideRight
        font.family: Theme.font
        font.pixelSize: 14
        font.letterSpacing: 2
    }

    Decode {
        anchors.centerIn: parent
        visible: root.results.length === 0
        value: "NOTHING FOUND"
        color: Theme.dim
        font.family: Theme.font
        font.pixelSize: 16
        font.letterSpacing: 2
    }
}
