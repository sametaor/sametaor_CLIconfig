import QtQuick
import qs.services

// Lays its children out at design size (designWidth x designHeight) and scales
// them to the screen, so every window's content uses plain design pixels.
// Size a window with this item's width/height.
Item {
    id: root

    property real designWidth: 100
    property real designHeight: 100

    default property alias content: inner.data

    width: designWidth * Ui.scale
    height: designHeight * Ui.scale

    Item {
        id: inner
        width: root.designWidth
        height: root.designHeight
        scale: Ui.scale
        transformOrigin: Item.TopLeft
    }
}
