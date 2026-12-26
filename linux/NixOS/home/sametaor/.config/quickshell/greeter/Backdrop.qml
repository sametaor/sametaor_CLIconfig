import QtQuick
import QtQuick.Effects
import Quickshell
import qs.services

// Wallpaper with blur and colour adjustments (or the violet gradient without one), plus a faint grid.
// Defaults come from SAMWAVE_BG (image path) and SAMWAVE_BG_BLUR (0..1), _BRIGHTNESS, _CONTRAST, _SATURATION (-1..1), _DIM (0..1);
// the lock screen sets the properties from lock.conf instead
Item {
    id: root

    function num(name, fallback) {
        const v = parseFloat(Quickshell.env(name));
        return isNaN(v) ? fallback : v;
    }

    // SAMWAVE_BG in the greeter; the lock screen falls back to the greeter wallpaper linked at /etc/samwave/wallpaper
    property string image: Quickshell.env("SAMWAVE_BG") || ""
    readonly property bool ready: image === "" || wallpaper.status === Image.Ready || wallpaper.status === Image.Error
    property real blur: num("SAMWAVE_BG_BLUR", 0)
    property real brightness: num("SAMWAVE_BG_BRIGHTNESS", 0)
    property real contrast: num("SAMWAVE_BG_CONTRAST", 0)
    property real saturation: num("SAMWAVE_BG_SATURATION", 0)
    property real dim: num("SAMWAVE_BG_DIM", 0.35)

    Rectangle {
        anchors.fill: parent
        visible: wallpaper.status !== Image.Ready
        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#0a0612"
            }
            GradientStop {
                position: 0.75
                color: "#120a20"
            }
            GradientStop {
                position: 1
                color: "#2a0f45"
            }
        }
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        visible: false
        source: root.image ? "file://" + root.image : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    MultiEffect {
        anchors.fill: parent
        visible: wallpaper.status === Image.Ready
        source: wallpaper
        autoPaddingEnabled: false
        blurEnabled: root.blur > 0
        blurMax: 64
        blur: root.blur
        brightness: root.brightness
        contrast: root.contrast
        saturation: root.saturation
    }

    // darkens the picture so the panels stay readable
    Rectangle {
        anchors.fill: parent
        visible: wallpaper.status === Image.Ready
        color: "#0a0612"
        opacity: root.dim
    }

    Repeater {
        model: Math.ceil(parent.width / 64)

        Rectangle {
            required property int index
            x: index * 64
            width: 1
            height: parent.height
            color: Theme.cyan
            opacity: 0.045
        }
    }

    Repeater {
        model: Math.ceil(parent.height / 64)

        Rectangle {
            required property int index
            y: index * 64
            width: parent.width
            height: 1
            color: Theme.cyan
            opacity: 0.045
        }
    }
}
