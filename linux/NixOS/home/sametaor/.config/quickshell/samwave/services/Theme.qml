pragma Singleton
import QtQuick
import Quickshell

// The shared palette and fonts.
Singleton {
    readonly property color cyan: "#36F8EC"
    readonly property color yellow: "#FEF709"
    readonly property color magenta: "#f809c9"
    readonly property color violet: "#631B87"
    readonly property color text: "#36F8EC"
    readonly property color dim: "#8a7fa8"

    readonly property color panelFill: "#f00a0612"
    readonly property color tileFill: "#1a00ffcc"
    readonly property color hoverFill: "#3300ffcc"

    readonly property string font: "Orbitron"                // normal text; Hindi falls back to Sarpanch via fontconfig
    readonly property string mono: "Iosevka SciFi"           // code / monospace
    readonly property string ttyFont: "Iosevka SciFi Extended" // the font of the tty / kmscon console
    // The two display fonts are loaded straight from /etc/samwave/fonts (fonts.nix links them there), so the
    // family name comes from the file itself and works in the bar, the lock screen and the greeter alike.
    property FontLoader lcdLoader: FontLoader {
        source: "file:///etc/samwave/fonts/ds-digi.ttf"
    }
    property FontLoader clockLoader: FontLoader {
        source: "file:///etc/samwave/fonts/newyorkescapehalf.ttf"
    }
    readonly property string lcdFont: lcdLoader.status === FontLoader.Ready ? lcdLoader.name : "DS-Digital"           // bar clock, date and radio
    readonly property string clockFont: clockLoader.status === FontLoader.Ready ? clockLoader.name : "New York Escape Half" // greeter and lock clock
    readonly property string iconFont: "Symbols Nerd Font"

    readonly property bool glitch: true   // boot flicker, idle glitches and text decrypting
    readonly property bool hindi: true    // decrypting labels settle on their Hindi version when they have one

    // motion: one family of timings and a bezier so everything eases the same way
    readonly property int fast: 120
    readonly property int base: 220
    readonly property int slow: 380
    readonly property var curve: [0.22, 1, 0.36, 1, 1, 1]   // fast start, long soft landing
    readonly property var curveInOut: [0.65, 0, 0.35, 1, 1, 1]
}
