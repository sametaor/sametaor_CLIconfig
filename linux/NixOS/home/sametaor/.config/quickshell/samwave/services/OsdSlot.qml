import QtQuick

// State of one popup card (see Osd.qml). `mode` picks the card layout: meter | toggle (ON / OFF) | tag (workspace strip) | media (now playing).
QtObject {
    id: slot

    property string title: ""
    property string mode: "meter"
    property int count: 0
    property bool on: false
    property real value: 0
    property bool dim: false
    property string text: ""
    property bool shown: false
    property bool hold: false          // pointer is on it: stay up
    property Timer hide: Timer {
        interval: 1600
        onTriggered: slot.hold ? restart() : slot.shown = false
    }
}
