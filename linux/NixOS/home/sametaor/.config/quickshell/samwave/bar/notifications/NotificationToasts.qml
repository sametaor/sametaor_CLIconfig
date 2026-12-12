import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.components
import qs.services

// Popup notifications hanging from the bar's ledge: the first toast starts at the ledge (y 30),
// its right edge is where the ledge ends (x 1910) and its top-left chamfer continues the bar's
// step chamfer (1443.5,45 -> 1458,30), so the two read as one shape. All in 1920-wide design px.
PanelWindow {
    id: root

    property real barHeight: Ui.barHeight
    property int defaultTimeout: 6000      // ms, when the app gives none; critical ones stay

    readonly property real ledgeY: 30
    readonly property real rightX: 1910
    readonly property real leftX: 1443.5
    readonly property real chamfer: 14.5
    readonly property real pad: 2              // room for the half of the outline that sits outside the card
    readonly property real cardWidth: rightX - leftX
    readonly property real designWidth: cardWidth + 2 * pad

    // tell the app it expired, and make sure the toast leaves the list whatever the server does with that
    function expire(n) {
        try {
            n.expire();
            if (n.tracked)
                n.tracked = false;
        } catch (e) {
            console.warn("toast expire failed:", e);
        }
    }

    visible: Notifs.live.values.length > 0 && !Notifs.dnd
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "cyberbar-notifications"

    anchors {
        top: true
        right: true
    }
    margins.top: (ledgeY - pad) * Ui.scale
    margins.right: (1920 - rightX - pad) * Ui.scale
    implicitWidth: scaled.width
    implicitHeight: scaled.height
    mask: Region {
        item: scaled
    }

    ScaledItem {
        id: scaled
        designWidth: root.designWidth
        designHeight: stack.implicitHeight + 2 * root.pad

        Column {
            id: stack
            x: root.pad
            y: root.pad
            width: root.cardWidth
            spacing: 8

            Repeater {
                model: Notifs.live

                delegate: NotificationCard {
                    id: toast
                    required property var modelData
                    required property int index
                    width: stack.width
                    flip: index % 2 === 0
                    cut: root.chamfer
                    app: modelData.appName
                    icon: modelData.appIcon
                    entry: modelData.desktopEntry
                    summary: modelData.summary
                    body: modelData.body
                    urgency: modelData.urgency
                    actions: {
                        const out = [];
                        for (let i = 0; i < modelData.actions.length; i++) {
                            const a = modelData.actions[i];
                            out.push({
                                "text": a.text,
                                "invoke": () => a.invoke()
                            });
                        }
                        return out;
                    }
                    onCloseClicked: modelData.dismiss()

                    // pauses while hovered; critical ones stay until closed
                    Timer {
                        interval: modelData.expireTimeout > 0 ? modelData.expireTimeout * 1000 : root.defaultTimeout
                        running: modelData.urgency !== NotificationUrgency.Critical && !toast.hovered
                        repeat: false
                        onTriggered: root.expire(modelData)
                    }
                }
            }
        }
    }
}
