pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Every process, sampled every 2 seconds while the dashboard's monitor is on screen.
Singleton {
    id: root

    // set only while the monitor is shown, so nothing is sampled otherwise
    property bool active: false
    // { pid, user, cpu (%), mem (%), rss (MiB), name }
    property var rows: []

    Timer {
        interval: 2000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!sample.running) sample.running = true
    }

    Process {
        id: sample
        command: ["ps", "-eo", "pid,user:20,pcpu,pmem,rss,comm", "--no-headers"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.rows = text.trim().split("\n").filter(l => l.trim() !== "").map(l => {
                    const f = l.trim().split(/\s+/)
                    return {
                        pid: Number(f[0]),
                        user: f[1],
                        cpu: Number(f[2]),
                        mem: Number(f[3]),
                        rss: Number(f[4]) / 1024,
                        name: f.slice(5).join(" ")
                    }
                })
            }
        }
    }

    // sig is TERM (asks the process to stop) or KILL (cannot be caught)
    function signal(pid, sig) {
        Quickshell.execDetached([Theme.bin.kill, "-" + sig, String(pid)])
    }
}
