import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.services

// The picture for one menu entry: app icon, window class icon, emoji or a glyph.
Item {
    id: root

    property var item: null
    property color glyphColor: Theme.cyan
    property real iconSize: 30

    readonly property string kind: item ? item.kind : ""
    readonly property var glyphs: ({
            "proc": String.fromCodePoint(0xF2DB),
            "cmd": String.fromCodePoint(0xF120),
            "calc": String.fromCodePoint(0xF1EC)
        })

    IconImage {
        anchors.centerIn: parent
        implicitSize: root.iconSize
        visible: root.kind === "app"
        source: root.kind === "app" ? Quickshell.iconPath(root.item.icon || "application-x-executable", "application-x-executable") : ""
    }

    AppIcon {
        anchors.centerIn: parent
        implicitSize: root.iconSize
        visible: root.kind === "win"
        appId: root.kind === "win" ? root.item.appId : ""
    }

    Text {
        anchors.centerIn: parent
        visible: root.kind === "proc" || root.kind === "cmd" || root.kind === "calc"
        text: root.glyphs[root.kind] || ""
        color: root.glyphColor
        font.family: Theme.iconFont
        font.pixelSize: root.iconSize * 0.8
    }

    Text {
        anchors.centerIn: parent
        visible: root.kind === "emoji"
        text: root.kind === "emoji" ? root.item.char : ""
        font.pixelSize: root.iconSize * 0.95
    }
}
