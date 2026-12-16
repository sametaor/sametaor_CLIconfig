import QtQuick
import Quickshell
import qs.components
import qs.services

// Opens under the resource meter: CPU, memory and network as bars with their numbers.
// Fixed size, hanging from `target` (its top-right corner).
PopupWindow {
    id: root

    Component.onCompleted: Modules.register("system", () => root.toggle())

    property Item target: null

    // live values, bound by SysMon
    property real cpu: 0                // 0..1
    property real tempC: 0
    property real ram: 0                // 0..1
    property real memUsedKb: 0
    property real memTotalKb: 0
    property real rxRate: 0             // bytes/s
    property real txRate: 0
    property real netPeak: 1e6          // bytes/s that fills the network bar

    readonly property real designWidth: 320
    readonly property real designHeight: 194
    readonly property real lineWidth: 3

    function rate(b) {
        return b >= 1e6 ? (b / 1e6).toFixed(1) + " MB/s" : Math.round(b / 1e3) + " KB/s";
    }
    function gb(kb) {
        return (kb / 1048576).toFixed(1);
    }

    property double closedAt: 0
    function toggle() {
        if (visible) {
            visible = false;
            return;
        }
        if (Date.now() - closedAt < 250)
            return;
        visible = true;
    }

    visible: false
    color: "transparent"
    grabFocus: true
    implicitWidth: scaled.width
    implicitHeight: scaled.height

    anchor.item: target
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left
    anchor.adjustment: PopupAdjustment.Slide

    onVisibleChanged: {
        Popups.sync(root);
        if (!visible)
            closedAt = Date.now();
    }

    // one metric: glyph, label + detail line, bar
    component MeterRow: Item {
        property int glyph: 0
        property string label: ""
        property string detail: ""
        property real value: 0
        property color accent: Theme.cyan

        width: parent.width
        height: 40

        Text {
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            horizontalAlignment: Text.AlignHCenter
            text: String.fromCodePoint(glyph)
            color: accent
            font.family: Theme.iconFont
            font.pixelSize: 22
        }
        Text {
            x: 44
            y: 0
            text: label
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 10
            font.letterSpacing: 1
        }
        Text {
            y: 0
            anchors.right: parent.right
            text: detail
            color: Theme.yellow
            font.family: Theme.font
            font.pixelSize: 10
        }
        MeterBar {
            x: 44
            y: 15
            width: parent.width - 44
            height: 22
            value: parent.value
            accent: parent.accent
        }
    }

    ScaledItem {
        id: scaled
        designWidth: root.designWidth
        designHeight: root.designHeight

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: root.visible = false

            // the outline is drawn inset by half a line so none of it is clipped by the window
            ChamferBox {
                glitch: true
                anchors.fill: parent
                anchors.margins: root.lineWidth / 2
                cutTL: 24
                cutBR: 24
                pattern: true
                fillColor: Theme.panelFill
                lineColor: Theme.cyan
                lineWidth: root.lineWidth
            }

            Decode {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 9
                value: "SYSTEM"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 14
                font.letterSpacing: 1
            }

            Column {
                x: 22
                y: 40
                width: root.designWidth - 44
                spacing: 4

                MeterRow {
                    glyph: 0xF061A
                    label: "CPU"
                    detail: Math.round(root.cpu * 100) + "%" + (root.tempC > 0 ? "  " + Math.round(root.tempC) + "°C" : "")
                    value: root.cpu
                    accent: root.cpu > 0.85 ? Theme.magenta : Theme.cyan
                }
                MeterRow {
                    glyph: 0xF035B
                    label: "MEMORY"
                    detail: root.gb(root.memUsedKb) + " / " + root.gb(root.memTotalKb) + " GB"
                    value: root.ram
                    accent: root.ram > 0.9 ? Theme.magenta : Theme.cyan
                }
                MeterRow {
                    glyph: 0xF04E1
                    label: "NETWORK"
                    detail: "↓ " + root.rate(root.rxRate) + "  ↑ " + root.rate(root.txRate)
                    value: Math.min(1, Math.max(root.rxRate, root.txRate) / root.netPeak)
                }
            }
        }
    }
}
