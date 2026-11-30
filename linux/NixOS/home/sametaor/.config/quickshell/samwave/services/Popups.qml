pragma Singleton
import QtQuick
import Quickshell

// Tracks the open bar popups so that opening one closes the others and a click
// anywhere else (see bar/DismissLayer.qml) closes them all. Compositors differ in
// whether they dismiss popups on outside clicks, so this does not rely on it.
Singleton {
    id: root

    property var open: []
    readonly property bool any: open.length > 0

    // call from every popup's onVisibleChanged
    function sync(popup) {
        const rest = root.open.filter(p => p !== popup);
        if (popup.visible) {
            for (const p of rest)
                p.visible = false;
            root.open = [popup];
        } else {
            root.open = rest;
        }
    }

    function closeAll() {
        for (const p of root.open.slice())
            p.visible = false;
    }
}
