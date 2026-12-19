pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The followed player and its spectrum: one cava for the island and the dashboard,
// running only while something plays.
Singleton {
    id: root

    readonly property var player: Session.player
    readonly property bool playing: player?.isPlaying ?? false
    // bar heights 0..7, as cava.conf's ascii range gives them
    property var spectrum: []

    function time(secs) {
        const s = Math.max(0, Math.floor(secs))
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
    }

    Process {
        running: root.playing
        command: [Theme.bin.cava, "-p", Theme.bin.cavaConfig]
        stdout: SplitParser {
            onRead: line => root.spectrum = line.split(";").filter(v => v !== "").map(Number)
        }
        onRunningChanged: if (!running) root.spectrum = []
    }
}
