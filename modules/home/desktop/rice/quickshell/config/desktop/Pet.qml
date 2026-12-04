import QtQuick
import QtQuick.Layouts
import qs.services

// Two kittens that follow the CPU: curled up and cuddling when the machine is
// idle, sitting side by side playing when it works, bouncing about when flat out.
DeskCard {
    id: root

    readonly property string mood: Stats.cpu < 15 ? "asleep" : Stats.cpu < 60 ? "awake" : "busy!"
    readonly property string label: Stats.cpu < 15 ? "cuddling" : Stats.cpu < 60 ? "playing" : "zoomies!"
    property real t: 0

    padding: Theme.padMd
    spacing: Theme.gapXs

    // one kitten, its body centre at (x, y), scaled by s
    function kitten(ctx, x, y, s, color, pose) {
        const hx = pose === "curl" ? x - 18 * s : x
        const hy = pose === "curl" ? y - 6 * s : y - 24 * s
        const hr = 10 * s
        ctx.fillStyle = color
        ctx.strokeStyle = color
        ctx.lineCap = "round"
        ctx.lineWidth = 4 * s

        // tail
        ctx.beginPath()
        if (pose === "curl") {
            ctx.moveTo(x + 20 * s, y + 4 * s)
            ctx.quadraticCurveTo(x + 34 * s, y + 20 * s, x - 4 * s, y + 14 * s)
        } else if (pose === "sit") {
            const sway = Math.sin(root.t * 0.2) * 6 * s
            ctx.moveTo(x + 12 * s, y + 14 * s)
            ctx.quadraticCurveTo(x + 30 * s + sway, y + 10 * s, x + 26 * s + sway, y - 6 * s)
        } else {
            ctx.moveTo(x + 12 * s, y + 14 * s)
            ctx.quadraticCurveTo(x + 22 * s, y + 4 * s, x + 18 * s, y - 18 * s)
        }
        ctx.stroke()

        // body
        ctx.beginPath()
        if (pose === "curl") ctx.ellipse(x - 24 * s, y - 12 * s, 48 * s, 24 * s)
        else ctx.ellipse(x - 16 * s, y - 20 * s, 32 * s, 40 * s)
        ctx.fill()

        // head
        ctx.beginPath()
        ctx.arc(hx, hy, hr, 0, Math.PI * 2)
        ctx.fill()

        // ears
        ctx.beginPath()
        ctx.moveTo(hx - 9 * s, hy - 5 * s)
        ctx.lineTo(hx - 8 * s, hy - 17 * s)
        ctx.lineTo(hx - 1 * s, hy - 8 * s)
        ctx.moveTo(hx + 1 * s, hy - 8 * s)
        ctx.lineTo(hx + 8 * s, hy - 17 * s)
        ctx.lineTo(hx + 9 * s, hy - 5 * s)
        ctx.fill()

        // face: closed eyes asleep, dots awake, wide ones when busy
        ctx.strokeStyle = Theme.mantle
        ctx.fillStyle = Theme.mantle
        ctx.lineWidth = 2 * s
        for (const side of [-1, 1]) {
            const ex = hx + side * 4 * s
            const ey = hy - 1 * s
            if (pose === "curl") {
                ctx.beginPath()
                ctx.arc(ex, ey, 2.5 * s, 0.1 * Math.PI, 0.9 * Math.PI)
                ctx.stroke()
            } else {
                ctx.beginPath()
                ctx.arc(ex, ey, (pose === "alert" ? 3 : 2.2) * s, 0, Math.PI * 2)
                ctx.fill()
            }
        }
        // mouth, awake only
        if (pose !== "curl") {
            ctx.beginPath()
            ctx.arc(hx, hy + 4 * s, 2.5 * s, 0.1 * Math.PI, 0.9 * Math.PI)
            ctx.stroke()
        }
        ctx.strokeStyle = color
        ctx.fillStyle = color
    }

    Canvas {
        id: pet
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 160
        Layout.preferredHeight: 120

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const cx = width / 2
            const cy = height / 2 + 10

            if (root.mood === "asleep") {
                // one kitten's head on the other's back; a heart floats above
                const breathe = Math.sin(root.t * 0.05) * 1.5
                root.kitten(ctx, cx - 10, cy + 12 + breathe, 0.9, Theme.accent, "curl")
                root.kitten(ctx, cx + 14, cy + 12 + breathe, 0.9, Theme.orange, "curl")
                const pulse = 0.6 + 0.4 * Math.sin(root.t * 0.08)
                ctx.globalAlpha = pulse
                ctx.fillStyle = Theme.red
                ctx.font = "12px " + Theme.font
                ctx.fillText("♥", cx + 2, cy - 28 - breathe)
                ctx.globalAlpha = 1
            } else if (root.mood === "awake") {
                // side by side, tails swaying
                const bob = Math.sin(root.t * 0.2) * 2
                root.kitten(ctx, cx - 28, cy + 14 + bob, 1, Theme.accent, "sit")
                root.kitten(ctx, cx + 28, cy + 14 - bob, 1, Theme.orange, "sit")
            } else {
                // hopping out of step, tails up
                const a = Math.sin(root.t * 0.6) * 9
                const b = Math.sin(root.t * 0.6 + Math.PI) * 9
                root.kitten(ctx, cx - 28, cy + 14 + a, 1, Theme.accent, "alert")
                root.kitten(ctx, cx + 28, cy + 14 + b, 1, Theme.orange, "alert")
            }
        }
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: root.label + "  ·  cpu " + Stats.cpu + "%"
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
