pragma Singleton
import QtQuick
import Quickshell

// Everything is drawn at a 1920 px wide design size and multiplied by `scale`.
// `scale` is the screen width over the design width (so 1080p = 1, 1440p = 1.33,
// 4K = 2, or half that when the compositor already applies output scaling).
// Set CYBERBAR_SCALE to override it.
Singleton {
    readonly property real designWidth: 1920
    readonly property real override: parseFloat(Quickshell.env("CYBERBAR_SCALE") || "0")
    readonly property real barHeight: 60 * scale
    readonly property real scale: override > 0 ? override : (Quickshell.screens.length > 0 ? Quickshell.screens[0].width / designWidth : 1)
}
