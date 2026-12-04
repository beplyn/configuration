import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services

// One spot on the wallpaper: anchored to the edges given, so a card sits in a
// corner, on a side or centred. Bottom layer and click-through, so windows
// and the bar sit above it.
PanelWindow {
    id: root

    property bool atTop: false
    property bool atBottom: false
    property bool atLeft: false
    property bool atRight: false
    // takes the mouse (hover, clicks) instead of passing it through to the wallpaper
    property bool interactive: false
    default property alias content: column.data

    screen: Quickshell.screens[0] ?? null
    anchors {
        top: root.atTop
        bottom: root.atBottom
        left: root.atLeft
        right: root.atRight
    }
    margins {
        // under the bar at the top, on the same gap as the panels
        top: root.atTop ? Theme.gap * 2 + Theme.barHeight : 0
        bottom: root.atBottom ? Theme.gap * 2 : 0
        left: root.atLeft ? Theme.gap * 2 : 0
        right: root.atRight ? Theme.gap * 2 : 0
    }
    implicitWidth: 260
    implicitHeight: column.implicitHeight
    // measure from the screen's top edge, not below waybar's reserved space
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    color: "transparent"

    WlrLayershell.namespace: "haku-desktop"
    // bottom, not background: hyprpaper draws on the background and would cover the cards on each new wallpaper
    WlrLayershell.layer: WlrLayer.Bottom

    // an empty region lets the mouse through; the card's own area when interactive
    mask: Region { item: root.interactive ? column : null }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: Theme.gapSm
    }
}
