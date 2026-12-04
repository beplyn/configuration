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

    // a kitten standing or sitting, drawn in its own space so it can turn and tilt.
    // o: facing (1 or -1), running, tailSway (-1..1), headTilt, blink, legPhase, squash
    function standing(ctx, x, y, s, color, o) {
        ctx.save()
        ctx.translate(x, y)
        ctx.scale(o.facing * s, s)
        ctx.fillStyle = color
        ctx.strokeStyle = color
        ctx.lineCap = "round"

        // legs: a front and a hind pair, each with a knee and a round paw.
        // they stride when running and stay planted when sitting.
        const legs = o.running
            ? [[6, 0], [2, Math.PI], [-6, Math.PI], [-10, 0]]
            : [[6, 0], [1, 0]]
        ctx.lineWidth = 4.5
        for (const [lx, phase] of legs) {
            const swing = o.running ? Math.sin(o.legPhase + phase) * 0.6 : 0
            const kx = lx + swing * 3
            const fx = lx + swing * 7 + 1
            ctx.beginPath()
            ctx.moveTo(lx, 12)
            ctx.lineTo(kx, 18)
            ctx.lineTo(fx, 23)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(fx + 2, 22, 3, 0, Math.PI * 2)
            ctx.fill()
        }

        // tail: up and swaying while running, low and swaying when sitting
        ctx.lineWidth = 4
        ctx.beginPath()
        ctx.moveTo(12, 12)
        if (o.running)
            ctx.quadraticCurveTo(22, 2, 16 + o.tailSway * 4, -14)
        else
            ctx.quadraticCurveTo(30 + o.tailSway * 6, 10, 26 + o.tailSway * 6, -6)
        ctx.stroke()

        // body, squashed or stretched around its base
        ctx.save()
        ctx.translate(0, 20)
        ctx.scale(1 - o.squash * 0.5, 1 + o.squash)
        ctx.translate(0, -20)
        ctx.beginPath()
        ctx.ellipse(-16, -20, 32, 40)
        ctx.fill()
        ctx.restore()

        // haunch: the rounded hind thigh at the back, where a cat's weight sits
        ctx.beginPath()
        ctx.ellipse(-16, -6, 20, 22)
        ctx.fill()

        // head, tilting on the neck
        ctx.save()
        ctx.translate(0, -14)
        ctx.rotate(o.headTilt)
        ctx.translate(0, -10)
        ctx.beginPath()
        ctx.arc(0, 0, 10, 0, Math.PI * 2)
        ctx.fill()
        ctx.beginPath()
        ctx.moveTo(-9, -5)
        ctx.lineTo(-8, -17)
        ctx.lineTo(-1, -8)
        ctx.moveTo(1, -8)
        ctx.lineTo(8, -17)
        ctx.lineTo(9, -5)
        ctx.fill()

        // eyes: closed while blinking, wide when running
        ctx.strokeStyle = Theme.mantle
        ctx.fillStyle = Theme.mantle
        ctx.lineWidth = 2
        for (const ex of [-4, 4]) {
            ctx.beginPath()
            if (o.blink) {
                ctx.arc(ex, -1, 2.5, 0.1 * Math.PI, 0.9 * Math.PI)
                ctx.stroke()
            } else {
                ctx.arc(ex, -1, o.running ? 3 : 2.2, 0, Math.PI * 2)
                ctx.fill()
            }
        }
        ctx.beginPath()
        ctx.arc(0, 4, 2.5, 0.1 * Math.PI, 0.9 * Math.PI)
        ctx.stroke()
        ctx.restore()

        ctx.restore()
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
                // sitting side by side, facing each other: breathing, tilting, blinking
                const breathe = Math.sin(root.t * 0.1) * 0.03
                for (const side of [-1, 1]) {
                    const cat = side < 0 ? Theme.accent : Theme.orange
                    root.standing(ctx, cx + side * 28, cy + 14, 1, cat, {
                        facing: -side,
                        running: false,
                        tailSway: Math.sin(root.t * 0.12 + side),
                        headTilt: Math.sin(root.t * 0.05 + side * 1.3) * 0.15,
                        blink: ((root.t + (side > 0 ? 35 : 0)) % 70) < 3,
                        legPhase: 0,
                        squash: breathe
                    })
                }
            } else {
                // zoomies: both run the same loop, out of step, flipping at each turn
                for (let i = 0; i < 2; i++) {
                    const th = root.t * 0.12 + i * Math.PI
                    const hop = Math.abs(Math.sin(th * 2))
                    const dir = -Math.sign(Math.sin(th)) || 1
                    root.standing(ctx, cx + 50 * Math.cos(th), cy + 14 - 14 * hop, 1, i ? Theme.orange : Theme.accent, {
                        facing: dir,
                        running: true,
                        tailSway: Math.sin(root.t * 0.4 + i),
                        headTilt: 0.1 * dir,
                        blink: false,
                        legPhase: th * 8,
                        squash: 0.12 * (1 - hop) - 0.05 * hop
                    })
                }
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
