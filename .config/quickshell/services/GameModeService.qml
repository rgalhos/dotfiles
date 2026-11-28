pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool enabled: false
    property bool loaded: false
    readonly property bool busy: false

    readonly property string marker: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/sekaipop-gamemode"

    function toggle() {
        root.set(!root.enabled)
    }

    function set(want) {
        if (!root.loaded || want === root.enabled)
            return
        root.enabled = want
        Quickshell.execDetached(want ? ["touch", root.marker] : ["rm", "-f", root.marker])
    }

    Process {
        running: true
        command: ["sh", "-c", "[ -f \"$1\" ] && echo 1 || echo 0", "sh", root.marker]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.loaded && text.trim() === "1")
                    root.enabled = true
                root.loaded = true
            }
        }
    }

    Timer {
        interval: 2000
        running: !root.loaded
        onTriggered: root.loaded = true
    }

    IpcHandler {
        target: "gamemode"

        function toggle(): void { root.toggle() }
        function enable(): void { root.set(true) }
        function disable(): void { root.set(false) }
        function status(): string { return root.enabled ? "on" : "off" }
    }
}
