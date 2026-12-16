import QtQuick
import Quickshell
import qs.components
import qs.services

// Opens under the tag name: ten workspaces as a 5x2 grid of thumbnails. Click one to go there.
// On mango (9 tags) cell 10 is tag 1 again. Fixed size, hanging from `target`'s top-right.
PopupWindow {
    id: root

    property Item target: null

    readonly property real designWidth: 386.5
    // the bottom margin equals the side margins (pad)
    readonly property real designHeight: 38 + 2 * cellH + gap + pad
    readonly property real lineWidth: 3
    readonly property real pad: 14
    readonly property real gap: 5
    readonly property real cellW: (designWidth - 2 * pad - 4 * gap) / 5
    readonly property real cellH: 46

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
        if (visible)
            Compositor.refresh();
        else
            closedAt = Date.now();
    }

    ScaledItem {
        id: scaled
        designWidth: root.designWidth
        designHeight: root.designHeight

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: root.visible = false

            // outline drawn inset by half a line so none of it is clipped by the window
            ChamferBox {
                glitch: true
                anchors.fill: parent
                anchors.margins: root.lineWidth / 2
                cutTL: 20
                cutBR: 20
                pattern: true
                patternUnit: 14
                fillColor: Theme.panelFill
                lineColor: Theme.cyan
                lineWidth: root.lineWidth
            }

            Decode {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 9
                value: "WORKSWITCHER"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 14
                font.letterSpacing: 1
            }

            Repeater {
                model: Compositor.switcherCount

                delegate: WorkspaceThumb {
                    required property int index
                    x: root.pad + (index % 5) * (root.cellW + root.gap)
                    y: 38 + Math.floor(index / 5) * (root.cellH + root.gap)
                    width: root.cellW
                    height: root.cellH
                    cell: index + 1
                    target: Compositor.switcherTarget(index + 1)
                    onClicked: {
                        Compositor.view(target);
                        root.visible = false;
                    }
                }
            }
        }
    }
}
