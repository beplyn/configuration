import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services

// One keybind a day, from the Hyprland binds, so the ones you forget come back.
DeskCard {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    padding: Theme.padMd
    spacing: Theme.gapXs

    readonly property var tips: [
        { keys: "Super + Return", what: "terminal" },
        { keys: "Super + space", what: "launcher" },
        { keys: "Super + d", what: "dashboard" },
        { keys: "Super + v", what: "clipboard" },
        { keys: "Super + n", what: "notifications" },
        { keys: "Super + w", what: "wallpaper picker" },
        { keys: "Super + Tab", what: "overview" },
        { keys: "Super + x", what: "power menu" },
        { keys: "Super + slash", what: "all the hotkeys" }
    ]
    readonly property var tip: tips[Math.floor(Date.UTC(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate()) / 86400000) % tips.length]

    Text {
        text: "TIP OF THE DAY"
        color: Theme.muted
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 2
        font.letterSpacing: 2
    }
    Text {
        text: root.tip.keys
        color: Theme.accent
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize + 4
        font.bold: true
    }
    Text {
        text: root.tip.what
        color: Theme.subtext
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize
    }
}
