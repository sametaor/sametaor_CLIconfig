import QtQuick
import qs.components
import qs.services
import "layout.js" as Layout

// One workspace in the switcher: a sketch of the windows on it, filling the box. The box
// corners follow the concept (mirrored about the middle column, the middle pair forming
// an octagon); windows are cut at the same corners and carry their app icon.
Item {
    id: root

    property int cell: 1                // 1..10, picks the corner shape
    property int target: 1              // the workspace/tag this cell switches to
    property real k: 1                  // size factor: 1 in the popup, larger in the full-screen overview
    property bool picked: false         // keyboard selection in the overview
    property bool showNumber: false
    property bool sketch: true          // draw the window sketch (off while a real screenshot covers the cell)
    readonly property bool active: Compositor.activeId === target
    readonly property bool urgent: Compositor.urgent(target)
    readonly property var wins: Compositor.windows(target)
    readonly property var rects: Layout.rects(wins, Compositor.layoutOf(target))
    readonly property real inset: 3 * k
    readonly property real cut: 9 * k

    readonly property string shape: Layout.shapeOf(cell)

    signal clicked
    signal entered

    ChamferBox {
        glitch: true
        anchors.fill: parent
        cutTL: root.shape.includes("tl") ? root.cut : 0
        cutTR: root.shape.includes("tr") ? root.cut : 0
        cutBL: root.shape.includes("bl") ? root.cut : 0
        cutBR: root.shape.includes("br") ? root.cut : 0
        lineWidth: 1.5 * root.k
        fillColor: root.active ? "#26FEF709" : (area.containsMouse ? Theme.hoverFill : Theme.tileFill)
        lineColor: root.picked ? Theme.magenta : root.urgent ? Theme.yellow : (root.active ? Theme.yellow : (area.containsMouse || root.wins.length > 0 ? Theme.cyan : "#5536F8EC"))
    }

    Repeater {
        model: root.sketch ? root.rects : []

        delegate: ChamferBox {
            id: win
            required property var modelData
            readonly property real area: root.width - 2 * root.inset
            readonly property real wc: Math.min(root.cut - 3 * root.k, width / 3, height / 3)

            x: root.inset + modelData.x * area
            y: root.inset + modelData.y * (root.height - 2 * root.inset)
            width: Math.max(4, modelData.w * area - 1.5)
            height: Math.max(4, modelData.h * (root.height - 2 * root.inset) - 1.5)
            cutTL: root.shape.includes("tl") ? wc : 0
            cutTR: root.shape.includes("tr") ? wc : 0
            cutBL: root.shape.includes("bl") ? wc : 0
            cutBR: root.shape.includes("br") ? wc : 0
            lineWidth: root.k
            fillColor: modelData.focused ? "#33F809C9" : "#1436F8EC"
            lineColor: modelData.focused ? Theme.magenta : Theme.cyan

            AppIcon {
                anchors.centerIn: parent
                visible: Math.min(win.width, win.height) >= 14 * root.k
                appId: win.modelData.appId
                implicitSize: Math.min(14 * root.k, Math.min(win.width, win.height) - 6 * root.k)
                width: implicitSize
                height: implicitSize
            }
        }
    }

    Text {
        visible: root.showNumber
        x: root.inset + 8
        y: root.inset + 4
        text: root.cell
        color: root.active ? Theme.yellow : Theme.cyan
        font.family: Theme.font
        font.pixelSize: 11 * root.k
        font.bold: true
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: if (containsMouse)
            root.entered()
        onClicked: root.clicked()
    }
}
