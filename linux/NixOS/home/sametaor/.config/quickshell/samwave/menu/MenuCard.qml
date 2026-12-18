import QtQuick
import QtQuick.Shapes
import qs.components
import qs.services

// The menu's body, in design pixels. Two layouts:
//   centred - a card cut at the top-right and bottom-left: spine | MENU title over tabs, search and results
//   sidebar - poured out of the top-left corner (cut top-left and bottom-right): search, results and tabs | MENU column
// The spine / MENU column is a see-through cutout with a light tint, like the calendar flyout's spine,
// split by thin pink divider lines.
Item {
    id: root

    property bool sidebar: false
    property real sidebarHeight: 800
    property string tab: "all"
    property var results: []
    property int sel: 0
    property color fillColor: Theme.panelFill
    property real holeTint: 0.4
    property string appCat: ""
    property bool gridView: false
    property string hint: ""

    property alias query: search.text
    property alias input: search.input
    readonly property int gridCols: list.cols

    signal chosen(string id)
    signal categoryChosen(string id)
    signal gridToggled
    signal keyPressed(var event)
    signal activated(int index)
    signal hovered(int index)

    readonly property real pad: 14
    readonly property real gap: 12
    readonly property real cut: 40
    readonly property real spineW: sidebar ? 84 : 170
    readonly property real barH: 34
    readonly property real searchH: 52
    readonly property real headerH: 64
    readonly property real footerH: 22
    readonly property bool chipsOn: tab === "apps"

    width: sidebar ? 540 : 900
    height: sidebar ? sidebarHeight : 660

    // the see-through area, in card coordinates
    readonly property real holeBottom: sidebar ? height - pad - 60 : height - pad
    readonly property real holeCut: Math.round(spineW * 0.45)
    // outer corners of the cutout. Centred: the top-right cut ends level with the working panel's top edge,
    // and the bottom-left cut runs parallel to the card's own bottom-left chamfer at the same gap as the sides
    readonly property real cornerTR: sidebar ? holeCut : headerH
    readonly property real cornerBL: sidebar ? holeCut : cut + pad * Math.SQRT2 - 2 * pad

    // y of each divider between the see-through pieces: thirds, or in the sidebar 2/3 (holding MENU) and 1/3
    readonly property var dividerYs: {
        const room = holeBottom - pad;
        return sidebar ? [pad + room * 2 / 3] : [pad + room / 3, pad + room * 2 / 3];
    }
    readonly property real bigPieceH: dividerYs[0] - pad
    readonly property real gapW: 10

    readonly property real holeL: sidebar ? width - pad - spineW : pad
    readonly property real holeR: holeL + spineW

    // a divider runs straight, then 45 degrees up to the left edge - the same straight + slanted line as the spine
    function dividerPath(y) {
        return "M" + holeR + " " + y + " L" + (holeL + holeCut) + " " + y + " L" + holeL + " " + (y - holeCut);
    }
    readonly property string dividerPaths: dividerYs.map(y => dividerPath(y)).join(" ")

    // the see-through column split by thin divider lines. Outer corners are cut at the top-right and
    // bottom-left; each divider side follows the divider line at half the gap
    readonly property var holePieces: {
        const l = holeL, r = holeR, c = holeCut, h = gapW / 2;
        const ys = [pad].concat(dividerYs, [holeBottom]);
        const out = [];
        for (let k = 0; k < ys.length - 1; k++) {
            const first = k === 0, last = k === ys.length - 2;
            const top = first ? "M" + l + " " + pad + " L" + (r - root.cornerTR) + " " + pad + " L" + r + " " + (pad + root.cornerTR) : "M" + l + " " + (ys[k] - c + h) + " L" + (l + c) + " " + (ys[k] + h) + " L" + r + " " + (ys[k] + h);
            const bottom = last ? " L" + r + " " + holeBottom + " L" + (l + root.cornerBL) + " " + holeBottom + " L" + l + " " + (holeBottom - root.cornerBL) : " L" + r + " " + (ys[k + 1] - h) + " L" + (l + c) + " " + (ys[k + 1] - h) + " L" + l + " " + (ys[k + 1] - c - h);
            out.push(top + bottom + " Z");
        }
        return out;
    }
    readonly property string holePath: holePieces.join(" ")

    // where the working area sits
    readonly property real areaX: sidebar ? pad : pad + spineW + gap
    readonly property real areaW: sidebar ? width - 2 * pad - spineW - gap : width - pad - areaX
    readonly property real panelY: pad + headerH
    readonly property real inset: 12

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: root.fillColor
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            PathSvg {
                path: frame.outline + " " + root.holePath
            }
        }
    }

    Shape {
        anchors.fill: parent
        opacity: root.holeTint
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: root.fillColor
            strokeColor: "transparent"
            PathSvg {
                path: root.holePath
            }
        }
    }

    ChamferBox {
        glitch: true
        id: frame
        anchors.fill: parent
        cutTR: root.sidebar ? 0 : root.cut
        cutBL: root.sidebar ? 0 : root.cut
        cutTL: root.sidebar ? root.cut : 0
        cutBR: root.sidebar ? root.cut : 0
        pattern: true
        patternUnit: 22
        fillColor: "transparent"
        lineColor: Theme.cyan
        lineWidth: 3
        innerStripes: root.sidebar ? {
            "tl": 1
        } : {
            "tr": 2
        }
        innerStripeWidth: 3
        innerStripeGap: 7
    }

    // outline of the cutout pieces
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Qt.alpha(Theme.cyan, 0.7)
            strokeWidth: 1.5
            fillColor: "transparent"
            joinStyle: ShapePath.MiterJoin
            PathSvg {
                path: root.holePath
            }
        }
    }

    // the divider lines, in the spine's pink
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Theme.magenta
            strokeWidth: 2.5
            fillColor: "transparent"
            joinStyle: ShapePath.MiterJoin
            capStyle: ShapePath.FlatCap
            PathSvg {
                path: root.dividerPaths
            }
        }
    }

    // ---- title ----

    Decode {
        visible: !root.sidebar
        x: root.areaX
        y: root.pad
        width: root.areaW
        height: root.headerH
        leftPadding: font.letterSpacing
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        value: "MENU"
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 46
        font.letterSpacing: 8
    }

    Column {
        visible: root.sidebar
        x: root.width - root.pad - root.spineW / 2 - width / 2
        y: root.pad + root.bigPieceH / 2 - height / 2
        spacing: 6

        Repeater {
            model: ["M", "E", "N", "U"]
            delegate: Text {
                required property string modelData
                anchors.horizontalCenter: parent.horizontalCenter
                text: modelData
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 44
            }
        }
    }

    // ---- centred layout: framed working panel ----

    ChamferBox {
        visible: !root.sidebar
        x: root.areaX
        y: root.panelY
        width: root.areaW
        height: root.height - root.pad - y
        fillColor: "#33000000"
        lineColor: Theme.cyan
        lineWidth: 2
    }

    // ---- parts, placed per layout ----

    MenuTabs {
        id: tabs
        x: root.areaX + (root.sidebar ? 0 : root.inset)
        y: root.sidebar ? root.height - root.pad - height : root.panelY + root.inset
        width: root.areaW - (root.sidebar ? 0 : 2 * root.inset)
        current: root.tab
        onChosen: id => root.chosen(id)
    }

    MenuSearch {
        id: search
        x: tabs.x
        y: root.sidebar ? root.pad : tabs.y + tabs.height + 10
        width: tabs.width
        cutTL: root.sidebar ? 30 : 0
        placeholder: root.tab === "cmds" ? "RUN A COMMAND" : "SEARCH"
        showToggle: root.chipsOn
        gridOn: root.gridView
        onKeyPressed: event => root.keyPressed(event)
        onToggled: root.gridToggled()
    }

    MenuChips {
        id: chips
        x: tabs.x
        y: search.y + search.height + 8
        width: tabs.width
        visible: root.chipsOn
        current: root.appCat
        onChosen: id => root.categoryChosen(id)
    }

    MenuList {
        id: list
        x: tabs.x
        y: search.y + search.height + 10 + (root.chipsOn ? chips.height + 8 : 0)
        width: tabs.width
        height: (root.sidebar ? tabs.y - 10 : root.height - root.pad - root.inset) - root.footerH - y
        results: root.results
        sel: root.sel
        emoji: root.tab === "emoji"
        icons: root.chipsOn && root.gridView
        onActivated: i => root.activated(i)
        onHovered: i => root.hovered(i)
    }

    Text {
        x: tabs.x
        y: list.y + list.height + 2
        width: tabs.width
        height: root.footerH - 2
        verticalAlignment: Text.AlignVCenter
        text: root.hint
        color: Theme.dim
        elide: Text.ElideRight
        font.family: Theme.font
        font.pixelSize: 11
        font.letterSpacing: 1
    }
}
