pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Session restore: which apps sit on which workspace, saved every minute. At the
// first shell start of a Hyprland session a notification offers them back; each
// app is started again and its windows go back to their workspaces (hyprsplit's
// ids, so the monitor follows), without taking focus. Apps already open by then
// (autostarted) are left alone. No tool does this for Hyprland 0.57's Lua
// dispatch (hyprsession sends the old `dispatch exec [rules]`).
Singleton {
    id: root

    // [{ cls, cmd: [argv], workspaces: [ids] }], one per process
    property var saved: []
    // saving waits until the offer is answered, or the old session would be
    // overwritten by the half-started new one
    property bool armed: false
    // windows still to place: [{ cls, ws, until }]
    property var pending: []

    // never saved: games, the shell's own surfaces, helpers
    readonly property var skip: /^(steam_app_\d+|cs2|gamescope|.*\.exe|hl2_linux|haku-.*|xdg-desktop-portal.*|pinentry.*|.*polkit.*|org\.quickshell)$/i

    function candidates() {
        const open = Hyprland.toplevels.values.map(t => t.lastIpcObject?.class ?? "")
        return saved.filter(s => !open.includes(s.cls))
    }

    function save() {
        if (!snap.running) snap.running = true
    }

    function restore() {
        const list = candidates()
        const until = Date.now() + 90000
        const wait = []
        for (const s of list) {
            for (const ws of s.workspaces) wait.push({ cls: s.cls, ws, until })
            // its desktop entry if it really is this app's (the lookup guesses)
            const entry = DesktopEntries.heuristicLookup(s.cls)
            const own = entry && [entry.id, entry.startupClass].some(n => (n ?? "").toLowerCase() === s.cls.toLowerCase())
            if (own) {
                entry.execute()
            } else if (s.cmd.length > 0) {
                // a store path from an older generation may be gone: by name instead
                const cmd = s.cmd.slice()
                if (cmd[0].startsWith("/nix/store/"))
                    cmd[0] = cmd[0].split("/").pop().replace(/^\./, "").replace(/-wrapped$/, "")
                Quickshell.execDetached(cmd)
            }
        }
        pending = wait
        armed = true
    }

    // place a new window if a restored app was waiting for it
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name !== "openwindow" || root.pending.length === 0) return
            const [addr, , cls] = event.data.split(",")
            const now = Date.now()
            const left = root.pending.filter(p => p.until > now)
            const i = left.findIndex(p => p.cls === cls)
            if (i >= 0) {
                Hyprland.dispatch(`hl.dsp.window.move({ workspace = ${left[i].ws}, window = "address:0x${addr}", follow = false })`)
                left.splice(i, 1)
            }
            root.pending = left
        }
    }

    FileView {
        id: file
        path: Quickshell.statePath("session.json")
        printErrors: false
        onLoaded: {
            try { root.saved = JSON.parse(text()) } catch (e) { root.saved = [] }
        }
    }

    // pid, class, workspace and argv of every window on a real workspace
    Process {
        id: snap
        command: ["sh", "-c", `
            hyprctl clients -j | jq -r '.[] | select(.workspace.id > 0 and .class != "") | "\\(.pid)\\t\\(.class)\\t\\(.workspace.id)"' |
            while IFS="$(printf '\\t')" read -r pid cls ws; do
                cmd=$(tr '\\0' '\\n' < "/proc/$pid/cmdline" 2>/dev/null | jq -Rsc 'split("\\n") | map(select(. != ""))')
                jq -nc --arg cls "$cls" --argjson ws "$ws" --argjson pid "$pid" --argjson cmd "\${cmd:-[]}" '{pid: $pid, cls: $cls, ws: $ws, cmd: $cmd}'
            done | jq -sc .`]
        stdout: StdioCollector {
            onStreamFinished: {
                let wins = []
                try { wins = JSON.parse(text) } catch (e) { return }
                const byPid = {}
                for (const w of wins) {
                    if (root.skip.test(w.cls)) continue
                    const p = byPid[w.pid] ?? (byPid[w.pid] = { cls: w.cls, cmd: w.cmd, workspaces: [] })
                    p.workspaces.push(w.ws)
                }
                const list = Object.values(byPid)
                // an empty desktop (logging out, a crash) keeps the last session
                if (list.length === 0) return
                root.saved = list
                file.setText(JSON.stringify(list))
            }
        }
    }
    Timer {
        running: root.armed
        interval: 60000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.save()
    }

    // first shell start in this Hyprland session? (a reload or restart isn't)
    Process {
        id: first
        running: true
        command: ["sh", "-c", 'm="$XDG_RUNTIME_DIR/haku-restore-$HYPRLAND_INSTANCE_SIGNATURE"; [ -e "$m" ] && exit 1; : > "$m"']
        onExited: code => {
            if (code === 0) settle.start()
            else root.armed = true
        }
    }
    // autostarted apps get a moment to open first
    Timer {
        id: settle
        interval: 10000
        onTriggered: {
            Hyprland.refreshToplevels()
            offerLater.start()
        }
    }
    Timer {
        id: offerLater
        interval: 1000
        onTriggered: {
            const list = root.candidates()
            if (list.length === 0) {
                root.armed = true
                return
            }
            const names = list.map(s => DesktopEntries.heuristicLookup(s.cls)?.name ?? s.cls)
            const wins = list.reduce((n, s) => n + s.workspaces.length, 0)
            offer.command = ["sh", "-c", `
                a=$(${Theme.bin.notifySend} --app-name=Session --icon=view-restore --action=restore=Restore --wait "$1" "$2") || exit 0
                [ "$a" = restore ] && exit 7 || exit 0`,
                "sh", "Restore last session?", wins + " window" + (wins === 1 ? "" : "s") + ": " + names.join(", ")]
            offer.running = true
            arm.start()
        }
    }
    Process {
        id: offer
        onExited: code => {
            if (code === 7) root.restore()
            else root.armed = true
        }
    }
    // an offer left unanswered stops holding the old session back
    Timer {
        id: arm
        interval: 180000
        onTriggered: root.armed = true
    }

    IpcHandler {
        target: "session"
        function restore(): void { root.restore() }
        function save(): void { root.save() }
        function list(): string { return JSON.stringify(root.saved) }
    }
}
