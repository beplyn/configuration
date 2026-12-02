//@ pragma UseQApplication
import Quickshell
import qs.battery
import qs.calendar
import qs.clipboard
import qs.controlcenter
import qs.dashboard
import qs.desktop
import qs.hotkeys
import qs.launcher
import qs.monitor
import qs.notifications
import qs.osd
import qs.overview
import qs.power
import qs.recorder
import qs.services
import qs.sharepicker
import qs.wallpapers

// The interactive layer over waybar. Surfaces here are hidden until
// waybar, a Hyprland bind or an event opens it, except the desktop widgets.
ShellRoot {
    ControlCenter {}
    Desktop {}
    Dashboard {}
    CalendarPanel {}
    Center {}
    Popups {}
    Osd {}
    RecordMenu {}
    PowerMenu {}
    Hotkeys {}
    BatteryMenu {}
    ClipboardMenu {}
    LauncherMenu {}
    SharePickerMenu {}
    Overview {}
    WallpaperMenu {}

    // One per waybar hardware pill.
    Monitor {
        name: "cpu"
        icon: Icons.cpu
        title: "Processor"
        reading: Stats.cpu + "%"
        color: Theme.blue
        values: Stats.cpuHistory
        details: [
            { label: "Load (1, 5, 15 min)", value: Stats.load },
            { label: "Threads", value: String(Stats.cores) }
        ]
    }
    Monitor {
        name: "memory"
        icon: Icons.memory
        title: "Memory"
        reading: Stats.memory + "%"
        color: Theme.cyan
        values: Stats.memHistory
        details: [
            { label: "Used", value: Stats.memUsedGiB.toFixed(1) + " / " + Stats.memTotalGiB.toFixed(1) + " GiB" },
            { label: "Swap", value: Stats.swapTotalGiB > 0 ? Stats.swapUsedGiB.toFixed(1) + " / " + Stats.swapTotalGiB.toFixed(1) + " GiB" : "None" }
        ]
    }
    Monitor {
        name: "temperature"
        icon: Icons.temperature
        title: "Temperature"
        reading: Stats.temperature + "°"
        color: Theme.orange
        values: Stats.tempHistory
        min: 30
        max: 100
        unit: "°"
    }
}
