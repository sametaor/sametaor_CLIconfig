import QtQuick
import Quickshell
import qs.components
import qs.services

// User photo in a chamfered frame; a placeholder glyph when there is none
Item {
    id: root

    property string user
    readonly property string dir: Quickshell.env("SAMWAVE_AVATARS") || ""
    readonly property string home: Quickshell.env("HOME") || ""
    readonly property var candidates: [dir ? "file://" + dir + "/" + user : "", home ? "file://" + home + "/.face" : "", "file:///var/lib/AccountsService/icons/" + user].filter(s => s)
    property int tryIndex: 0

    onUserChanged: tryIndex = 0

    width: 150
    height: 140

    Text {
        anchors.centerIn: parent
        visible: photo.status !== Image.Ready
        text: String.fromCodePoint(0xF0004)
        color: Theme.dim
        font.family: Theme.iconFont
        font.pixelSize: 84
    }

    Image {
        id: photo
        anchors.fill: parent
        anchors.margins: 11
        source: root.candidates[root.tryIndex] || ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        onStatusChanged: {
            if (status === Image.Error && root.tryIndex < root.candidates.length - 1)
                root.tryIndex++;
        }
    }

    ChamferBox {
        anchors.fill: parent
        cutTL: 18
        cutBR: 18
        lineWidth: 2
        lineColor: Theme.cyan
        fillColor: "transparent"
        pattern: true
        patternUnit: 8
        innerStripes: ({
                "tl": 2
            })
    }
}
