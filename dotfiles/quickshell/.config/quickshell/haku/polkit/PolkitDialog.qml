pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Polkit
import Quickshell.Wayland
import qs.services

// The polkit agent: when something asks for admin rights (pkexec, a system
// setting), a dimmed screen and a card ask for the password. It registers only
// while hyprpolkitagent isn't running, so the two never fight over the session:
// stop that one (systemctl --user disable --now hyprpolkitagent) and this takes over.
Scope {
    id: root

    property bool otherAgent: true

    Process {
        id: check
        command: ["pgrep", "-x", "hyprpolkitagent"]
        onExited: code => root.otherAgent = code === 0
    }
    Timer {
        interval: 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!check.running) check.running = true
    }

    Loader {
        active: !root.otherAgent
        sourceComponent: Scope {
            PolkitAgent {
                id: agent
            }

            Loader {
                active: agent.isActive && agent.flow !== null
                sourceComponent: AuthWindow {
                    readonly property var flow: agent.flow
                    detail: flow?.actionId ?? ""
                    message: flow?.message ?? ""
                    prompt: flow?.inputPrompt ?? "Password"
                    note: flow?.supplementaryMessage ?? ""
                    noteIsError: flow?.supplementaryIsError ?? false
                    showInput: flow?.responseVisible ?? false
                    onSubmitted: text => { if (flow && flow.isResponseRequired) flow.submit(text) }
                    onCancelled: flow?.cancelAuthenticationRequest()
                    Connections {
                        target: flow
                        function onSupplementaryIsErrorChanged() { if (flow.supplementaryIsError) shake() }
                        function onFailedChanged() { if (flow.failed) shake() }
                    }
                }
            }
        }
    }
}
