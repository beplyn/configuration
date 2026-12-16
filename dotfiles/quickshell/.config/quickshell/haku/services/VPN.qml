pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The wg0 NetworkManager profile (modules/nixos/services/wireguard.nix, networkManager),
// toggled from the control centre. Hidden when the host has no such profile.
Singleton {
    id: root

    readonly property string profile: "wg0"
    property bool available: false
    property bool active: false
    // wg0's own address, and the public IP and place seen through the tunnel
    property string address: ""
    property var exit: null

    Component.onCompleted: query.running = true

    onActiveChanged: {
        if (active) infoSoon.restart()
        else {
            address = ""
            exit = null
        }
    }

    function toggle() {
        if (!available) return
        Quickshell.execDetached([Theme.bin.nmcli, "connection", active ? "down" : "up", profile])
        active = !active
        recheck.restart()
    }

    // `nmcli -t -f NAME,TYPE,STATE connection show` lines look like `wg0:wireguard:activated`
    Process {
        id: query
        command: [Theme.bin.nmcli, "-t", "-f", "NAME,TYPE,STATE", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                const row = text.split("\n")
                    .map(l => l.split(":"))
                    .find(f => f[0] === root.profile && f[1] === "wireguard")
                root.available = row !== undefined
                root.active = row !== undefined && row[2] === "activated"
            }
        }
    }

    // NetworkManager takes a moment to settle after up/down
    Timer {
        id: recheck
        interval: 2000
        onTriggered: query.running = true
    }

    Process {
        id: local
        command: [Theme.bin.nmcli, "-g", "IP4.ADDRESS", "connection", "show", root.profile]
        stdout: StdioCollector {
            onStreamFinished: root.address = text.trim()
        }
    }

    // ipinfo.io sees the address the tunnel exits with
    Process {
        id: geo
        command: [Theme.bin.curl, "-fsS", "--max-time", "8", "https://ipinfo.io/json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.exit = JSON.parse(text)
                } catch (e) {
                    root.exit = null
                }
            }
        }
    }

    // the tunnel needs a moment before the exit address is the VPN's
    Timer {
        id: infoSoon
        interval: 3000
        onTriggered: {
            local.running = true
            geo.running = true
        }
    }

    Timer {
        interval: 120000
        repeat: true
        running: root.active
        onTriggered: geo.running = true
    }

    Timer {
        interval: 10000
        repeat: true
        running: true
        onTriggered: query.running = true
    }

    IpcHandler {
        target: "vpn"
        function toggle(): void { root.toggle() }
        function status(): string { return root.active ? "on" : "off" }
    }
}
