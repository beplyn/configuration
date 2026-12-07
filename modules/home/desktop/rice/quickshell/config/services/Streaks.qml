pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// LeetCode and Monkeytype streaks for the dashboard tiles, read every 30 minutes.
// The usernames come from vars.toml (docs/vars.md); an empty one is never fetched.
Singleton {
    id: root

    readonly property string leetUser: Theme.accounts.leetcode
    readonly property string monkeyUser: Theme.accounts.typemonkey

    // LeetCode: its own streak, active days in the last year, "yyyy-MM-dd" (UTC) -> submissions
    property int leetStreak: 0
    property int leetActive: 0
    property var leetCounts: ({})
    property bool leetLoaded: false

    // Monkeytype: current streak and the best one
    property int monkeyStreak: 0
    property int monkeyBest: 0
    property bool monkeyLoaded: false

    Timer {
        interval: 1800000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (root.leetUser !== "" && !leet.running) leet.running = true
            if (root.monkeyUser !== "" && !monkey.running) monkey.running = true
        }
    }

    // LeetCode's public GraphQL: the calendar covers the last year, and its streak is theirs
    Process {
        id: leet
        command: [Theme.bin.curl, "-s", "-m", "20", "-X", "POST", "https://leetcode.com/graphql",
            "-H", "Content-Type: application/json",
            "-d", JSON.stringify({
                query: "query userProfileCalendar($username: String!) { matchedUser(username: $username) { userCalendar { streak totalActiveDays submissionCalendar } } }",
                variables: { username: root.leetUser }
            })]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const cal = JSON.parse(text).data.matchedUser.userCalendar
                    // unix midnights (UTC) -> the UTC day they start
                    const counts = {}
                    for (const [ts, n] of Object.entries(JSON.parse(cal.submissionCalendar))) {
                        const k = new Date(Number(ts) * 1000).toISOString().slice(0, 10)
                        counts[k] = (counts[k] || 0) + n
                    }
                    root.leetCounts = counts
                    root.leetStreak = cal.streak
                    root.leetActive = cal.totalActiveDays
                    root.leetLoaded = true
                } catch (e) {
                    root.leetLoaded = false
                }
            }
        }
    }

    // Monkeytype's public profile: "streak" and "maxStreak" are plain numbers
    Process {
        id: monkey
        command: [Theme.bin.curl, "-s", "-m", "20",
            "https://api.monkeytype.com/users/" + encodeURIComponent(root.monkeyUser) + "/profile?isUid=false"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text).data
                    root.monkeyStreak = d.streak
                    root.monkeyBest = d.maxStreak
                    root.monkeyLoaded = true
                } catch (e) {
                    root.monkeyLoaded = false
                }
            }
        }
    }
}
