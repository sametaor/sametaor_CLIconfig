import QtQuick
import qs.services

// The shared number animation: `Behavior on x { Smooth {} }`. Pass `duration` for slower moves.
NumberAnimation {
    duration: Theme.base
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.curve
}
