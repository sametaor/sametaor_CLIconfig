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
    readonly property bool active: Compositor.activeId === target
    readonly property bool urgent: Compositor.urgent(target)
    readonly property var wins: Compositor.windows(target)
    readonly property var rects: Layout.rects(wins, Compositor.layoutOf(target))
    readonly property real inset: 3
    readonly property real cut: 9

    // cut corners per cell, row by row
    readonly property var shapes: ["tl br", "tr bl", "tl tr", "tl br", "tr bl", "tr bl", "tl br", "bl br", "tr bl", "tl br"]
    readonly property string shape: shapes[(cell - 1) % 10]

    signal clicked

    ChamferBox {
        anchors.fill: parent
        cutTL: root.shape.includes("tl") ? root.cut : 0
        cutTR: root.shape.includes("tr") ? root.cut : 0
        cutBL: root.shape.includes("bl") ? root.cut : 0
        cutBR: root.shape.includes("br") ? root.cut : 0
        lineWidth: 1.5
        fillColor: root.active ? "#26FEF709" : (area.containsMouse ? Theme.hoverFill : Theme.tileFill)
        lineColor: root.urgent ? Theme.yellow : (root.active ? Theme.yellow : (area.containsMouse || root.wins.length > 0 ? Theme.cyan : "#5536F8EC"))
    }

    Repeater {
        model: root.rects

        delegate: ChamferBox {
            id: win
            required property var modelData
            readonly property real area: root.width - 2 * root.inset
            readonly property real wc: Math.min(root.cut - 3, width / 3, height / 3)

            x: root.inset + modelData.x * area
            y: root.inset + modelData.y * (root.height - 2 * root.inset)
            width: Math.max(4, modelData.w * area - 1.5)
            height: Math.max(4, modelData.h * (root.height - 2 * root.inset) - 1.5)
            cutTL: root.shape.includes("tl") ? wc : 0
            cutTR: root.shape.includes("tr") ? wc : 0
            cutBL: root.shape.includes("bl") ? wc : 0
            cutBR: root.shape.includes("br") ? wc : 0
            lineWidth: 1
            fillColor: modelData.focused ? "#33F809C9" : "#1436F8EC"
            lineColor: modelData.focused ? Theme.magenta : Theme.cyan

            AppIcon {
                anchors.centerIn: parent
                visible: Math.min(win.width, win.height) >= 14
                appId: win.modelData.appId
                implicitSize: Math.min(14, Math.min(win.width, win.height) - 6)
                width: implicitSize
                height: implicitSize
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
