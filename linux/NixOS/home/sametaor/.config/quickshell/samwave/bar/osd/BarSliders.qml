import QtQuick
import qs.services

// The two meters under the bar (see EdgeSlider), placed from the bar concept.
Item {
    EdgeSlider {
        x: 389.6
        y: 47.4
        width: 579.2
        parallel: true
        slot: Osd.byKind.volume
        onMoved: v => Osd.setVolume(v)
        glyph: String.fromCodePoint(slot && slot.dim ? 0xF0581 : 0xF057E)
    }

    EdgeSlider {
        x: 1002.9
        y: 47.4
        width: 439.1
        parallel: false
        slot: Osd.byKind.brightness
        onMoved: v => Osd.setBrightness(v)
        glyph: String.fromCodePoint(0xF00DF)
    }
}
