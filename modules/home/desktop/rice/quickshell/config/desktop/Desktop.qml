import QtQuick
import Quickshell

// Desktop widgets on the wallpaper, one here and one there: each spot is its
// own window, pinned to an edge, a corner, or the middle of a side or edge.
Scope {
    DeskWindow {
        atTop: true
        atLeft: true
        UpNext {}
        Disk {}
    }
    DeskWindow {
        atTop: true
        WordClock {}
    }
    DeskWindow {
        atTop: true
        atRight: true
        DayYear {}
    }
    DeskWindow {
        atLeft: true
        Murmuration {}
    }
    DeskWindow {
        atRight: true
        Pet {}
    }
    DeskWindow {
        atBottom: true
        atLeft: true
        NetSpeed {}
        Processes {}
    }
    DeskWindow {
        atBottom: true
        YearDots {}
    }
    DeskWindow {
        atBottom: true
        atRight: true
        NowPlaying {}
    }
}
