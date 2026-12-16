import QtQuick
import qs.components
import qs.services

// Workspace/tag indicator (10 boxes on Hyprland, one per tag on mango). Click a box to
// switch; scroll to step (up = previous, down = next), or loop with `wrap`.
Item {
    id: root
    width: 280
    height: 60

    // ---- behaviour ----
    property bool wrap: false             // scrolling past the last/first box loops around
    property bool invertScroll: false     // flip scroll direction
    property real wheelStep: 120          // wheel delta per workspace step (one notch = 120)

    // ---- geometry ----
    property real totalW: 346          // strip width: 10 boxes of 31 with 4 gaps
    property real cellW: (totalW - (count - 1) * cellGap) / count
    property real cellH: 10
    property real cellGap: 4

    readonly property int count: Compositor.count
    readonly property int activeId: Compositor.activeId
    readonly property int bank: Math.floor(Math.max(0, activeId - 1) / count)

    property int hoverIndex: -1           // box under the pointer, -1 = none

    // Switches are confirmed by an event shortly after dispatch; `pendingTarget` remembers
    // where we're heading so a quick wheel flick doesn't keep stepping from the old workspace.
    property int pendingTarget: -1
    property real wheelAcc: 0

    onActiveIdChanged: pendingTarget = -1

    Timer {
        id: pendingReset
        interval: 400
        onTriggered: root.pendingTarget = -1
    }

    function goTo(n) {
        if (n === root.activeId && root.pendingTarget === -1)
            return;
        if (n === root.pendingTarget)
            return;
        root.pendingTarget = n;
        pendingReset.restart();
        Compositor.view(n);
    }

    function stepBy(dir) {
        const lo = root.bank * root.count + 1;
        const hi = lo + root.count - 1;
        const cur = root.pendingTarget !== -1 ? root.pendingTarget : root.activeId;
        let n = cur + dir;
        if (n > hi)
            n = root.wrap ? lo : hi;
        else if (n < lo)
            n = root.wrap ? hi : lo;
        if (n !== cur)
            root.goTo(n);
    }

    function handleWheel(deltaY, deltaX) {
        // mice send 120 per notch; touchpads send many small deltas, so accumulate
        root.wheelAcc += (deltaY !== 0 ? deltaY : deltaX);
        while (Math.abs(root.wheelAcc) >= root.wheelStep) {
            const up = root.wheelAcc > 0;
            root.wheelAcc += up ? -root.wheelStep : root.wheelStep;
            // wheel up = previous workspace, wheel down = next
            root.stepBy((up ? -1 : 1) * (root.invertScroll ? -1 : 1));
        }
    }

    Row {
        id: strip
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.cellGap
        Repeater {
            model: root.count
            Rectangle {
                property int targetWs: root.bank * root.count + index + 1
                property bool isActive: root.activeId === targetWs
                // a flagged window on the tag you are already looking at is not news
                property bool urgent: Compositor.urgent(targetWs) && !isActive
                property bool hovered: root.hoverIndex === index
                width: root.cellW
                height: root.cellH
                color: "transparent"
                border.color: urgent ? "#f809c9" : (hovered && !isActive ? "#9DFBF5" : "#36F8EC")
                border.width: isActive || hovered ? 1.6 : 1.0

                // Filled inner indicator: yellow for the active workspace, a faint cyan
                // wash while hovering another one
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    color: parent.isActive ? "#FEF709" : (parent.hovered ? "#5536F8EC" : "transparent")
                }
            }
        }
    }

    // One pointer area over the whole strip (a little taller than the boxes so
    // they're easy to hit). It also catches the wheel anywhere over the strip.
    MouseArea {
        anchors.fill: strip
        anchors.topMargin: -4
        anchors.bottomMargin: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        function indexAt(mx) {
            const i = Math.floor(mx / (root.cellW + root.cellGap));
            return Math.max(0, Math.min(root.count - 1, i));
        }

        // Hover highlight. A HoverHandler reports the real pointer position even on the
        // very first event when the pointer enters (MouseArea.mouseX is stale then).
        HoverHandler {
            onPointChanged: root.hoverIndex = parent.indexAt(point.position.x)
            onHoveredChanged: {
                if (!hovered)
                    root.hoverIndex = -1;
            }
        }
        onClicked: mouse => root.goTo(root.bank * root.count + indexAt(mouse.x) + 1)
        onWheel: wheel => {
            root.handleWheel(wheel.angleDelta.y, wheel.angleDelta.x);
            wheel.accepted = true;
        }
    }

    GlitchFx {}
}
