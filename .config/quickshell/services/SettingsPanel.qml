pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.services

Singleton {
    id: root

    property bool open: false
    property string screenName: ""
    property string content: "settings"
    property string wantedPage: ""
    property int pageRequest: 0

    readonly property bool settingsOpen: root.open && root.content === "settings"
    readonly property bool wallpapersOpen: root.open && root.content === "wallpapers"

    function focusedScreen() {
        const name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
        for (const s of Quickshell.screens) {
            if (s.name === name)
                return s
        }
        return Quickshell.screens[0]
    }

    function nameOf(screen) {
        const s = screen ?? root.focusedScreen()
        return s ? String(s.name) : ""
    }

    function show(screen, what) {
        root.screenName = root.nameOf(screen)
        root.content = what
        root.open = true
    }

    function openOn(screen, page) {
        if (page) {
            root.wantedPage = page
            root.pageRequest++
        }
        root.show(screen, "settings")
    }

    function toggleOn(screen) {
        if (root.settingsOpen && root.screenName === root.nameOf(screen))
            root.close()
        else
            root.openOn(screen, "")
    }

    function openWallpapersOn(screen) {
        root.show(screen, "wallpapers")
    }

    function toggleWallpapersOn(screen) {
        if (root.wallpapersOpen && root.screenName === root.nameOf(screen))
            root.close()
        else
            root.openWallpapersOn(screen)
    }

    function close() {
        root.open = false
    }

    function editDesktop() {
        const name = root.screenName
        root.close()
        editDelay.screenName = name
        editDelay.restart()
    }

    Timer {
        id: editDelay
        property string screenName: ""
        interval: 300
        onTriggered: EditMode.open(screenName)
    }

    Connections {
        target: PluginService

        function onSettingsWanted(screen) {
            pluginDelay.screenName = screen
            if (EditMode.active) {
                EditMode.close()
                pluginDelay.restart()
            } else {
                pluginDelay.triggered()
            }
        }
    }

    Timer {
        id: pluginDelay
        property string screenName: ""
        interval: 300
        onTriggered: {
            let scr = root.focusedScreen()
            for (const s of Quickshell.screens) {
                if (s.name === screenName)
                    scr = s
            }
            root.openOn(scr, "desktop")
        }
    }

    IpcHandler {
        target: "settings"

        function toggle(): void {
            if (root.settingsOpen)
                root.close()
            else
                root.openOn(root.focusedScreen(), "")
        }

        function show(): void {
            root.openOn(root.focusedScreen(), "")
        }

        function hide(): void {
            if (root.settingsOpen)
                root.close()
        }

        function page(name: string): void {
            root.openOn(root.focusedScreen(), name)
        }
    }

    IpcHandler {
        target: "wallpaperpicker"

        function toggle(): void {
            root.toggleWallpapersOn(root.focusedScreen())
        }

        function show(): void {
            root.openWallpapersOn(root.focusedScreen())
        }

        function hide(): void {
            if (root.wallpapersOpen)
                root.close()
        }
    }
}
