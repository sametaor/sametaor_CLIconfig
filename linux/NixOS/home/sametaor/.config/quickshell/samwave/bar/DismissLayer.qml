import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// Transparent full-screen layer below the bar: while a popup is open, a click anywhere
// outside the bar closes it.
PanelWindow {
    property real barHeight: Ui.barHeight

    visible: Popups.any
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "cyberbar-dismiss"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    margins.top: barHeight

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: Popups.closeAll()
    }
}
