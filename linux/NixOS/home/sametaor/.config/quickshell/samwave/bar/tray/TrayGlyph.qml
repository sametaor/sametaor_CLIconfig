import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs.services

// One tray icon: the item's themed icon, or its first letter when there is none.
Item {
    id: glyph
    property var trayItem: null
    property real size: 14
    property bool tint: false
    property color tintColor: "#36F8EC"
    property color letterColor: "#36F8EC"
    property string fontFamily: ""

    implicitWidth: size
    implicitHeight: size

    // Same normalisation DMS does: Quickshell hands out
    // "image://icon/<name>?path=<dir>" for themed icons that live in an
    // app-provided directory, which Image can't resolve on its own.
    function sourceFor(item) {
        const icon = item ? item.icon : "";
        if (typeof icon !== "string" || icon === "")
            return "";
        if (icon.includes("?path=")) {
            const split = icon.split("?path=");
            if (split.length !== 2)
                return icon;
            const name = split[0];
            const path = split[1];
            let fileName = name.substring(name.lastIndexOf("/") + 1);
            if (fileName.startsWith("dropboxstatus"))
                fileName = "hicolor/16x16/status/" + fileName;
            return "file://" + path + "/" + fileName;
        }
        if (icon.startsWith("/") && !icon.startsWith("file://"))
            return "file://" + icon;
        return icon;
    }

    IconImage {
        id: img
        anchors.centerIn: parent
        width: glyph.size
        height: glyph.size
        source: glyph.sourceFor(glyph.trayItem)
        asynchronous: true
        smooth: true
        mipmap: true
        visible: status === Image.Ready
        layer.enabled: glyph.tint
        layer.textureSize: Qt.size(width * Ui.scale, height * Ui.scale)
        layer.effect: MultiEffect {
            saturation: -1.0
            colorization: 1.0
            colorizationColor: glyph.tintColor
        }
    }

    Text {
        anchors.centerIn: parent
        visible: !img.visible
        text: (glyph.trayItem && glyph.trayItem.id) ? glyph.trayItem.id.charAt(0).toUpperCase() : "?"
        color: glyph.letterColor
        font.family: glyph.fontFamily
        font.pixelSize: Math.max(8, glyph.size - 4)
        font.bold: true
    }
}
