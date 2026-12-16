import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services

// A dynamic island. Opened, it grows out of its spot on the bar, the same
// size as the bar's island there, into a card; closed, it shrinks back into
// it. Outside clicks or Esc close it.
PanelWindow {
    id: root

    // Key in Panels.current.
    required property string name
    // Where the island sits on the bar: Qt.AlignLeft, AlignHCenter or AlignRight.
    property int align: Qt.AlignRight
    property int cardWidth: 400
    // the bar island's text, when it has one: the island is that text's width
    property string islandText: ""
    // the island's width when it has no text
    property int compactWidth: 56
    // take every key while open (menus opened from a bind, with no click first)
    property bool exclusiveKeys: false
    property alias spacing: body.spacing
    default property alias content: body.data

    readonly property bool open: Panels.current === name
    // 0 when closed (inside the bar's island), 1 when open (the full card)
    property real progress: 0

    // a bar island is 6px of padding, 14px of module padding, on each side
    readonly property int islandWidth: islandText !== ""
        ? islandMeasure.implicitWidth + 40
        : compactWidth
    readonly property int islandHeight: Theme.barHeight
    readonly property int cardHeight: Math.min(body.implicitHeight + Theme.pad * 2,
        root.height - Theme.gap * 3 - islandHeight)

    // one animation for both directions: opening springs out, closing settles in
    // target and easing are set here, not bound: a binding would still hold the
    // old target when the restart runs, and the morph would go nowhere
    NumberAnimation {
        id: morph
        target: root
        property: "progress"
        duration: Theme.slow
        easing.overshoot: 0.6
    }
    onOpenChanged: {
        morph.to = root.open ? 1 : 0
        morph.easing.type = root.open ? Easing.OutBack : Easing.OutCubic
        morph.restart()
        settle.restart()
    }

    // a finished morph always lands on its end state, so a panel can't be left
    // half open
    Timer {
        id: settle
        interval: Theme.slow + 80
        onTriggered: root.progress = root.open ? 1 : 0
    }

    screen: Panels.screen
    // mapped while open or still settling, so closed panels take no clicks
    visible: root.open || root.progress > 0.02
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    // measure from the screen's top edge, not below waybar's reserved space
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    color: "transparent"

    WlrLayershell.namespace: "haku-" + name
    // over the bar, so the card can grow across it
    WlrLayershell.layer: WlrLayer.Overlay
    // not exclusive, or waybar goes dead while a panel is open
    // on demand: a click gives the card the keys. exclusive (keybind-opened menus):
    // the keys go to it as soon as it opens
    WlrLayershell.keyboardFocus: open
        ? (root.exclusiveKeys ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand)
        : WlrKeyboardFocus.None

    // open: the whole screen takes clicks, to close; closed: none do
    mask: Region {
        item: root.open ? catcher : noClicks
    }
    Item {
        id: noClicks
        width: 0
        height: 0
    }
    BackgroundEffect.blurRegion: Region {
        item: root.progress > 0 ? card : null
        radius: Theme.radius
    }

    MouseArea {
        id: catcher
        anchors.fill: parent
        onClicked: Panels.close()
    }

    Text {
        id: islandMeasure
        visible: false
        text: root.islandText
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize
        font.bold: true
    }

    Rectangle {
        id: card

        width: root.islandWidth + (root.cardWidth - root.islandWidth) * root.progress
        height: root.islandHeight + (root.cardHeight - root.islandHeight) * root.progress
        // the same spot as the bar's island, growing down from it
        x: root.align === Qt.AlignLeft ? Theme.gap * 2
            : root.align === Qt.AlignRight ? parent.width - width - Theme.gap * 2
            : Math.round((parent.width - width) / 2)
        y: Theme.gap

        // the bar islands' own corners and fill, so it reads as one of them
        radius: Theme.radius
        color: Theme.islandColor
        border.color: Theme.islandBorder
        border.width: Theme.borderWidth
        clip: true

        // solid from the start of opening (over the island); on closing it
        // stays solid until it is back in the bar, then fades
        opacity: root.open ? 1 : Math.min(1, root.progress / 0.3)

        focus: root.open
        Keys.onEscapePressed: Panels.close()

        // Keeps clicks on the card from reaching the catcher.
        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: body
            // its own height, not the card's: the card takes its size from this
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Theme.pad
            spacing: Theme.gapMd
            // the contents arrive once the card is mostly open, and leave first
            opacity: Math.max(0, Math.min(1, (root.progress - 0.6) / 0.4))
        }
    }
}
