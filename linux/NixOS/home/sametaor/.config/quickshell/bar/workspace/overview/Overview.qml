import QtQuick
import Quickshell
import qs.components
import qs.services

// Current workspace in the left trapezium frame of BarFrame.qml, the next one in the right.
// Bar-sized: place it at the bar's (0,0). The frames' 45° edges make the pills 45°
// parallelograms; spanLeft/spanWidth keep every pill >= 2px inside its frame.
Item {
    id: root

    width: 700
    height: 60

    // "icon"    - app icons only
    // "focused" - live thumbnail for the focused window (icons elsewhere)
    // "all"     - thumbnails on every pill wide enough (heavier: one capture each)
    property string previewMode: "focused"

    // 0 = live video; otherwise refresh the thumbnail every N ms (lighter)
    property int previewInterval: 2000

    readonly property int activeWs: Compositor.activeId

    OverviewPane {
        workspaceId: root.activeWs
        spanLeft: 428
        spanWidth: 115
        previewMode: root.previewMode
        previewInterval: root.previewInterval
        onPillEntered: (pill, tl) => root.hoverStart(pill, tl)
        onPillExited: pill => root.hoverEnd(pill)
    }

    OverviewPane {
        workspaceId: Compositor.nextId
        spanLeft: 558
        spanWidth: 113
        previewMode: root.previewMode
        previewInterval: root.previewInterval
        onPillEntered: (pill, tl) => root.hoverStart(pill, tl)
        onPillExited: pill => root.hoverEnd(pill)
    }

    // ---- tooltip ----
    property var hoverPill: null
    property var hoverTl: null

    function hoverStart(pill, tl) {
        hoverPill = pill;
        hoverTl = tl;
        tipTimer.restart();
    }

    function hoverEnd(pill) {
        if (hoverPill !== pill)
            return;
        hoverPill = null;
        hoverTl = null;
        tipTimer.stop();
        tip.visible = false;
    }

    function tipTitle() {
        if (!hoverTl)
            return "";
        const t = hoverTl.title || "";
        return t.length > 46 ? t.substring(0, 45) + "…" : t;
    }

    function tipClass() {
        if (!hoverTl)
            return "";
        return hoverTl.appId || "";
    }

    Timer {
        id: tipTimer
        interval: 400
        onTriggered: {
            if (root.hoverPill) {
                tip.anchor.item = root.hoverPill;
                tip.visible = true;
            }
        }
    }

    PopupWindow {
        id: tip
        visible: false
        color: "transparent"
        implicitWidth: tipScaled.width
        implicitHeight: tipScaled.height
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.adjustment: PopupAdjustment.Slide
        anchor.margins.bottom: 14 * Ui.scale   // clear the bar's lower border

        ScaledItem {
            id: tipScaled
            designWidth: tipCol.implicitWidth + 24
            designHeight: tipCol.implicitHeight + 12

            CutFrame {
                anchors.fill: parent
                cut: 8

                Column {
                    id: tipCol
                    anchors.centerIn: parent
                    spacing: 1

                    Text {
                        text: root.tipTitle()
                        color: "#EFEEFF"
                        font.family: "Iosevka SciFi"
                        font.pixelSize: 12
                    }
                    Text {
                        visible: text !== ""
                        text: root.tipClass()
                        color: "#8a7fa8"
                        font.family: "Iosevka SciFi"
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
