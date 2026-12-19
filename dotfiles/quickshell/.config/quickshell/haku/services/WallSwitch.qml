pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Changing the wallpaper with a transition. hyprpaper swaps at once, so the new
// picture is first drawn over the old by the shell (wallpapers/WallTransition: a
// slanted wipe on every monitor, under the windows); once it covers the screen,
// `wallpaper set` hands it to hyprpaper and the drawing goes away.
Singleton {
    id: root

    // the picture coming in, while a transition runs
    property string source: ""
    property bool active: false
    // monitors whose wipe has finished
    property int done: 0

    function change(path) {
        if (path === "" || root.active) return
        root.source = path
        root.done = 0
        root.active = true
        safety.restart()
    }

    // a random one of the folder, like `wallpaper random`, but through the wipe
    function random() {
        if (!pick.running) pick.running = true
    }

    // a monitor's wipe is over; when all are, the real wallpaper follows
    function screenDone() {
        root.done++
        if (root.done >= Quickshell.screens.length) root.commit()
    }

    function commit() {
        safety.stop()
        if (!setter.running) setter.running = true
    }

    Process {
        id: setter
        command: [Theme.bin.wallpaper, "set", root.source]
        // hyprpaper decodes it after the call returns: a moment more before letting go
        onExited: release.restart()
    }

    Timer {
        id: release
        interval: 450
        onTriggered: root.active = false
    }

    // a picture that never loads doesn't leave the wipe up
    Timer {
        id: safety
        interval: 6000
        onTriggered: root.commit()
    }

    Process {
        id: pick
        command: ["sh", "-c", "now=$(readlink \"$HOME/.cache/wallpapers/current.jpg\"); "
            + "find \"$HOME/.cache/wallpapers\" -maxdepth 1 -name '*.jpg' ! -name current.jpg | grep -vxF \"$now\" | shuf -n1"]
        stdout: StdioCollector {
            onStreamFinished: root.change(text.trim())
        }
    }

    IpcHandler {
        target: "wallpaper"
        function set(path: string): void { root.change(path) }
        function random(): void { root.random() }
    }
}
