import QtQuick
import QtQuick.Layouts
import qs.services

// Two kittens that follow the CPU. Sitting, alert, scratching and running are
// frames of oneko.gif from adryd325/oneko.js (MIT, see oneko.LICENSE.txt); the
// cuddle is drawn on a canvas.
DeskCard {
    id: root

    readonly property string mood: Stats.cpu < 15 ? "asleep" : Stats.cpu < 60 ? "awake" : "busy!"
    readonly property string label: Stats.cpu < 15 ? "cuddling" : Stats.cpu < 60 ? "playing" : "zoomies!"
    property real t: 0

    // oneko.gif frames as [column, row] on its 32px grid, from oneko.js
    readonly property var poses: ({
        idle: [[3, 3]],
        alert: [[7, 3]],
        scratchSelf: [[5, 0], [6, 0], [7, 0]],
        N: [[1, 2], [1, 3]],
        NE: [[0, 2], [0, 3]],
        E: [[3, 0], [3, 1]],
        SE: [[5, 1], [5, 2]],
        S: [[6, 3], [7, 2]],
        SW: [[5, 3], [6, 1]],
        W: [[4, 2], [4, 3]],
        NW: [[1, 0], [1, 1]]
    })

    padding: Theme.padMd
    spacing: Theme.gapXs

    // a direction name from a movement vector, as oneko.js names them
    function direction(dx, dy) {
        const len = Math.sqrt(dx * dx + dy * dy) || 1
        let d = ""
        if (dy / len > 0.5) d += "S"
        if (dy / len < -0.5) d += "N"
        if (dx / len > 0.5) d += "E"
        if (dx / len < -0.5) d += "W"
        return d || "E"
    }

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
        ctx.moveTo(x + 20 * s, y + 4 * s)
        ctx.quadraticCurveTo(x + 34 * s, y + 20 * s, x - 4 * s, y + 14 * s)
        ctx.stroke()

        // body
        ctx.beginPath()
        ctx.ellipse(x - 24 * s, y - 12 * s, 48 * s, 24 * s)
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

        // closed eyes
        ctx.strokeStyle = Theme.mantle
        ctx.lineWidth = 2 * s
        for (const side of [-1, 1]) {
            ctx.beginPath()
            ctx.arc(hx + side * 4 * s, hy - 1 * s, 2.5 * s, 0.1 * Math.PI, 0.9 * Math.PI)
            ctx.stroke()
        }
        ctx.strokeStyle = color
        ctx.fillStyle = color
    }

    // one oneko sprite; pose is a list of frames, stepped by the shared clock
    component Cat: Image {
        id: cat
        required property var pose
        property real offset: 0
        readonly property var frame: pose[Math.floor(root.t / 6 + offset) % pose.length]

        width: 64
        height: 64
        source: Qt.resolvedUrl("oneko.gif")
        smooth: false
        fillMode: Image.PreserveAspectFit
        sourceClipRect: Qt.rect(frame[0] * 32, frame[1] * 32, 32, 32)
    }

    Item {
        id: stage
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 160
        Layout.preferredHeight: 120

        Canvas {
            id: cuddle
            anchors.fill: parent
            visible: root.mood === "asleep"
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                const cx = width / 2
                const cy = height / 2 + 10
                // one kitten's head on the other's back; a heart floats above
                const breathe = Math.sin(root.t * 0.05) * 1.5
                root.kitten(ctx, cx - 10, cy + 12 + breathe, 0.9, Theme.accent, "curl")
                root.kitten(ctx, cx + 14, cy + 12 + breathe, 0.9, Theme.orange, "curl")
                ctx.globalAlpha = 0.6 + 0.4 * Math.sin(root.t * 0.08)
                ctx.fillStyle = Theme.red
                ctx.font = "12px sans-serif"
                ctx.fillText("♥", cx + 2, cy - 28 - breathe)
                ctx.globalAlpha = 1
            }
        }

        // awake: side by side, facing each other; the right one mirrored
        Cat {
            x: 26
            y: 28
            visible: root.mood === "awake"
            pose: (root.t % 100) < 12 ? root.poses.scratchSelf : root.poses.idle
        }
        Cat {
            x: 70
            y: 28
            visible: root.mood === "awake"
            transform: Scale { origin.x: 32; xScale: -1 }
            pose: (root.t % 100) < 12 ? root.poses.scratchSelf : root.poses.idle
            offset: 0.5
        }

        // busy: both run the same loop, out of step, turning at each end
        Cat {
            visible: root.mood === "busy!"
            x: 80 + 50 * Math.cos(root.t * 0.12) - 32
            y: 60 + 14 * Math.sin(root.t * 0.12) - 32
            pose: root.poses[root.direction(-50 * Math.sin(root.t * 0.12), 14 * Math.cos(root.t * 0.12))]
        }
        Cat {
            visible: root.mood === "busy!"
            x: 80 + 50 * Math.cos(root.t * 0.12 + Math.PI) - 32
            y: 60 + 14 * Math.sin(root.t * 0.12 + Math.PI) - 32
            pose: root.poses[root.direction(-50 * Math.sin(root.t * 0.12 + Math.PI), 14 * Math.cos(root.t * 0.12 + Math.PI))]
            offset: 0.5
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
            if (root.mood === "asleep") cuddle.requestPaint()
        }
    }
}
