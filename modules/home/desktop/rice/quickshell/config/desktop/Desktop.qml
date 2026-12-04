import QtQuick
import Quickshell

// Desktop widgets on the wallpaper, one here and one there: each card has its
// own window, pinned to an edge, a corner, or the middle of a side.
Scope {
    DeskWindow {
        atTop: true
        atLeft: true
        UpNext {}
    }
    DeskWindow {
        atTop: true
        atRight: true
        DayYear {}
    }
    DeskWindow {
        atLeft: true
        Moon {}
    }
    DeskWindow {
        atRight: true
        Season {}
    }
    DeskWindow {
        atBottom: true
        atLeft: true
        NetSpeed {}
    }
    DeskWindow {
        atBottom: true
        atRight: true
        NowPlaying {}
    }
    DeskWindow {
        atBottom: true
        Tip {}
    }
}
