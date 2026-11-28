import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: root

    property bool wanted: true
    property int interval: 2000

    property real downBps: 0
    property real upBps: 0
    readonly property string downLabel: root.label(root.downBps)
    readonly property string upLabel: root.label(root.upBps)

    property var previous: null
    property string localIp: ""

    function pickIp(text) {
        let data = []
        try {
            data = JSON.parse(text)
        } catch (e) {
            return ""
        }
        if (!Array.isArray(data))
            return ""
        for (const r of data) {
            if (r && typeof r.prefsrc === "string" && r.prefsrc !== "")
                return r.prefsrc
        }
        for (const l of data) {
            if (!l || root.skipped.test(String(l.ifname || "")))
                continue
            for (const a of (l.addr_info || [])) {
                if (a.family === "inet" && a.local)
                    return a.local
            }
        }
        return ""
    }

    Process {
        id: ipProc
        command: ["sh", "-c", "ip -j -4 route get 1.1.1.1 2>/dev/null | grep -q prefsrc && ip -j -4 route get 1.1.1.1 || ip -j -4 addr show scope global"]
        stdout: StdioCollector {
            onStreamFinished: root.localIp = root.pickIp(text)
        }
    }

    Timer {
        interval: 15000
        running: root.wanted
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!ipProc.running) ipProc.running = true
    }

    onWantedChanged: if (!wanted) previous = null

    readonly property var skipped: /^(lo|veth|docker|br-|virbr|vnet)/

    function label(bps) {
        const mb = 1024 * 1024
        if (bps >= mb)
            return (bps / mb).toFixed(bps >= 10 * mb ? 0 : 1) + " MB/s"
        return Math.round(bps / 1024) + " KB/s"
    }

    FileView { id: netdev; path: "/proc/net/dev" }

    Timer {
        interval: root.interval
        running: root.wanted
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            netdev.reload()
            let rx = 0
            let tx = 0
            for (const line of netdev.text().split("\n")) {
                const i = line.indexOf(":")
                if (i < 0)
                    continue
                const name = line.slice(0, i).trim()
                if (root.skipped.test(name))
                    continue
                const f = line.slice(i + 1).trim().split(/\s+/)
                if (f.length < 9)
                    continue
                rx += Number(f[0]) || 0
                tx += Number(f[8]) || 0
            }
            const now = Date.now()
            if (root.previous) {
                const dt = (now - root.previous.t) / 1000
                if (dt > 0) {
                    root.downBps = Math.max(0, (rx - root.previous.rx) / dt)
                    root.upBps = Math.max(0, (tx - root.previous.tx) / dt)
                }
            }
            root.previous = { t: now, rx: rx, tx: tx }
        }
    }
}
