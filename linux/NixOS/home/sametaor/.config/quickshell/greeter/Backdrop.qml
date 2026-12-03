import QtQuick
import qs.components
import qs.services

// Dark violet wash, faint grid and a frame that echoes the bar's chamfers
Item {
    Rectangle {
        anchors.fill: parent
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

    ChamferBox {
        anchors.fill: parent
        anchors.margins: 28
        cutTL: 44
        cutBR: 44
        lineWidth: 2
        lineColor: Theme.violet
        fillColor: "transparent"
        innerStripes: ({
                "tl": 1,
                "br": 2
            })
        innerStripeColor: Theme.violet
    }
}
