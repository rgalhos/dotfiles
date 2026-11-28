pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common

Singleton {
    id: root

    readonly property string script: Directories.script("theming/icon-lookup.sh")

    property int revision: 0
    property string activeIcon: ""
    property var resolved: ({})
    property var wanted: ({})

    function fileUrl(p) {
        if (p.startsWith("file://") || p.startsWith("image://"))
            return p
        return "file://" + p.split("/").map(encodeURIComponent).join("/")
    }

    function path(name, fallbackOrCheck) {
        root.revision
        if (root.activeIcon !== "" && name) {
            const fb = typeof fallbackOrCheck === "string" ? fallbackOrCheck : ""
            const r = root.resolved[name]
            if (r === undefined) {
                root.want(name)
                if (fb !== "")
                    root.want(fb)
            } else if (r !== "") {
                return root.fileUrl(r)
            } else if (fb !== "") {
                const f = root.resolved[fb]
                if (f === undefined)
                    root.want(fb)
                else if (f !== "")
                    return root.fileUrl(f)
            }
        }
        return fallbackOrCheck === undefined
            ? Quickshell.iconPath(name)
            : Quickshell.iconPath(name, fallbackOrCheck)
    }

    function want(name) {
        if (root.wanted[name] === undefined) {
            root.wanted[name] = true
            wantTimer.restart()
        }
    }

    Timer {
        id: wantTimer
        interval: 40
        onTriggered: root.resolveWanted()
    }

    function resolveWanted() {
        if (resolver.running) {
            wantTimer.restart()
            return
        }
        const names = Object.keys(root.wanted)
        if (names.length === 0 || root.activeIcon === "")
            return
        root.wanted = ({})
        resolver.theme = root.activeIcon
        resolver.names = names
        resolver.exec(["sh", root.script, "resolve", root.activeIcon, "64"].concat(names))
    }

    Process {
        id: resolver

        property string theme: ""
        property var names: []

        stdout: StdioCollector {
            onStreamFinished: {
                if (resolver.theme !== root.activeIcon)
                    return
                const next = Object.assign({}, root.resolved)
                for (const n of resolver.names)
                    next[n] = ""
                for (const line of text.split("\n")) {
                    const i = line.indexOf("\t")
                    if (i > 0)
                        next[line.slice(0, i)] = line.slice(i + 1).trim()
                }
                root.resolved = next
            }
        }

        onExited: (code, status) => {
            if (Object.keys(root.wanted).length > 0)
                wantTimer.restart()
        }
    }

    Process {
        id: getter
        running: true
        command: ["sh", root.script, "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of text.split("\n")) {
                    const i = line.indexOf("=")
                    if (i > 0 && line.slice(0, i) === "icons") {
                        const t = line.slice(i + 1).trim()
                        if (t !== "" && root.activeIcon === "") {
                            root.activeIcon = t
                            root.revision++
                        }
                    }
                }
            }
        }
    }
}
