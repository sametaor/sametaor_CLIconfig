import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick.Effects
import qs.components
import qs.services
import "layout.js" as Layout

// Full-screen workspace overview (mango replacement for its built-in overview). The screen is
// captured first; opening then shrinks that picture into the current tag's cell while the grid
// scales and fades in, and closing on the same tag plays it backwards.
// Keys: arrows / hjkl move, Enter or 1-9 pick, Esc closes.
PanelWindow {
    id: win

    property bool wantOpen: false
    property bool started: false       // the capture arrived (or timed out) and the animation was started
    property bool fadeOnly: false      // leaving for another tag: fade out instead of zooming back
    property real progress: 0
    property int sel: 1

    // geometry in design pixels
    readonly property int cols: 5
    readonly property real cellW: 220
    readonly property real gap: 18
    readonly property real pad: 24
    readonly property real titleH: 56
    readonly property real barH: 60
    readonly property real thumbK: 2
    readonly property int tags: Compositor.switcherCount
    readonly property int rows: Math.ceil(tags / cols)
    readonly property real cellH: Math.round(cellW * (stage.designHeight - barH) / stage.designWidth)
    readonly property real frameW: cols * cellW + (cols - 1) * gap + 2 * pad
    readonly property real frameH: titleH + rows * cellH + (rows - 1) * gap + pad
    readonly property real fit: Math.min(1, (stage.designHeight - 60) / frameH, (stage.designWidth - 60) / frameW)
    readonly property real gridScale: fit * (1.25 - 0.25 * progress)

    // the last cell repeats tag 1 (mango has 9 tags), so it shows the same picture while tag 1 is current
    readonly property bool duplicated: Compositor.switcherTarget(tags) === Compositor.activeId && tags !== Compositor.activeId

    function cellCenter(i) {
        return Qt.point(pad + (i % cols) * (cellW + gap) + cellW / 2, titleH + Math.floor(i / cols) * (cellH + gap) + cellH / 2);
    }

    function open() {
        if (wantOpen)
            return;
        Popups.closeAll();
        sel = Compositor.activeId;
        fadeOnly = false;
        started = false;
        wantOpen = true;
        fallback.restart();
    }

    function close() {
        if (!wantOpen)
            return;
        wantOpen = false;
        progress = 0;
    }

    function toggle() {
        if (wantOpen)
            close();
        else
            open();
    }

    // `cell` is 1..tags; on mango cell 10 is tag 1 again
    function pick(cell) {
        const tag = Compositor.switcherTarget(cell);
        if (tag === Compositor.activeId) {
            close();
            return;
        }
        Compositor.view(tag);
        fadeOnly = true;
        close();
    }

    function move(dx, dy) {
        const i = sel - 1;
        const c = (i % cols + dx + cols) % cols;
        const r = Math.max(0, Math.min(rows - 1, Math.floor(i / cols) + dy));
        const n = r * cols + c;
        if (n < tags)
            sel = n + 1;
    }

    function begin() {
        if (started || !wantOpen)
            return;
        started = true;
        fallback.stop();
        progress = 1;
    }

    visible: wantOpen || progress > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "cyberbar-switcher"
    WlrLayershell.keyboardFocus: wantOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    Behavior on progress {
        NumberAnimation {
            duration: win.wantOpen ? 420 : 300
            easing.type: Easing.OutCubic
        }
    }

    // no capture (protocol missing): open without the zoom
    Timer {
        id: fallback
        interval: 700
        onTriggered: win.begin()
    }

    IpcHandler {
        target: "switcher"
        function toggle(): void {
            win.toggle();
        }
        function open(): void {
            win.open();
        }
        function close(): void {
            win.close();
        }
    }

    ScaledItem {
        id: stage
        designWidth: win.width / Ui.scale
        designHeight: win.height / Ui.scale

        Item {
            anchors.fill: parent
            focus: true
            Keys.onPressed: event => {
                event.accepted = true;
                const k = event.key;
                if (k === Qt.Key_Escape)
                    win.close();
                else if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space)
                    win.pick(win.sel);
                else if (k === Qt.Key_Left || k === Qt.Key_H)
                    win.move(-1, 0);
                else if (k === Qt.Key_Right || k === Qt.Key_L)
                    win.move(1, 0);
                else if (k === Qt.Key_Up || k === Qt.Key_K)
                    win.move(0, -1);
                else if (k === Qt.Key_Down || k === Qt.Key_J)
                    win.move(0, 1);
                else if (k >= Qt.Key_0 && k <= Qt.Key_9)
                    win.pick(k === Qt.Key_0 ? 10 : k - Qt.Key_0);
                else
                    event.accepted = false;
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#d90a0612"
            opacity: win.progress

            MouseArea {
                anchors.fill: parent
                onClicked: win.close()
            }
        }

        // the grid: centred, scaled with `gridScale`
        Item {
            id: grid
            width: win.frameW
            height: win.frameH
            x: (stage.designWidth - width) / 2
            y: (stage.designHeight - height) / 2
            scale: win.gridScale
            opacity: win.progress

            ChamferBox {
                glitch: true
                anchors.fill: parent
                cutTL: 28
                cutBR: 28
                pattern: true
                patternUnit: 16
                fillColor: Theme.panelFill
                lineColor: Theme.cyan
                lineWidth: 3
            }

            Decode {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 14
                value: "WORKSWITCHER"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 26
                font.letterSpacing: 2
            }

            MouseArea {
                anchors.fill: parent
            }

            Repeater {
                model: win.tags

                delegate: WorkspaceThumb {
                    required property int index
                    x: win.pad + (index % win.cols) * (win.cellW + win.gap)
                    y: win.titleH + Math.floor(index / win.cols) * (win.cellH + win.gap)
                    width: win.cellW
                    height: win.cellH
                    cell: index + 1
                    target: Compositor.switcherTarget(index + 1)
                    k: win.thumbK
                    showNumber: true
                    sketch: !(shot.hasContent && (index + 1 === Compositor.activeId || (index + 1 === win.tags && win.duplicated)))
                    picked: win.sel === index + 1
                    onEntered: win.sel = index + 1
                    onClicked: win.pick(index + 1)
                }
            }

            // copy of the zoom picture in the duplicate cell
            Item {
                id: mirror

                readonly property real ks: Math.min((win.cellW - 2 * 3 * win.thumbK) / stage.designWidth, (win.cellH - 2 * 3 * win.thumbK) / (stage.designHeight - win.barH))
                readonly property string shape: Layout.shapeOf(win.tags)
                readonly property real cut: 6 * win.thumbK

                visible: shot.hasContent && win.duplicated
                width: stage.designWidth * ks
                height: (stage.designHeight - win.barH) * ks
                x: win.cellCenter(win.tags - 1).x - width / 2
                y: win.cellCenter(win.tags - 1).y - height / 2
                layer.enabled: true
                layer.smooth: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: mirrorMask
                }

                ShaderEffectSource {
                    anchors.fill: parent
                    sourceItem: shot
                    sourceRect: Qt.rect(0, win.barH, stage.designWidth, stage.designHeight - win.barH)
                }

                ChamferBox {
                    anchors.fill: parent
                    anchors.margins: lineWidth / 2
                    cutTL: mirror.shape.includes("tl") ? mirror.cut : 0
                    cutTR: mirror.shape.includes("tr") ? mirror.cut : 0
                    cutBL: mirror.shape.includes("bl") ? mirror.cut : 0
                    cutBR: mirror.shape.includes("br") ? mirror.cut : 0
                    fillColor: "transparent"
                    lineColor: Theme.yellow
                    lineWidth: 2
                }
            }

            Item {
                id: mirrorMask
                visible: false
                layer.enabled: true
                width: mirror.width
                height: mirror.height

                ChamferBox {
                    anchors.fill: parent
                    cutTL: mirror.shape.includes("tl") ? mirror.cut : 0
                    cutTR: mirror.shape.includes("tr") ? mirror.cut : 0
                    cutBL: mirror.shape.includes("bl") ? mirror.cut : 0
                    cutBR: mirror.shape.includes("br") ? mirror.cut : 0
                    fillColor: "white"
                    lineColor: "transparent"
                    lineWidth: 0.01
                }
            }
        }

        // the frozen screen, shrinking into the current tag's cell
        Item {
            id: zoom

            readonly property real inner: 3 * win.thumbK
            readonly property point c: win.cellCenter(Compositor.activeId - 1)
            readonly property real s: win.gridScale
            readonly property real ks: Math.min((win.cellW - 2 * inner) / stage.designWidth, (win.cellH - 2 * inner) / (stage.designHeight - win.barH)) * s
            readonly property real tx: stage.designWidth / 2 + (c.x - win.frameW / 2) * s - stage.designWidth * ks / 2
            readonly property real ty: stage.designHeight / 2 + (c.y - win.frameH / 2) * s - (stage.designHeight - win.barH) * ks / 2
            readonly property real zp: win.fadeOnly ? 1 : win.progress
            readonly property string shape: Layout.shapeOf(Compositor.activeId)
            // the cell's window cut, in this item's own (scaled) coordinates; grows from nothing at full screen
            readonly property real cut: Math.min(6 * win.thumbK * zp / Math.max(scale, 0.01), width / 3)

            visible: shot.hasContent
            opacity: win.fadeOnly ? win.progress : 1
            x: tx * zp
            y: win.barH + (ty - win.barH) * zp
            width: stage.designWidth
            height: stage.designHeight - win.barH
            scale: 1 + (ks - 1) * zp
            transformOrigin: Item.TopLeft
            clip: true
            layer.enabled: true
            layer.smooth: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: zoomMask
            }

            ScreencopyView {
                id: shot
                y: -win.barH
                captureSource: win.visible ? win.screen : null
                live: win.visible && !win.started
                constraintSize: Qt.size(stage.designWidth, stage.designHeight)
                onHasContentChanged: if (hasContent)
                    win.begin()
            }

            ChamferBox {
                anchors.fill: parent
                anchors.margins: lineWidth / 2
                cutTL: zoom.shape.includes("tl") ? zoom.cut : 0
                cutTR: zoom.shape.includes("tr") ? zoom.cut : 0
                cutBL: zoom.shape.includes("bl") ? zoom.cut : 0
                cutBR: zoom.shape.includes("br") ? zoom.cut : 0
                fillColor: "transparent"
                lineColor: Theme.yellow
                lineWidth: 2 / Math.max(zoom.scale, 0.05)
                opacity: zoom.zp
            }
        }

        // alpha mask for the zoom picture: the same chamfered cell shape
        Item {
            id: zoomMask
            visible: false
            layer.enabled: true
            width: zoom.width
            height: zoom.height

            ChamferBox {
                anchors.fill: parent
                cutTL: zoom.shape.includes("tl") ? zoom.cut : 0
                cutTR: zoom.shape.includes("tr") ? zoom.cut : 0
                cutBL: zoom.shape.includes("bl") ? zoom.cut : 0
                cutBR: zoom.shape.includes("br") ? zoom.cut : 0
                fillColor: "white"
                lineColor: "transparent"
                lineWidth: 0.01
            }
        }
    }
}
