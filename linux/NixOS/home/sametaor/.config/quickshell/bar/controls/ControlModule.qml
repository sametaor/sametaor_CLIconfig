import QtQuick
import Quickshell
import qs.bar.controls.panel
import qs.components
import qs.services

// Control-panel button: the LAST box in the bar. It touches the end of the
// bar, so only its left side is slanted. Opens the control panel flyout and
// shows the unread notification count.
BarBox {
    id: box

    slantRight: false

    readonly property bool panelOpen: flyout.visible

    active: flyout.visible
    alert: Notifs.unread > 0 && !flyout.visible
    onClicked: mouse => {
        if (mouse.button === Qt.LeftButton)
            flyout.toggle();
    }

    BarIcon {
        kind: "control"
        color: box.accent
    }

    Text {
        visible: Notifs.unread > 0
        height: box.contentHeight
        verticalAlignment: Text.AlignVCenter
        text: Notifs.unread > 99 ? "99+" : Notifs.unread
        color: box.accent
        font.family: box.fontFamily
        font.pixelSize: 10
        font.bold: true
    }

    ControlFlyout {
        id: flyout
        target: box.parent.panelAnchor
        gap: 0
    }
}
