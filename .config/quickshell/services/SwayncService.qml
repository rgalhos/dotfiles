pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool available: false
    property int count: 0
    property bool dnd: false
    property bool panelVisible: false

    function togglePanel() {
        Quickshell.execDetached(["swaync-client", "--toggle-panel", "--skip-wait"])
    }

    function toggleDnd() {
        root.dnd = !root.dnd
        Quickshell.execDetached(["swaync-client", "--toggle-dnd", "--skip-wait"])
    }

    function apply(line) {
        let d = null
        try {
            d = JSON.parse(line)
        } catch (e) {
            return
        }
        if (!d || typeof d !== "object")
            return
        root.available = true
        root.count = Number(d.count) || 0
        root.dnd = !!d.dnd
        root.panelVisible = !!d.visible
    }

    Process {
        id: sub
        command: ["swaync-client", "--subscribe"]
        running: true
        stdout: SplitParser {
            onRead: line => root.apply(line)
        }
        onExited: {
            root.available = false
            retry.restart()
        }
    }

    Timer {
        id: retry
        interval: 3000
        onTriggered: if (!sub.running) sub.running = true
    }
}
