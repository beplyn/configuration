pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Failed systemd units (system and user) and the last rebuild, every minute.
Singleton {
    id: root

    // [{ scope: "system" | "user", unit: "name.service" }]
    property var failed: []
    // unix seconds: when the running generation was built, when flake.lock last changed
    property real builtAt: 0
    property real lockedAt: 0
    property int generation: 0

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!poll.running) poll.running = true
        }
    }

    Process {
        id: poll
        command: ["sh", "-c",
            "{ " + Theme.bin.systemctl + " --failed --plain --no-legend 2>/dev/null | sed 's/^/system /'; "
            + Theme.bin.systemctl + " --user --failed --plain --no-legend 2>/dev/null | sed 's/^/user /'; "
            + "stat -c %Y /nix/var/nix/profiles/system 2>/dev/null; "
            + "readlink /nix/var/nix/profiles/system 2>/dev/null; "
            + "git -C \"$HOME/dotfiles\" log -1 --format=%ct -- flake.lock 2>/dev/null; } "]
        stdout: StdioCollector {
            onStreamFinished: {
                const units = []
                const nums = []
                for (const line of text.split("\n")) {
                    const u = line.trim().split(/\s+/)
                    if (u[0] === "system" || u[0] === "user") {
                        units.push({ scope: u[0], unit: u[1] })
                    } else if (/^\d+$/.test(u[0])) {
                        nums.push(Number(u[0]))
                    } else {
                        const g = u[0].match(/^system-(\d+)-link$/)
                        if (g) root.generation = Number(g[1])
                    }
                }
                root.failed = units.filter(f => f.unit)
                root.builtAt = nums[0] ?? 0
                root.lockedAt = nums[1] ?? 0
            }
        }
    }
}
