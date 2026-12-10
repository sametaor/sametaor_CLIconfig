import QtQuick
import QtQuick.Shapes
import qs.components
import qs.services

// One result: icon box, slanted divider, title and detail, kind (or the action when selected).
ChamferBox {
    id: root

    property var item: null
    property bool selected: false

    signal clicked
    signal moved

    readonly property var labels: ({
            "app": "APP",
            "win": "WIN",
            "proc": "PROC",
            "emoji": "EMOJI",
            "calc": "CALC",
            "cmd": "CMD"
        })
    readonly property real iconW: 56

    height: 54
    cutTR: 10
    cutBL: 10
    fillColor: selected ? Theme.hoverFill : Theme.tileFill
    lineColor: selected ? Theme.yellow : Qt.alpha(Theme.cyan, 0.5)
    lineWidth: selected ? 2 : 1

    MenuIcon {
        x: 0
        width: root.iconW
        height: root.height
        item: root.item
        glyphColor: root.selected ? Theme.yellow : Theme.cyan
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.lineColor
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: "M" + root.iconW + " 0 L" + root.iconW + " " + (root.height - 16) + " L" + (root.iconW + 16) + " " + root.height
            }
        }
    }

    Text {
        id: kindText
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        text: root.selected ? Launcher.verb(root.item, false) : (root.labels[root.item.kind] || "")
        color: root.selected ? Theme.yellow : Theme.dim
        font.family: Theme.font
        font.pixelSize: 12
        font.letterSpacing: 1
    }

    Text {
        id: title
        x: root.iconW + 12
        y: sub.text === "" ? (root.height - height) / 2 : 6
        width: root.width - x - kindText.width - 32
        text: root.item.title
        color: root.selected ? Theme.yellow : Theme.text
        elide: Text.ElideRight
        font.family: Theme.font
        font.pixelSize: 17
    }

    Text {
        id: sub
        x: title.x
        y: 30
        width: title.width
        text: root.item.sub
        color: Theme.dim
        elide: Text.ElideRight
        font.family: Theme.font
        font.pixelSize: 12
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: root.moved()
        onClicked: root.clicked()
    }
}
