import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.services

RowLayout {
    id: root
    spacing: 10

    // The logo beside the tag name, first match wins:
    //   1. CYBERBAR_LOGO: a glyph or an image path (png/svg/...)
    //   2. a file named logo.png / logo.svg next to shell.qml
    //   3. the distro logo (LOGO= in /etc/os-release)
    property string logo: Quickshell.env("CYBERBAR_LOGO") || ""
    property string distroIcon: ""
    property real logoSize: 32
    property real logoInset: 3          // images are drawn this much smaller on every side

    readonly property bool logoIsImage: /^(\/|file:|~)|\.(png|svg|jpe?g|webp)$/i.test(logo)
    readonly property string logoSource: {
        if (logoIsImage)
            return logo.startsWith("~") ? Quickshell.env("HOME") + logo.substring(1) : (logo.startsWith("/") ? "file://" + logo : logo);
        return "";
    }

    FileView {
        path: "/etc/os-release"
        printErrors: false
        onLoaded: {
            const m = text().match(/^LOGO=(.*)$/m);
            root.distroIcon = m ? m[1].replace(/"/g, "").trim() : "";
        }
    }

    Item {
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredWidth: root.logoSize
        Layout.preferredHeight: root.logoSize

        // 1+2: CYBERBAR_LOGO image, or logo.png / logo.svg next to shell.qml
        Image {
            id: logoImage
            property string ext: "png"
            anchors.fill: parent
            anchors.margins: root.logoInset
            visible: status === Image.Ready
            source: root.logoIsImage ? root.logoSource : (root.logo === "" ? Quickshell.shellPath("logo." + ext) : "")
            sourceSize: Qt.size(root.logoSize * 2, root.logoSize * 2)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            onStatusChanged: if (status === Image.Error && ext === "png")
                ext = "svg"
        }

        // 3: the distro logo
        Image {
            anchors.fill: parent
            anchors.margins: root.logoInset
            visible: !logoImage.visible && status === Image.Ready
            source: root.logo === "" && root.distroIcon !== "" ? Quickshell.iconPath(root.distroIcon, true) : ""
            sourceSize: Qt.size(root.logoSize * 2, root.logoSize * 2)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }

        // glyph logo, also the fallback while an image is missing or still loading
        Text {
            anchors.centerIn: parent
            visible: !logoImage.visible && !(root.logo === "" && root.distroIcon !== "")
            text: root.logoIsImage || root.logo === "" ? "󰛡" : root.logo
            color: Theme.yellow
            font.pixelSize: root.logoSize
        }
    }

    ColumnLayout {
        spacing: 0
        Layout.alignment: Qt.AlignVCenter
        // Limits the width so window titles don't bleed into the angled geometric cuts
        Layout.maximumWidth: 280

        Text {
            text: (Compositor.mango ? "Tag " : "Workspace ") + Compositor.activeId
            color: Theme.text
            font.bold: true
            font.family: Theme.font
            font.pixelSize: 14
        }
        Text {
            // Actively tracks the focused window title
            text: Compositor.focusedTitle !== "" ? Compositor.focusedTitle : "System Idle"
            color: Theme.cyan
            font.family: Theme.font
            font.pixelSize: 12
            // These two properties must be paired for QML to truncate the text properly
            Layout.fillWidth: true
            elide: Text.ElideRight
        }
    }
}
