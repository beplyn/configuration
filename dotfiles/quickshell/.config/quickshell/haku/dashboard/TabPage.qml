import QtQuick
import QtQuick.Layouts
import qs.services

// One dashboard tab: fills its parent (the dashboard's fixed-size page area), sits
// beside the others and slides to the front when it's the current one; scrolls if
// its content grows past the height.
Flickable {
    id: page

    property int index: 0
    property int current: 0
    default property alias content: inner.data

    width: parent ? parent.width : 0
    height: parent ? parent.height : 0
    x: (index - current) * (width + Theme.gapLg)
    opacity: index === current ? 1 : 0
    visible: opacity > 0
    Behavior on x {
        NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
        NumberAnimation { duration: Theme.fast }
    }

    contentWidth: width
    contentHeight: inner.height
    interactive: contentHeight > height + 1
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    ColumnLayout {
        id: inner
        width: page.width
        height: Math.max(implicitHeight, page.height)
        spacing: Theme.gapMd
    }
}
