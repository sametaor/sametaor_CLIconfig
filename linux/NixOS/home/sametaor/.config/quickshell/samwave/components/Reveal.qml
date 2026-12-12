import QtQuick
import QtQuick.Layouts
import qs.services

// A drop-down section for a layout: grows to its content and fades in on `open`, folds away on close.
Item {
    id: root

    property bool open: false
    property int spacing: 6
    default property alias content: col.data

    property real p: open ? 1 : 0
    Behavior on p {
        Smooth {
            duration: Theme.slow
        }
    }

    visible: p > 0.001
    clip: true
    opacity: p
    Layout.fillWidth: true
    Layout.preferredHeight: col.implicitHeight * p

    ColumnLayout {
        id: col
        width: root.width
        spacing: root.spacing
    }
}
