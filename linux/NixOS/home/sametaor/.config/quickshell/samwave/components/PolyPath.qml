import QtQuick
import QtQuick.Shapes

// Open polyline / polygon from a list of [x, y] points. Repeat the first point
// at the end to return to the start (the stroke is not auto-closed).
ShapePath {
    property var points: []

    joinStyle: ShapePath.MiterJoin

    PathSvg {
        path: points.map((p, i) => (i ? "L" : "M") + p[0] + " " + p[1]).join(" ")
    }
}
