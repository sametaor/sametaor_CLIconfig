import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.components
import qs.services

// One notification, used by the toasts (with action buttons) and by the control panel history.
// Concept shape: an icon pocket on the left, then the text, chamfered on three corners;
// `flip` alternates which corners are cut (TL+BR vs BL+TR) so a stack of cards interlocks.
Item {
    id: root

    property string app: ""
    property string icon: ""
    property string entry: ""         // desktop-entry hint sent by the app, if any
    property string summary: ""
    property string body: ""
    property int urgency: NotificationUrgency.Normal
    property real time: 0
    property var actions: []          // [{ text, invoke: function }]
    property bool compact: false      // history rows show two body lines instead of four
    property bool flip: false
    property real cut: 18             // chamfer size

    signal closeClicked

    readonly property color lineColor: urgency === NotificationUrgency.Critical ? Theme.magenta : Theme.cyan
    // each app gets one of four accents for its icon pocket
    readonly property var accents: ["#7CFF1A", Theme.cyan, Theme.magenta, Theme.yellow]
    readonly property color accent: {
        let h = 0;
        for (let i = 0; i < app.length; i++)
            h = (h * 31 + app.charCodeAt(i)) % 997;
        return urgency === NotificationUrgency.Critical ? Theme.magenta : accents[h % accents.length];
    }
    readonly property bool hovered: hover.hovered
    readonly property real pocketWidth: 72

    // the app's own launcher icon first (desktop entry from the hint, then by app name), then the icon the
    // notification carried, then guesses from the names
    function iconUrl(name) {
        if (!name)
            return "";
        if (name.startsWith("/"))
            return "file://" + name;
        if (name.startsWith("file://"))
            return name;
        return Quickshell.iconPath(name, true);
    }

    readonly property string iconSource: {
        let e = null;
        if (entry !== "")
            e = DesktopEntries.byId(entry) || DesktopEntries.heuristicLookup(entry);
        if (!e && app !== "")
            e = DesktopEntries.heuristicLookup(app);
        const lower = app.toLowerCase();
        const names = [e ? e.icon : "", icon, entry, lower, lower.replace(/\s+/g, "-")];
        for (const n of names) {
            const url = iconUrl(n);
            if (url)
                return url;
        }
        return "";
    }

    implicitHeight: Math.max(84, content.implicitHeight + 24)

    HoverHandler {
        id: hover
    }

    ChamferBox {
        glitch: true
        anchors.fill: parent
        cutTL: root.flip ? root.cut : 0
        cutBL: root.flip ? 0 : root.cut
        cutTR: root.flip ? 0 : root.cut
        cutBR: root.flip ? root.cut : 0
        fillColor: root.hovered ? "#f01a1030" : Theme.panelFill
        lineColor: root.lineColor
        lineWidth: 2
    }

    // divider between the icon pocket and the text
    Rectangle {
        x: root.pocketWidth
        y: 0
        width: 2
        height: parent.height
        color: root.lineColor
    }

    Rectangle {
        x: (root.pocketWidth - width) / 2 + 2
        anchors.verticalCenter: parent.verticalCenter
        width: 38
        height: 38
        radius: 10
        color: "transparent"
        border.width: 3
        border.color: root.accent

        Image {
            id: appIcon
            anchors.centerIn: parent
            width: 22
            height: 22
            visible: status === Image.Ready
            source: root.iconSource
            sourceSize: Qt.size(44, 44)
            fillMode: Image.PreserveAspectFit
        }
        Text {
            anchors.centerIn: parent
            visible: !appIcon.visible
            text: root.app.length > 0 ? root.app[0].toUpperCase() : "?"
            color: root.accent
            font.family: Theme.font
            font.pixelSize: 18
            font.bold: true
        }
    }

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.leftMargin: root.pocketWidth + 12
        anchors.right: parent.right
        anchors.rightMargin: 22
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Text {
                Layout.fillWidth: true
                text: root.app
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 16
                elide: Text.ElideRight
            }
            Text {
                visible: !root.hovered
                text: root.time > 0 ? Notifs.ago(root.time) : ""
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 10
            }
            Text {
                visible: root.hovered
                text: String.fromCodePoint(0xF0156)
                color: closeArea.containsMouse ? Theme.yellow : Theme.dim
                font.family: Theme.iconFont
                font.pixelSize: 13

                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeClicked()
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: root.summary !== ""
            text: root.summary
            color: Theme.cyan
            font.family: Theme.font
            font.pixelSize: 12
            font.bold: true
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            visible: root.body !== ""
            text: root.body
            textFormat: Text.StyledText
            color: Theme.text
            opacity: 0.8
            font.family: Theme.font
            font.pixelSize: 11
            wrapMode: Text.Wrap
            maximumLineCount: root.compact ? 2 : 4
            elide: Text.ElideRight
        }

        RowLayout {
            visible: root.actions.length > 0
            Layout.fillWidth: true
            Layout.topMargin: 4
            spacing: 6

            Repeater {
                model: root.actions

                delegate: Rectangle {
                    id: actionBtn
                    required property var modelData
                    Layout.preferredHeight: 20
                    Layout.preferredWidth: actionLabel.implicitWidth + 16
                    color: actionArea.containsMouse ? Theme.hoverFill : "transparent"
                    border.width: 1
                    border.color: Theme.cyan

                    Text {
                        id: actionLabel
                        anchors.centerIn: parent
                        text: actionBtn.modelData.text
                        color: Theme.yellow
                        font.family: Theme.font
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: actionArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: actionBtn.modelData.invoke()
                    }
                }
            }
        }
    }
}
