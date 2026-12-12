import QtQuick
import qs.services

// Drop inside any button and point `source` at its MouseArea: it swells a little on hover and sinks
// when pressed, so it reads as a button. It only reads the area, so clicks are untouched.
Item {
    id: fx

    property MouseArea source: null
    property real hoverScale: 1.03
    property real pressScale: 0.94

    property real k: !source || !fx.enabled ? 1 : (source.pressed ? pressScale : (source.containsMouse ? hoverScale : 1))
    Behavior on k {
        Smooth {
            duration: Theme.fast
        }
    }

    Binding {
        target: fx.parent
        property: "scale"
        value: fx.k
    }
}
