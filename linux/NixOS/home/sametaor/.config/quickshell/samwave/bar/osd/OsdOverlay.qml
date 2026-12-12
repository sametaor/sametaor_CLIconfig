import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services

// Cards right under the bar, in the middle of the screen: one per kind, side by side, each with its
// own timer. It never takes input.
PanelWindow {
    id: win

    readonly property real cardH: 84
    readonly property real barH: 60

    visible: Osd.anyShown || linger.running
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "cyberbar-osd"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: (barH + cardH + 40) * Ui.scale

    // keeps the window up while the last card fades out
    Timer {
        id: linger
        interval: 300
    }
    Connections {
        target: Osd
        function onAnyShownChanged() {
            if (!Osd.anyShown)
                linger.restart();
        }
    }

    ScaledItem {
        id: stage
        designWidth: win.width / Ui.scale
        designHeight: win.height / Ui.scale

        Row {
            x: (stage.designWidth - width) / 2
            y: win.barH + 12
            spacing: 14

            Repeater {
                model: Osd.order
                delegate: OsdCard {
                    required property string modelData
                    slot: Osd.byKind[modelData]
                }
            }
        }
    }
}
