import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services

// The time in words, rounded to five minutes: "quarter past four".
DeskCard {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    padding: Theme.padMd

    readonly property var nums: ["twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven"]
    readonly property var mins: ({ 5: "five", 10: "ten", 20: "twenty", 25: "twenty-five" })
    readonly property string words: {
        const h = clock.date.getHours(), m5 = Math.round(clock.date.getMinutes() / 5) * 5
        const hour = nums[h % 12], next = nums[(h + 1) % 12]
        if (m5 === 60 || m5 === 0) return hour + " o'clock"
        if (m5 === 15) return "quarter past " + hour
        if (m5 === 30) return "half past " + hour
        if (m5 === 45) return "quarter to " + next
        if (m5 < 30) return mins[m5] + " past " + hour
        return mins[60 - m5] + " to " + next
    }

    Text {
        Layout.fillWidth: true
        text: root.words
        wrapMode: Text.WordWrap
        color: Theme.foreground
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize + 6
    }
}
