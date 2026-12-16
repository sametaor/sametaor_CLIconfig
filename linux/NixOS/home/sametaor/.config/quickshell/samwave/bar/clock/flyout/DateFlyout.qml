import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.services
import qs.components

// Opens under the clock: TO-DO list | slanted spine | MONTH calendar, all inside
// one card chamfered on the top-right and bottom-left.
PopupWindow {
    id: root

    Component.onCompleted: Modules.register("clock", () => root.toggle())

    property Item target: null
    // px below the clock item's bottom edge
    property real gap: 4
    // px between the clock text row and the bar box's bottom-left corner
    property real boxInset: 5
    property real padding: 10

    // Fixed widths, so the popup's size is known before its first commit
    // (some compositors never resize a popup afterwards).
    readonly property real todoW: 190
    readonly property real spineW: 44
    readonly property real calW: 330

    property color lineColor: "#36F8EC"
    property color stripeColor: "#f809c9"
    property color fillColor: "#f00a0612"
    property real cardCut: 28
    // 0 = see-through cutout in the spine, higher = translucent tint
    property real spineFillOpacity: 0.5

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
    readonly property real designW: todoW + spineW + calW + 2 * padding
    readonly property real designH: body.implicitHeight + 2 * padding

    implicitWidth: scaled.width
    implicitHeight: scaled.height

    // Top-left corner hangs from the clock box's bottom-left corner. Anchor margins
    // shrink the rectangle when positive, so the offsets are applied as a negative
    // left margin and extra rectangle height instead.
    anchor.item: target
    anchor.edges: Edges.Bottom | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.Slide
    anchor.rect.x: 0
    anchor.rect.y: 0
    anchor.rect.width: target ? target.width : 1
    anchor.rect.height: (target ? target.height : 1) + gap
    anchor.margins.left: -boxInset * Ui.scale

    onVisibleChanged: {
        Popups.sync(root);
        if (!visible) {
            closedAt = Date.now();
            todo.selectedIndex = -1;
            detail.anchorItem = null;
            cal.goToday();
        }
    }

    // The spine's silhouette in this window's coordinates (body is offset by `padding`);
    // it follows the spine Shape's own outline, so the hole in the card can't drift from it.
    readonly property string spineHolePath: {
        const left = padding + todoW, right = left + spineW;
        const top = padding + spine.y, bottom = top + spine.height, c = spine.notch;
        return "M" + left + " " + top + " L" + (right - c) + " " + top + " L" + right + " " + (top + c) + " L" + right + " " + bottom + " L" + (left + c) + " " + bottom + " L" + left + " " + (bottom - c) + " Z";
    }

    ScaledItem {
        id: scaled
        designWidth: root.designW
        designHeight: root.designH

        // Card background; the spine shape is cut out with the even-odd rule.
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: root.fillColor
                strokeColor: "transparent"
                fillRule: ShapePath.OddEvenFill
                PathSvg {
                    path: cardFrame.outline + " " + root.spineHolePath
                }
            }
        }

        // translucent tint over the spine cutout
        Shape {
            anchors.fill: parent
            visible: root.spineFillOpacity > 0
            opacity: root.spineFillOpacity
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: root.fillColor
                strokeColor: "transparent"
                PathSvg {
                    path: root.spineHolePath
                }
            }
        }

        // card outline plus the echo lines inside the two chamfers
        ChamferBox {
            glitch: true
            id: cardFrame
            anchors.fill: parent
            cutTR: root.cardCut
            cutBL: root.cardCut
            pattern: true
            fillColor: "transparent"
            lineColor: root.lineColor
            lineWidth: 3
            innerStripes: ({
                    "bl": 2,
                    "tr": 1
                })
            innerStripeWidth: 3
            innerStripeGap: 7
        }

        Item {
            id: body
            x: root.padding
            y: root.padding
            implicitWidth: cal.x + cal.width
            implicitHeight: cal.implicitHeight
            clip: true

            TodoPanel {
                id: todo
                dateKey: cal.selectedKey
                width: root.todoW
                height: cal.implicitHeight
                // outer frame edges land on the spine's top-left apex and bottom-left corner
                frameTop: spine.y - 1.5
                frameBottom: clockFrame.topY + 1.5
                clockBottom: spine.y + spine.height
                clockCenterX: (clockFrame.xL + clockFrame.xR + clockFrame.slantRun / 2) / 2
                lineColor: root.lineColor
                onTaskClicked: (index, buttonItem) => {
                    if (index === -1 || !buttonItem) {
                        detail.anchorItem = null;
                        return;
                    }
                    detail.anchorItem = buttonItem;
                    detail.taskTitle = todo.tasks[index].title;
                    detail.taskBody = todo.tasks[index].body;
                }
                onTaskChanged: {
                    if (todo.selectedIndex === -1)
                        detail.anchorItem = null;
                }
            }

            // Frame around the clock, growing out of the TO-DO frame's bottom edge.
            //  - right side: parallel to the spine's bottom diagonal, pulled left so the
            //    perpendicular gap equals the straight TO-DO/spine gap (so the shared
            //    divider `topY` sits lower than a plain horizontal offset would put it)
            //  - bottom-left: 45° cut parallel to the card's own bottom-left chamfer
            Shape {
                id: clockFrame
                readonly property real xL: todo.x + todo.frameLeft + 1.5
                readonly property real xR: todo.x + todo.frameRight - 1.5
                readonly property real run: spine.notch
                readonly property real rise: spine.notch
                // straight gap between the TO-DO frame and the spine
                readonly property real gapC: spine.x - xR
                // horizontal offset giving that gap measured perpendicular to the diagonal (-1px: reads wider on screen otherwise)
                readonly property real h: (gapC - 1) * Math.hypot(rise, run) / rise
                readonly property real botY: spine.y + spine.height
                readonly property real topY: botY - rise + (h - gapC) * rise / run
                readonly property real slantRun: (botY - topY) * run / rise
                // the card's chamfer is y - x = const (same in body and window coordinates); ours is parallel, gapC away
                readonly property real edgeGap: root.padding + xL
                readonly property real dGap: root.designH - root.cardCut - edgeGap * Math.SQRT2
                readonly property real cutY: Math.min(botY, Math.max(topY, xL + dGap))
                readonly property real cutX: xL + (botY - cutY)
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: root.lineColor
                    strokeWidth: 3
                    fillColor: "transparent"
                    joinStyle: ShapePath.MiterJoin
                    PathSvg {
                        path: "M" + clockFrame.xL + " " + clockFrame.topY + " L" + clockFrame.xR + " " + clockFrame.topY + " L" + (clockFrame.xR + clockFrame.slantRun) + " " + clockFrame.botY + " L" + clockFrame.cutX + " " + clockFrame.botY + " L" + clockFrame.xL + " " + clockFrame.cutY + " L" + clockFrame.xL + " " + clockFrame.topY
                    }
                }
            }

            // Divider: straight sides, 45 degree cuts at the top-right and bottom-left (like the card's
            // own corners). Bounded to the calendar's grid frame, with the 3px stroke inset by 1.5px
            // so its outer edge lands on the frame's outer edge. The right edge starts level with the
            // calendar's top, the left edge runs on up to the card's top line.
            Shape {
                id: spine
                x: todo.x + todo.width
                readonly property real frameTopY: cal.gridTopY - cal.frameGap + 1.5
                readonly property real notch: cal.gridStartY - frameTopY
                y: frameTopY - notch
                width: root.spineW
                height: cal.gridTopY + cal.gridHeight + cal.frameGap - 1.5 - spine.y
                readonly property var stripeOffsets: [1, 2, 3]
                // vertical distance between neighbouring stripes
                readonly property real stripeGap: 9.5

                // Stripes copy the top-right cut at an even pitch, edge to edge. Declared
                // before the outline so the border paints over their ends.
                ShapePath {
                    strokeColor: root.stripeColor
                    strokeWidth: 3
                    fillColor: "transparent"
                    capStyle: ShapePath.FlatCap
                    PathSvg {
                        path: spine.stripeOffsets.map(n => {
                            const d = spine.stripeGap * n - (spine.width - spine.notch);
                            return "M" + Math.max(0, -d) + " " + Math.max(0, d) + " L" + (spine.width + 1) + " " + (spine.width + 1 + d);
                        }).join(" ")
                    }
                }
                ShapePath {
                    strokeColor: root.lineColor
                    strokeWidth: 3
                    fillColor: "transparent"
                    joinStyle: ShapePath.MiterJoin
                    PathSvg {
                        path: "M0 0 L" + (spine.width - spine.notch) + " 0 L" + spine.width + " " + spine.notch + " L" + spine.width + " " + spine.height + " L" + spine.notch + " " + spine.height + " L0 " + (spine.height - spine.notch) + " Z"
                    }
                }
            }

            CalendarPanel {
                id: cal
                x: spine.x + spine.width
                width: root.calW
                lineColor: root.lineColor
            }
        }

        // Task detail card, placed beside the selected task. A plain Item rather than a second
        // popup: two exclusive input grabs made the notes field lose focus after each keystroke.
        // Clamped to the card's right/bottom edge.
        TaskDetailFlyout {
            id: detail
            lineColor: root.lineColor
            x: {
                if (!detail.anchorItem)
                    return 0;
                const p = detail.anchorItem.mapToItem(body, 0, detail.anchorItem.height);
                return Math.min(body.x + p.x + detail.gap, root.designW - detail.width - 4);
            }
            y: {
                if (!detail.anchorItem)
                    return 0;
                const p = detail.anchorItem.mapToItem(body, 0, detail.anchorItem.height);
                return Math.min(body.y + p.y + detail.gap, root.designH - detail.height - 4);
            }
            onBodyEdited: text => todo.updateBody(todo.selectedIndex, text)
        }
    }
}
