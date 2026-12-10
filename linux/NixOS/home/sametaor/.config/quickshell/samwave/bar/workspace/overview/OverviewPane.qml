import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick.Effects
import QtQuick.Shapes
import "overviewLayout.js" as OvLayout
import qs.services

// One workspace as a row of window pills inside one trapezium frame. Geometry is in
// bar coordinates (see BarFrame.qml), so place it at (0,0) of a bar-sized parent.
// Pills stay inside the slot; extra windows collapse into a "+N" chip.
Item {
    id: pane

    property int workspaceId: 1

    // ---- slot geometry (bar coordinates) ----
    property real spanLeft: 428       // x of the first pill's TOP-left corner
    property real spanWidth: 115      // room along the pills' top edge
    property real pillTop: 9
    property real pillHeight: 27      // == shear, so pills lean at exactly 45°

    // ---- tuning ----
    property real gap: 3
    property real minPillWidth: 22    // narrower than this -> overflow into the chip
    property real chipWidth: 24
    property real iconMax: 16
    property string previewMode: "focused"   // "icon" | "focused" | "all"
    property real previewMinWidth: 24

    property color lineColor: "#36F8EC"
    property color accentColor: "#FEF709"
    property color alertColor: "#f809c9"
    property color pillFill: "#337a7f8c"
    property string fontFamily: "Iosevka SciFi"

    // Preview refresh: 0 = true live video (smoothest but heaviest), otherwise a
    // still frame every N ms. Each capture allocates a buffer, so longer is lighter.
    property int previewInterval: 2000

    signal pillEntered(var pill, var tl)
    signal pillExited(var pill)

    // ---- data ----
    function windowsHere() {
        return Compositor.windows(pane.workspaceId);
    }

    // changes only when the windows here or the focus change
    readonly property string signature: {
        const w = windowsHere();
        let s = "";
        for (let i = 0; i < w.length; i++)
            s += w[i].key + (w[i].focused ? "*" : "") + (w[i].ref.geom ? ":" + Object.values(w[i].ref.geom).join(".") : "") + ",";
        return s;
    }

    // snapshot refreshed on `signature` changes (read in a handler, so no binding dependencies)
    property var windows: []
    onSignatureChanged: windows = windowsHere()
    Component.onCompleted: windows = windowsHere()

    readonly property var plan: OvLayout.plan(windows, {
            "spanLeft": pane.spanLeft,
            "spanWidth": pane.spanWidth,
            "gap": pane.gap,
            "minWidth": pane.minPillWidth,
            "chipWidth": pane.chipWidth
        })

    function focusWindow(tl) {
        Compositor.focusWindow(tl);
    }

    // mango has no per-window capture (that is a Hyprland-only protocol), so its thumbnails are
    // a crop of the output capture around the window; only windows on the visible tag can be shown
    readonly property var barScreen: QsWindow.window ? QsWindow.window.screen : null

    function cropFor(tl) {
        if (!Compositor.mango || !tl || !tl.geom || tl.tag !== Mango.activeTag)
            return null;
        const scr = Quickshell.screens.find(x => x.name === tl.monitor) || barScreen;
        if (!scr)
            return null;
        let x = tl.geom.x, y = tl.geom.y;
        // coordinates in the global layout rather than per output
        if (!(x >= 0 && x < scr.width && y >= 0 && y < scr.height)) {
            x -= scr.x;
            y -= scr.y;
        }
        const x0 = Math.max(0, x), y0 = Math.max(0, y);
        const x1 = Math.min(scr.width, x + tl.geom.w), y1 = Math.min(scr.height, y + tl.geom.h);
        if (x1 - x0 < 8 || y1 - y0 < 8)
            return null;
        return {
            "screen": scr,
            "x": x0,
            "y": y0,
            "w": x1 - x0,
            "h": y1 - y0
        };
    }

    // desktop-entry + icon-theme lookups are slow-ish: do each class once
    property var iconCache: ({})

    function iconFor(cls) {
        if (cls === "")
            return Quickshell.iconPath("application-x-executable", true);
        const hit = iconCache[cls];
        if (hit !== undefined)
            return hit;
        const entry = DesktopEntries.heuristicLookup(cls);
        const name = (entry && entry.icon) ? entry.icon : cls.toLowerCase();
        const path = Quickshell.iconPath(name, "application-x-executable");
        iconCache[cls] = path;   // plain mutation on purpose: no notification needed
        return path;
    }

    // ---- empty workspace ----
    Item {
        visible: pane.plan.count === 0
        x: pane.spanLeft - pane.pillHeight
        y: pane.pillTop
        width: pane.spanWidth + pane.pillHeight
        height: pane.pillHeight

        PillShape {
            pillHeight: pane.pillHeight
            topWidth: pane.spanWidth
            fillColor: "transparent"
            lineColor: "#3336F8EC"
            dashed: true
        }
        Text {
            anchors.centerIn: parent
            text: Compositor.workspaceLabel + " " + pane.workspaceId
            color: "#5536F8EC"
            font.family: pane.fontFamily
            font.pixelSize: 10
            font.bold: true
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            containmentMask: QtObject {
                function contains(p: point): bool {
                    const t = p.y / pane.pillHeight;
                    return p.x >= pane.pillHeight * (1 - t) && p.x <= pane.pillHeight + pane.spanWidth - pane.pillHeight * t;
                }
            }
            onClicked: Compositor.view(pane.workspaceId)
        }
    }

    // ---- window pills ----
    Repeater {
        model: ScriptModel {
            values: pane.plan.items
            objectProp: "key"
        }

        delegate: Item {
            id: pill

            required property var modelData
            readonly property var tl: modelData.ref
            readonly property real pw: modelData.w
            readonly property bool focused: modelData.focused
            readonly property real h: pane.pillHeight
            readonly property bool hot: area.containsMouse

            // strings compare equal across refreshes, so these only re-run on a real change
            readonly property string cls: tl ? tl.appId : ""
            readonly property string iconSource: pane.iconFor(cls)

            // preview thumbnail lives in the rectangle inscribed in the parallelogram
            readonly property real previewH: h - 6
            readonly property real previewBoxW: pw - previewH - 4
            // `armed` allows the capture context; a stream the compositor ends disarms it, then it retries with backoff
            property int previewFailures: 0
            property bool armed: true
            onFocusedChanged: {
                previewFailures = 0;
                armed = true;
            }

            readonly property var crop: pane.cropFor(tl)
            readonly property var activeShot: crop ? cropShot : shot
            readonly property bool capturable: crop !== null || !Compositor.mango

            readonly property bool wantPreview: capturable && previewFailures <= 3 && pane.previewMode !== "icon" && (pane.previewMode === "all" || focused) && previewBoxW >= pane.previewMinWidth
            readonly property bool showingPreview: wantPreview && activeShot.hasContent
            // a square icon of side s fits the parallelogram when pw - s >= s
            readonly property real iconSize: Math.max(8, Math.min(pane.iconMax, Math.floor(pw / 2)))

            x: modelData.x - h
            y: pane.pillTop
            // displayed width eases toward the target width; the drawn shape follows it
            property real dispW: modelData.w
            width: dispW + h
            height: h

            Behavior on x  {
                NumberAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on dispW  {
                NumberAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }

            PillShape {
                pillHeight: pill.h
                topWidth: pill.dispW
                lineWidth: pill.focused ? 1.5 : 1
                fillColor: pill.focused ? "#33FEF709" : (pill.hot ? "#557a7f8c" : pane.pillFill)
                lineColor: pill.tl && pill.tl.urgent ? pane.alertColor : (pill.focused ? pane.accentColor : (pill.hot ? pane.lineColor : "#6636F8EC"))
            }

            // ---- live preview, filling the pill's parallelogram (cropped to it, not letterboxed) ----
            Item {
                id: thumb
                visible: pill.wantPreview
                width: pill.width
                height: pill.h
                layer.enabled: pill.wantPreview
                layer.smooth: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: thumbMask
                }

                Item {
                    anchors.fill: parent
                    clip: true

                    // Hyprland: the window itself, scaled up until it covers the box
                    ScreencopyView {
                        id: shot
                        visible: pill.wantPreview && !pill.crop
                        anchors.centerIn: parent
                        captureSource: pill.wantPreview && !pill.crop && pill.armed && pill.tl ? pill.tl.wayland : null
                        live: pane.previewInterval <= 0 && pill.wantPreview && !pill.crop && pill.armed
                        constraintSize: Qt.size(thumb.width * 2, thumb.height * 2)
                        scale: width > 0 && height > 0 ? Math.max(thumb.width / width, thumb.height / height) : 1

                        // compositor ended the stream: drop the capture context and retry later
                        onStopped: {
                            pill.previewFailures++;
                            pill.armed = false;
                            if (pill.previewFailures <= 3)
                                retryTimer.restart();
                        }
                    }

                    // mango: the window's rectangle cut out of the output capture, covering the box
                    ScreencopyView {
                        id: cropShot
                        readonly property real k: pill.crop ? Math.max(thumb.width / pill.crop.w, thumb.height / pill.crop.h) : 1
                        visible: pill.wantPreview && !!pill.crop
                        x: pill.crop ? thumb.width / 2 - (pill.crop.x + pill.crop.w / 2) * k : 0
                        y: pill.crop ? thumb.height / 2 - (pill.crop.y + pill.crop.h / 2) * k : 0
                        captureSource: pill.wantPreview && !!pill.crop && pill.armed ? pill.crop.screen : null
                        live: pane.previewInterval <= 0 && pill.wantPreview && !!pill.crop && pill.armed
                        constraintSize: pill.crop ? Qt.size(pill.crop.screen.width * k, pill.crop.screen.height * k) : Qt.size(1, 1)
                        onStopped: {
                            pill.previewFailures++;
                            pill.armed = false;
                            if (pill.previewFailures <= 3)
                                retryTimer.restart();
                        }
                    }
                }
            }
            // the pill's parallelogram, 2px inside its outline
            Item {
                id: thumbMask
                visible: false
                layer.enabled: true
                width: pill.width
                height: pill.h

                Shape {
                    anchors.fill: parent
                    ShapePath {
                        fillColor: "white"
                        strokeColor: "transparent"
                        PathSvg {
                            path: "M" + (pill.h + 0.8) + " 2 L" + (pill.h + pill.dispW - 4.8) + " 2 L" + (pill.dispW - 0.8) + " " + (pill.h - 2) + " L4.8 " + (pill.h - 2) + " Z"
                        }
                    }
                }
            }
            // one still frame per interval; the first waits 300ms for the capture context
            Timer {
                interval: pill.activeShot.hasContent ? Math.max(1, pane.previewInterval) : 300
                running: pane.previewInterval > 0 && pill.wantPreview && pill.armed
                repeat: true
                onTriggered: pill.activeShot.captureFrame()
            }
            Timer {
                id: retryTimer
                interval: 2000 * Math.max(1, pill.previewFailures)
                onTriggered: pill.armed = true
            }

            // ---- app icon: centred normally, small badge on the thumbnail when previewing ----
            IconImage {
                visible: !pill.showingPreview
                anchors.centerIn: parent
                width: pill.iconSize
                height: pill.iconSize
                source: pill.iconSource
                asynchronous: true
                mipmap: true
            }
            Rectangle {
                visible: pill.showingPreview
                x: pill.dispW - width - 6
                y: pill.h - height - 4
                width: 12
                height: 12
                color: "#e01a1030"
                border.width: 1
                border.color: pane.lineColor

                IconImage {
                    anchors.centerIn: parent
                    width: 9
                    height: 9
                    source: pill.iconSource
                    asynchronous: true
                    mipmap: true
                }
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                // only the parallelogram itself is clickable (neighbours' boxes overlap)
                containmentMask: QtObject {
                    function contains(p: point): bool {
                        const t = p.y / pill.h;
                        return p.x >= pill.h * (1 - t) && p.x <= pill.h + pill.pw - pill.h * t;
                    }
                }

                onEntered: pane.pillEntered(pill, pill.tl)
                onExited: pane.pillExited(pill)
                onClicked: pane.focusWindow(pill.tl)
            }
        }
    }

    // ---- "+N" overflow chip ----
    Item {
        id: chip
        visible: pane.plan.hidden > 0
        x: pane.plan.chipX - pane.pillHeight
        y: pane.pillTop
        width: pane.chipWidth + pane.pillHeight
        height: pane.pillHeight

        PillShape {
            pillHeight: pane.pillHeight
            topWidth: pane.chipWidth
            fillColor: "#22f809c9"
            lineColor: pane.alertColor
        }
        Text {
            anchors.centerIn: parent
            text: "+" + pane.plan.hidden
            color: pane.alertColor
            font.family: pane.fontFamily
            font.pixelSize: 11
            font.bold: true
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            containmentMask: QtObject {
                function contains(p: point): bool {
                    const t = p.y / pane.pillHeight;
                    return p.x >= pane.pillHeight * (1 - t) && p.x <= pane.pillHeight + pane.chipWidth - pane.pillHeight * t;
                }
            }
            // jump to the first window that doesn't fit in the row
            onClicked: {
                const all = pane.windowsHere();
                const shown = {};
                for (let i = 0; i < pane.plan.items.length; i++)
                    shown[pane.plan.items[i].key] = true;
                for (let j = 0; j < all.length; j++) {
                    if (!shown[all[j].key]) {
                        pane.focusWindow(all[j].ref);
                        return;
                    }
                }
            }
        }
    }
}
