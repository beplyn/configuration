import QtQuick
import QtQuick.Layouts
import qs.services

// The track that is playing, if any.
DeskCard {
    id: root

    visible: Session.player !== null
    padding: Theme.padMd

    Text {
        Layout.fillWidth: true
        text: Session.player?.trackTitle ?? ""
        elide: Text.ElideRight
        color: Theme.foreground
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize
    }
    Text {
        Layout.fillWidth: true
        text: Session.player?.trackArtist ?? ""
        elide: Text.ElideRight
        color: Theme.subtext
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 1
    }
}
