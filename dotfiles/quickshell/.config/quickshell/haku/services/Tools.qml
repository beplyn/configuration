pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The pickers: a colour off the screen, text out of a region (OCR), and emoji
// (the launcher's ":" mode). Each copies its result and says so.
Singleton {
    id: root

    // the last picked colours, newest first: ["#rrggbb", ...]
    property var colours: []
    property bool busy: picker.running || ocr.running

    function say(summary, body) {
        Quickshell.execDetached([Theme.bin.notifySend, "-a", "Pickers", summary, body ?? ""])
    }

    function copy(text) {
        Quickshell.execDetached([Theme.bin.wlCopy, "--", text])
    }

    // --- colour -------------------------------------------------------------
    function pickColour() {
        Panels.close()
        if (!picker.running) picker.running = true
    }

    function keepColour(hex) {
        colours = [hex].concat(colours.filter(c => c !== hex)).slice(0, 16)
        store.setText(JSON.stringify(colours))
    }

    Process {
        id: picker
        command: [Theme.bin.hyprpicker, "--format=hex", "--no-fancy"]
        stdout: StdioCollector {
            onStreamFinished: {
                const hex = text.trim().toLowerCase()
                if (!/^#[0-9a-f]{6}$/.test(hex)) return
                root.copy(hex)
                root.keepColour(hex)
                const c = Qt.color(hex)
                root.say("Colour " + hex, "rgb(" + Math.round(c.r * 255) + ", " + Math.round(c.g * 255) + ", "
                    + Math.round(c.b * 255) + ")  ·  copied")
            }
        }
    }

    FileView {
        id: store
        path: Quickshell.statePath("colours.json")
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try { root.colours = JSON.parse(text()) } catch (e) {}
        }
    }

    // --- text out of a region -------------------------------------------------
    function ocrRegion() {
        Panels.close()
        if (!ocr.running) ocr.running = true
    }

    Process {
        id: ocr
        // English, and Hungarian when its data is there; nothing when slurp is cancelled
        command: ["sh", "-c",
            "command -v " + Theme.bin.tesseract + " >/dev/null || { echo '!missing'; exit; }; "
            + "langs=$(" + Theme.bin.tesseract + " --list-langs 2>/dev/null | grep -xE 'eng|hun' | paste -sd+); "
            + "region=$(" + Theme.bin.slurp + ") || exit 0; "
            + Theme.bin.grim + " -g \"$region\" - | " + Theme.bin.tesseract + " - - -l \"${langs:-eng}\" 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.startsWith("!missing")) {
                    root.say("OCR needs tesseract", "It's in the Nix config now: run rebuild")
                    return
                }
                const t = text.replace(/\f/g, "").trim()
                if (t === "") return
                root.copy(t)
                root.say("Text copied", t.length > 140 ? t.slice(0, 140) + "…" : t)
            }
        }
    }

    // --- emoji ------------------------------------------------------------
    function emoji() {
        Launcher.preset = ":"
        Launcher.charmsFirst = false
        Panels.open("launcher")
    }
    // the same list, kaomoji and symbols first (launcher/charms.tsv)
    function charms() {
        Launcher.preset = ":"
        Launcher.charmsFirst = true
        Panels.open("launcher")
    }

    IpcHandler {
        target: "tools"
        function colour(): void { root.pickColour() }
        function ocr(): void { root.ocrRegion() }
        function emoji(): void { root.emoji() }
        function charms(): void { root.charms() }
    }
}
