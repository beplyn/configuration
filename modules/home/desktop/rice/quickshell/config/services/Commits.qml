pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Commits per day in ~/dotfiles for the commit map, read every 30 minutes.
Singleton {
    id: root

    // days of history the map reads
    readonly property int span: 105
    // "yyyy-MM-dd" -> commit count
    property var counts: ({})

    Timer {
        interval: 1800000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!read.running) read.running = true
        }
    }

    Process {
        id: read
        command: ["sh", "-c", "git -C \"$HOME/dotfiles\" log --all --since=\"$1 days ago\" --date=short --pretty=format:%ad 2>/dev/null", "sh", String(root.span + 1)]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = {}
                for (const line of text.split("\n")) {
                    const k = line.trim()
                    if (k !== "") m[k] = (m[k] || 0) + 1
                }
                root.counts = m
            }
        }
    }
}
