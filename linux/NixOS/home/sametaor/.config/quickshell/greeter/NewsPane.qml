import QtQuick
import qs.components
import qs.services

// Headlines of one source per page (arrows switch source, wheel scrolls, LOAD MORE adds ten), with a strip of parallel lines down the left side that slides upward like a conveyor belt
ChamferBox {
    id: root

    // [{ name, items, shown, state }] from Feeds; one page per source
    property var sources: []
    property int current: 0
    readonly property var page: sources[current] || null
    readonly property real pagerHeight: 44
    signal wanted(int index)
    signal loadMore(int index)

    onSourcesChanged: if (current >= sources.length)
        current = 0
    onCurrentChanged: {
        wanted(current);
        list.contentY = 0;
    }
    readonly property real strip: bigCut
    readonly property real headerHeight: 100
    readonly property real rowHeight: 64
    readonly property real textX: strip + 2

    property real cut: 22
    property real bigCut: 66
    cutTL: bigCut
    cutBR: cut
    lineWidth: 2
    lineColor: Theme.cyan
    fillColor: "#b00a0612"
    pattern: true
    patternUnit: 14
    patternStrength: 0.6

    // Lines x+y=c run parallel to the top-left chamfer (x+y=bigCut) and slide up into it, entering faded from the bottom.
    // Each line is a plain rotated rectangle and only its y changes, so nothing is re-tessellated while it moves.
    property real lineStep: 9
    property real stripeWidth: 1.5
    property real phase: 0

    NumberAnimation on phase {
        from: 0
        to: root.lineStep
        duration: 1200
        loops: Animation.Infinite
        running: root.visible
    }

    Item {
        width: root.strip
        height: root.height - 1
        clip: true

        Repeater {
            model: Math.ceil((root.height + root.strip) / root.lineStep) + 1

            Rectangle {
                required property int index
                readonly property real sum: root.bigCut + index * root.lineStep - root.phase

                x: -2
                y: sum + 2
                width: (root.strip + 4) * Math.SQRT2
                height: root.stripeWidth
                rotation: -45
                transformOrigin: Item.TopLeft
                antialiasing: true
                color: Theme.cyan
                opacity: 0.53 * Math.max(0, Math.min(1, (sum - root.bigCut - 1) / 4, (root.height - sum + root.strip / 2) / 150))
            }
        }
    }

    Rectangle {
        x: root.strip
        y: 0
        width: 2
        height: parent.height
        color: Theme.cyan
    }

    Text {
        x: root.textX
        width: parent.width - root.textX
        height: root.headerHeight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "NEWS"
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 40
    }

    // source switcher
    Item {
        id: pager
        x: root.textX
        y: root.headerHeight
        width: parent.width - root.textX
        height: root.pagerHeight

        Rectangle {
            width: parent.width
            height: 2
            color: Theme.cyan
        }

        Arrow {
            id: prev
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            width: 22
            height: 30
            dir: -1
            active: root.sources.length > 1
            onClicked: root.current = (root.current + root.sources.length - 1) % root.sources.length
        }

        Arrow {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            width: 22
            height: 30
            dir: 1
            active: root.sources.length > 1
            onClicked: root.current = (root.current + 1) % root.sources.length
        }

        Text {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 36
            anchors.rightMargin: 36
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: root.page ? root.page.name.toUpperCase() + (root.sources.length > 1 ? "  " + (root.current + 1) + "/" + root.sources.length : "") : ""
            color: Theme.yellow
            font.family: Theme.font
            font.pixelSize: 16
        }
    }

    Flickable {
        id: list
        x: root.textX
        y: root.headerHeight + root.pagerHeight
        width: parent.width - root.textX
        height: parent.height - y - root.cut
        contentWidth: width
        contentHeight: rows.height
        clip: true
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: rows
            width: list.width

            Repeater {
                model: root.page ? Math.min(root.page.shown, root.page.items.length) : 0

                Item {
                    required property int index
                    width: rows.width
                    height: root.rowHeight

                    Rectangle {
                        width: parent.width
                        height: 2
                        color: Theme.cyan
                    }

                    Item {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        clip: true

                        // long headlines scroll to their end and back so none is cut off
                        Text {
                            id: headline
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.page.items[parent.parent.index]
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 16

                            readonly property real overflow: Math.max(0, implicitWidth - parent.width + 4)

                            SequentialAnimation on x {
                                loops: Animation.Infinite
                                running: headline.overflow > 0 && root.visible
                                PauseAnimation {
                                    duration: 2000
                                }
                                NumberAnimation {
                                    to: -headline.overflow
                                    duration: Math.max(1000, headline.overflow * 40)
                                }
                                PauseAnimation {
                                    duration: 2000
                                }
                                NumberAnimation {
                                    to: 0
                                    duration: Math.max(1000, headline.overflow * 40)
                                    easing.type: Easing.InOutQuad
                                }
                            }
                        }
                    }
                }
            }

            // status line, or the button that reveals ten more
            Item {
                width: rows.width
                height: 64

                Rectangle {
                    width: parent.width
                    height: 2
                    color: Theme.cyan
                }

                readonly property bool more: !!root.page && root.page.shown < root.page.items.length

                Text {
                    anchors.fill: parent
                    visible: !parent.more
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: !root.page ? "" : root.page.state === "error" ? "FEED UNAVAILABLE" : root.page.items.length === 0 ? "LOADING" : "END OF FEED"
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 16
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 16
                    visible: parent.more
                    color: "transparent"
                    border.width: 2
                    border.color: moreArea.containsMouse ? Theme.yellow : Theme.magenta

                    Text {
                        anchors.centerIn: parent
                        text: "LOAD MORE"
                        color: parent.border.color
                        font.family: Theme.font
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: moreArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.loadMore(root.current)
                    }
                }
            }
        }
    }

    Rectangle {
        visible: list.contentHeight > list.height
        x: root.width - 7
        y: list.y + list.visibleArea.yPosition * list.height
        width: 3
        height: Math.max(12, list.visibleArea.heightRatio * list.height)
        color: Theme.cyan
        opacity: 0.8
    }
}
