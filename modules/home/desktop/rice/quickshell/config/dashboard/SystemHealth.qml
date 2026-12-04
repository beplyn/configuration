import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.widgets

// Failed systemd units, with their logs in a terminal, and the last rebuild.
Surface {
    id: root

    padding: Theme.padMd
    spacing: Theme.gapXs

    function ago(ts) {
        if (!ts) return "never"
        const s = Date.now() / 1000 - ts
        if (s < 3600) return Math.max(1, Math.floor(s / 60)) + " min ago"
        if (s < 86400) return Math.floor(s / 3600) + " h ago"
        return Math.floor(s / 86400) + " d ago"
    }

    // the last 60 journal lines of every failed unit, in a terminal that waits
    function openLogs() {
        const cmds = Health.failed.map(f => {
            const jc = f.scope === "user" ? Theme.bin.journalctl + " --user" : Theme.bin.journalctl
            return "echo '== " + f.unit + "'; " + jc + " -u " + f.unit + " -n 60 --no-pager"
        })
        Quickshell.execDetached([Theme.bin.terminal, "start", "--", "sh", "-c", cmds.join("; ") + "; echo; read -r -p 'enter to close ' _"])
    }

    RowLayout {
        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: "FAILED UNITS"
            color: Theme.muted
            font.family: Theme.font
            font.pointSize: Theme.popupFontSize - 2
            font.letterSpacing: 2
        }
        Text {
            text: Health.failed.length === 0 ? "none" : String(Health.failed.length)
            color: Health.failed.length === 0 ? Theme.green : Theme.red
            font.family: Theme.font
            font.features: Theme.numeric
            font.pointSize: Theme.popupFontSize
        }
    }

    Repeater {
        model: Health.failed.slice(0, 6)

        Text {
            required property var modelData
            Layout.fillWidth: true
            text: modelData.unit + (modelData.scope === "user" ? "  · user" : "")
            elide: Text.ElideRight
            color: Theme.foreground
            font.family: Theme.font
            font.pointSize: Theme.popupFontSize - 1
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: Theme.gapXs

        Text {
            Layout.fillWidth: true
            text: "built " + root.ago(Health.builtAt) + "  ·  gen " + Health.generation + "  ·  flake.lock " + root.ago(Health.lockedAt)
            elide: Text.ElideRight
            color: Theme.subtext
            font.family: Theme.font
            font.pointSize: Theme.micro
        }
        IconButton {
            visible: Health.failed.length > 0
            icon: Icons.file
            label: "logs"
            tint: Theme.red
            onClicked: root.openLogs()
        }
    }
}
