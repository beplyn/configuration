import QtQuick
import QtQuick.Layouts
import qs.services

// A small flock of fish that swim together, bunch up and turn at the edges.
DeskCard {
    id: root

    readonly property int w: 240
    readonly property int h: 150
    readonly property int count: 36
    property var fish: []

    padding: Theme.padSm

    Component.onCompleted: {
        const f = []
        for (let i = 0; i < count; i++)
            f.push({ x: Math.random() * w, y: Math.random() * h,
                vx: (Math.random() - 0.5) * 2, vy: (Math.random() - 0.5) * 2 })
        fish = f
    }

    // one step of the flock: align, bunch up, keep apart, stay on the card
    function step() {
        for (const b of fish) {
            let ax = 0, ay = 0, cx = 0, cy = 0, sx = 0, sy = 0, n = 0
            for (const o of fish) {
                if (o === b) continue
                const dx = o.x - b.x, dy = o.y - b.y
                const d2 = dx * dx + dy * dy
                if (d2 < 900) {
                    n++
                    ax += o.vx; ay += o.vy
                    cx += o.x; cy += o.y
                    if (d2 < 120) { sx -= dx; sy -= dy }
                }
            }
            if (n > 0) {
                b.vx += (ax / n - b.vx) * 0.05 + (cx / n - b.x) * 0.002 + sx * 0.03
                b.vy += (ay / n - b.vy) * 0.05 + (cy / n - b.y) * 0.002 + sy * 0.03
            }
            // turn back from the edges
            if (b.x < 24) b.vx += 0.25
            if (b.x > w - 24) b.vx -= 0.25
            if (b.y < 24) b.vy += 0.25
            if (b.y > h - 24) b.vy -= 0.25
            // a speed band, so they keep moving but never blur
            const sp = Math.hypot(b.vx, b.vy)
            const k = Math.min(2.4, Math.max(0.9, sp)) / (sp || 1)
            b.vx *= k
            b.vy *= k
            b.x += b.vx
            b.y += b.vy
        }
    }

    Canvas {
        id: canvas
        Layout.preferredWidth: root.w
        Layout.preferredHeight: root.h

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.fillStyle = Theme.accent
            for (const b of root.fish) {
                ctx.save()
                ctx.translate(b.x, b.y)
                ctx.rotate(Math.atan2(b.vy, b.vx))
                ctx.beginPath()
                ctx.moveTo(6, 0)
                ctx.lineTo(-4, 3.5)
                ctx.lineTo(-2, 0)
                ctx.lineTo(-4, -3.5)
                ctx.closePath()
                ctx.fill()
                ctx.restore()
            }
        }
    }

    Timer {
        interval: 33
        running: root.visible
        repeat: true
        onTriggered: {
            root.step()
            canvas.requestPaint()
        }
    }
}
