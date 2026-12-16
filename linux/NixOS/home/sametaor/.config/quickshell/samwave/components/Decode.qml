import QtQuick
import QtQuick.Window
import qs.services

// Text that translates and decrypts itself as it appears. A label with a Hindi version first shows that,
// then dissolves into hex noise, then garbled Latin and Greek letters, and settles on the real text left to
// right. Live text (the clock, say) has no Hindi version and just decrypts out of the noise. Runs whenever the
// text becomes visible (a menu opening, a screen coming up); `resync` also repeats it now and then.
Text {
    id: root

    property string value                 // the text to settle on (English, or live data)
    property string hindi: ""
    property int delay: 0
    property bool resync: false

    readonly property var table: ({
            "QOTD": "आज का विचार",
            "LOCATION": "स्थान",
            "NEWS": "समाचार",
            "HEADLINES": "समाचार",
            "WEATHER": "मौसम",
            "BATTERY": "बैटरी",
            "SESSION": "सत्र",
            "USER": "उपयोगकर्ता",
            "APPS": "ऐप्स",
            "PROCS": "प्रोसेस",
            "EMOJI": "इमोजी",
            "CMDS": "कमांड",
            "WINDOWS": "विंडो",
            "ALL": "सभी",
            "MUSIC": "संगीत",
            "OUTPUT": "आउटपुट",
            "STATE": "स्थिति",
            "POWER DRAW": "बिजली खपत",
            "HEALTH": "सेहत",
            "POWER PROFILE": "पावर प्रोफ़ाइल",
            "CLIPBOARD HISTORY": "क्लिपबोर्ड इतिहास",
            "CLEAR HISTORY": "इतिहास मिटाएँ",
            "RESCAN": "फिर खोजें",
            "ADVANCED": "उन्नत",
            "BLUETOOTH": "ब्लूटूथ",
            "SCAN FOR DEVICES": "डिवाइस खोजें",
            "PROFILE": "प्रोफ़ाइल",
            "AUTO-HIDE BAR": "बार स्वतः छुपाएँ",
            "MENU LAYOUT": "मेनू लेआउट",
            "KEYBOARD SHORTCUTS": "कीबोर्ड शॉर्टकट",
            "NOTIFICATIONS": "सूचनाएँ",
            "CLEAR": "साफ़ करें",
            "WORKSWITCHER": "कार्यक्षेत्र बदलें",
            "TO-DO": "कार्य सूची",
            "SYSTEM": "सिस्टम",
            "MENU": "मेनू",
            "NOTHING FOUND": "कुछ नहीं मिला",
            "NO OUTPUT DEVICES": "कोई आउटपुट डिवाइस नहीं",
            "NO PAIRED DEVICES": "कोई जुड़ा डिवाइस नहीं",
            "NO DEVICES": "कोई डिवाइस नहीं",
            "NOTHING HIDDEN": "कुछ छिपा नहीं",
            "NOW LOADING": "लोड हो रहा है"
        })

    readonly property string from: Theme.hindi ? (hindi !== "" ? hindi : (table[String(value).toUpperCase()] || "")) : ""

    property real progress: 1
    property bool running: false
    property string garble: ""
    property real lastRun: 0

    readonly property string hexPool: "0123456789ABCDEF"
    readonly property string garblePool: "ΞΩΨΔΣΠΦΛλμπσφψχξabdgkqvxzΓΘ"

    text: running ? garble : value

    // 0 .. 0.2 the Hindi text sits there, then it is scrambled and the real text resolves from the left
    function scramble() {
        const t = value;
        if (from !== "" && progress < 0.2) {
            garble = from;
            return;
        }
        const q = Math.max(0, Math.min(1, (progress - 0.2) / 0.8));
        let out = "";
        for (let i = 0; i < t.length; i++) {
            const ch = t[i];
            if (ch === " " || i / t.length < q) {
                out += ch;
            } else {
                const pool = q < 0.35 ? hexPool : garblePool;
                out += pool[Math.floor(Math.random() * pool.length)];
            }
        }
        garble = out;
    }

    function decode() {
        if (!Theme.glitch || value.length === 0)
            return;
        lastRun = Date.now();
        progress = 0;
        running = true;
        scramble();
        anim.restart();
    }

    function appear() {
        if (Date.now() - lastRun > 1500)
            start.restart();
    }

    readonly property var win: Window.window

    Connections {
        target: root.win
        ignoreUnknownSignals: true
        function onVisibleChanged() {
            if (root.win && root.win.visible)
                root.appear();
        }
    }

    onVisibleChanged: if (visible)
        appear()
    Component.onCompleted: if (visible)
        appear()

    NumberAnimation {
        id: anim
        target: root
        property: "progress"
        from: 0
        to: 1
        duration: 1700
        onFinished: root.running = false
    }

    Timer {
        interval: 60
        repeat: true
        running: root.running
        onTriggered: root.scramble()
    }

    Timer {
        id: start
        interval: root.delay + 80 + Math.random() * 250
        onTriggered: {
            root.decode();
            if (root.resync)
                again.restart();
        }
    }

    Timer {
        id: again
        interval: 40000 + Math.random() * 50000
        onTriggered: {
            root.decode();
            again.interval = 40000 + Math.random() * 50000;
            again.restart();
        }
    }
}
