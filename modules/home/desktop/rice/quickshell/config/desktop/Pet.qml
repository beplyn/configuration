import QtQuick
import QtQuick.Layouts
import qs.services

// A creature that follows the CPU: asleep when the machine is idle, awake
// when it is working, bouncing when it is flat out.
DeskCard {
    id: root

    readonly property string mood: Stats.cpu < 15 ? "asleep" : Stats.cpu < 60 ? "awake" : "busy!"
    property real t: 0

    padding: Theme.padMd
    spacing: Theme.gapXs

    Canvas {
        id: pet
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 160
        Layout.preferredHeight: 120

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)

            const asleep = root.mood === "asleep"
            const busy = root.mood === "busy!"
            // breathing when asleep, quick bobbing when busy
            const rate = asleep ? 0.05 : busy ? 0.6 : 0.2
            const bob = Math.sin(root.t * rate) * (busy ? 9 : asleep ? 2 : 4)
            const cx = width / 2, cy = height / 2 + 8 + bob
            const rx = 46 + (asleep ? Math.sin(root.t * 0.05) * 2 : 0)
            const ry = 38 + (asleep ? Math.sin(root.t * 0.05) * 2 : 0)

            // body
            ctx.fillStyle = Theme.accent
            ctx.beginPath()
            ctx.ellipse(cx - rx, cy - ry, rx * 2, ry * 2)
            ctx.fill()

            // eyes: closed arcs when asleep, dots otherwise
            ctx.strokeStyle = Theme.mantle
            ctx.fillStyle = Theme.mantle
            ctx.lineWidth = 3
            for (const side of [-1, 1]) {
                const ex = cx + side * 18, ey = cy - 6
                if (asleep) {
                    ctx.beginPath()
                    ctx.arc(ex, ey, 6, 0.1 * Math.PI, 0.9 * Math.PI)
                    ctx.stroke()
                } else {
                    ctx.beginPath()
                    ctx.arc(ex, ey, busy ? 5 : 4.5, 0, Math.PI * 2)
                    ctx.fill()
                }
            }

            // mouth: a line asleep, a grin awake, a wide one when busy
            ctx.beginPath()
            if (asleep) {
                ctx.moveTo(cx - 6, cy + 14)
                ctx.lineTo(cx + 6, cy + 14)
            } else {
                ctx.arc(cx, cy + 12, busy ? 9 : 6, 0.1 * Math.PI, 0.9 * Math.PI)
            }
            ctx.stroke()
        }
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: root.mood + "  ·  cpu " + Stats.cpu + "%"
        color: root.mood === "busy!" ? Theme.red : Theme.subtext
        font.family: Theme.font
        font.features: Theme.numeric
        font.pointSize: Theme.popupFontSize - 1
    }

    Timer {
        interval: 50
        running: root.visible
        repeat: true
        onTriggered: {
            root.t += 1
            pet.requestPaint()
        }
    }
}
