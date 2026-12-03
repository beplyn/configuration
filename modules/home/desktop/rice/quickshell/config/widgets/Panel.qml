import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services

// A dynamic island. Opened, it grows out of its spot on the bar, the same
// size as the bar's island there, into a card. Outside clicks or Esc close it.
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
    property alias spacing: body.spacing
    default property alias content: body.data

    readonly property bool open: Panels.current === name
    // a bar island is 6px of padding, 14px of module padding, on each side
    readonly property int islandWidth: islandText !== ""
        ? islandMeasure.implicitWidth + 40
        : compactWidth

    screen: Panels.screen
    // always mapped, so the grow and the shrink both animate; clicks pass
    // through it while closed (see mask)
    visible: true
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
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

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
        item: root.open ? card : null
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

        // the same spot as the bar's island, growing down from it
        x: root.align === Qt.AlignLeft ? Theme.gap * 2
            : root.align === Qt.AlignRight ? parent.width - width - Theme.gap * 2
            : Math.round((parent.width - width) / 2)
        y: Theme.gap
        width: root.open ? root.cardWidth : root.islandWidth
        height: root.open
            ? Math.min(body.implicitHeight + Theme.pad * 2, parent.height - y - Theme.gap)
            : Theme.barHeight

        // the bar islands' own corners and fill, so it reads as one of them
        radius: Theme.radius
        color: Theme.islandColor
        border.color: Theme.islandBorder
        border.width: Theme.borderWidth
        clip: true

        opacity: root.open ? 1 : 0

        // opening springs out of the island; closing settles back into it
        Behavior on width {
            NumberAnimation {
                duration: Theme.slow
                easing.type: root.open ? Easing.OutBack : Easing.InOutCubic
                easing.overshoot: 0.6
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: Theme.slow
                easing.type: root.open ? Easing.OutBack : Easing.InOutCubic
                easing.overshoot: 0.6
            }
        }
        // opening shows at once, over the island; closing keeps the card
        // solid while it shrinks, and only fades once it is back in the bar
        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation { duration: root.open ? 0 : Theme.slow }
                NumberAnimation { duration: root.open ? 0 : Theme.fast; easing.type: Easing.OutCubic }
            }
        }

        focus: root.open
        Keys.onEscapePressed: Panels.close()

        // Keeps clicks on the card from reaching the catcher.
        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: body
            anchors.fill: parent
            anchors.margins: Theme.pad
            spacing: Theme.gapMd
            // the contents arrive once the card has opened
            opacity: root.open ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic }
            }
        }
    }
}
