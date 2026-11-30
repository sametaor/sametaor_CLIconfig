pragma Singleton
import QtQuick
import Quickshell

// The shared palette and fonts.
Singleton {
    readonly property color cyan: "#36F8EC"
    readonly property color yellow: "#FEF709"
    readonly property color magenta: "#f809c9"
    readonly property color violet: "#631B87"
    readonly property color text: "#EFEEFF"
    readonly property color dim: "#8a7fa8"

    readonly property color panelFill: "#f00a0612"
    readonly property color tileFill: "#1a00ffcc"
    readonly property color hoverFill: "#3300ffcc"

    readonly property string font: "Iosevka SciFi"
    readonly property string iconFont: "Symbols Nerd Font"
}
