import QtQuick
import qs.services
import qs.modules.common

// Desktop: the wallpaper and how it changes, the widgets on the desktop,
// and the effects that touch the whole screen.
SettingsPage {
    id: page

    onVisibleChanged: if (visible) AppThemeService.refreshStatus()

    SectionCard {
        title: "Wallpaper"

        SettingAction {
            icon: "wallpaper"
            label: "Wallpapers"
            detail: "Open the picker"
            onActivated: if (page.host) page.host.wallpapersRequested()
        }

        SettingAction {
            icon: "folder_open"
            label: "Wallpaper folder"
            detail: WallpaperService.directoryShort + (WallpaperService.customFolder ? "" : " (default)")
            onActivated: WallpaperService.pickFolder("settings")
        }

        SettingAction {
            visible: WallpaperService.customFolder
            icon: "restart_alt"
            label: "Use the default folder"
            detail: "Back to ~/Pictures/Wallpapers"
            onActivated: WallpaperService.resetFolder()
        }
        SettingToggle {
            icon: "image"
            label: "Desktop wallpaper"
            detail: "ON or OFF the desktop wallpaper"
            checked: SettingsService.flag("wallpaper.enabled")
            onToggled: SettingsService.toggle("wallpaper.enabled")
        }
        SettingChoice {
            label: "Transition"
            sublabel: "How one wallpaper replaces another (Random: a different one each time)"
            current: WallpaperService.transitionSetting
            options: [
                { id: "sekaiRing", label: "Ring", icon: "radio_button_unchecked" },
                { id: "star", label: "Star", icon: "star" },
                { id: "sekaiIris", label: "Iris", icon: "lens_blur" },
                { id: "sekaiFlash", label: "Flash", icon: "flash_on" },
                { id: "diagonalBlocks", label: "Blocks", icon: "grid_view" },
                { id: "fade", label: "Fade", icon: "blur_on" },
                { id: "random", label: "Random", icon: "shuffle" }
            ]
            onPicked: id => SettingsService.set("wallpaper.transition", id)
        }

        SettingToggle {
            icon: "palette"
            label: "Transition colours"
            detail: SettingsService.flag("wallpaper.themedTransition") ? "Follow the theme (or matugen)" : "Classic white, pink and cyan"
            checked: SettingsService.flag("wallpaper.themedTransition")
            onToggled: SettingsService.toggle("wallpaper.themedTransition")
        }

        SettingSlider {
            width: page.halfWidth
            icon: "timelapse"
            label: "Ring, star and blocks speed"
            from: 500
            to: 3000
            step: 100
            suffix: " ms"
            value: SettingsService.get("wallpaper.duration")
            onMoved: v => SettingsService.set("wallpaper.duration", v)
        }

        SettingToggle {
            icon: "desktop_windows"
            label: "One wallpaper per monitor"
            detail: SettingsService.flag("wallpaper.perMonitor") ? "The picker sets the monitor it is on" : "Same wallpaper on every monitor"
            checked: SettingsService.flag("wallpaper.perMonitor")
            onToggled: WallpaperService.setPerMonitor(!SettingsService.flag("wallpaper.perMonitor"))
        }

        // ThemeService, "one theme per monitor": the bar and widgets on a monitor wear its
        // theme; the theme pickers set the monitor they are open on.
        SettingToggle {
            icon: "palette"
            label: "One theme per monitor"
            detail: SettingsService.flag("theme.perMonitor") ? "The theme picker sets the monitor it is on" : "Same theme on every monitor"
            checked: SettingsService.flag("theme.perMonitor")
            onToggled: SettingsService.set("theme.perMonitor", !SettingsService.flag("theme.perMonitor"))
        }

        SettingToggle {
            icon: "photo_size_select_large"
            label: "Thumbnail cache"
            detail: "Small copies for the picker"
            checked: SettingsService.flag("wallpaper.thumbs")
            onToggled: {
                SettingsService.toggle("wallpaper.thumbs")
                WallpaperService.scanThumbs()
            }
        }

        SettingAction {
            icon: "delete_sweep"
            label: "Clear thumbnails"
            detail: "Made again when needed"
            onActivated: {
                WallpaperService.clearThumbCache()
                WallpaperService.scanThumbs()
            }
        }

        SettingAction {
            icon: "shuffle"
            label: "Random wallpaper"
            detail: "Pick one now"
            onActivated: WallpaperService.random()
        }

        SettingSlider {
            width: page.halfWidth
            icon: "autorenew"
            label: "Change randomly every"
            from: 0
            to: 240
            step: 5
            suffix: " min"
            specialValue: 0
            specialText: "Never"
            value: SettingsService.get("wallpaper.randomMinutes")
            onMoved: v => SettingsService.set("wallpaper.randomMinutes", v)
        }

        SettingToggle {
            icon: "movie"
            label: "Play video wallpapers"
            detail: !SettingsService.flag("wallpaper.video") ? "First frame only"
                : SettingsService.flag("wallpaper.mpvpaper") ? "Through mpvpaper" : "Needs qt6-multimedia"
            checked: SettingsService.flag("wallpaper.video")
            onToggled: SettingsService.toggle("wallpaper.video")
        }

        SettingToggle {
            icon: "speed"
            label: "Use mpvpaper for video"
            detail: SettingsService.flag("wallpaper.mpvpaper") ? "Hardware decoding, lighter" : "Built-in player"
            checked: SettingsService.flag("wallpaper.mpvpaper")
            onToggled: SettingsService.toggle("wallpaper.mpvpaper")
        }

        SettingChoice {
            label: "Pause video when"
            sublabel: "Stops the live wallpaper while it is covered, to save the GPU"
            current: SettingsService.get("wallpaper.videoPause")
            options: [
                { id: "never", label: "Never", icon: "play_arrow" },
                { id: "fullscreen", label: "Fullscreen", icon: "fullscreen" },
                { id: "windows", label: "Any window", icon: "web_asset" }
            ]
            onPicked: id => SettingsService.set("wallpaper.videoPause", id)
        }

        SettingChoice {
            label: "When it pauses"
            sublabel: "Pause continues where it stopped; Restart starts the video over"
            current: SettingsService.get("wallpaper.videoResume")
            options: [
                { id: "pause", label: "Pause", icon: "pause" },
                { id: "restart", label: "Restart", icon: "replay" }
            ]
            onPicked: id => SettingsService.set("wallpaper.videoResume", id)
        }

        SettingToggle {
            icon: "layers"
            label: "Parallax"
            detail: "Drifts with the workspace"
            checked: SettingsService.flag("wallpaper.parallax")
            onToggled: SettingsService.toggle("wallpaper.parallax")
        }

        SettingSlider {
            width: page.halfWidth
            icon: "zoom_out_map"
            label: "Parallax amount"
            from: 2
            to: 30
            step: 1
            suffix: " %"
            value: SettingsService.get("wallpaper.parallaxAmount")
            onMoved: v => SettingsService.set("wallpaper.parallaxAmount", v)
        }

        SettingSlider {
            width: page.halfWidth
            icon: "grid_view"
            label: "Parallax workspaces"
            from: 2
            to: 10
            step: 1
            value: SettingsService.get("wallpaper.parallaxWorkspaces")
            onMoved: v => SettingsService.set("wallpaper.parallaxWorkspaces", v)
        }
    }

    SectionCard {
        title: "Widgets"

        SettingChoice {
            label: "Default monitor"
            sublabel: "Where a widget goes when it has no monitor of its own, or its monitor is switched off. Chosen by name, so a restart cannot swap them"
            current: DesktopMonitors.defaultScreen
            options: DesktopMonitors.choices
            onPicked: id => DesktopMonitors.setDefault(id)
        }

        SettingChoice {
            label: "To-Do monitor"
            sublabel: "Automatic is the default monitor"
            current: DesktopMonitors.homes["todo"] ?? ""
            options: DesktopMonitors.choices
            onPicked: id => DesktopMonitors.setHome("todo", id)
        }

        SettingChoice {
            label: "Sticky Notes monitor"
            sublabel: "Automatic is the default monitor"
            current: DesktopMonitors.homes["notes"] ?? ""
            options: DesktopMonitors.choices
            onPicked: id => DesktopMonitors.setHome("notes", id)
        }

        SettingToggle {
            icon: "schedule"
            label: "Clock"
            checked: ClockService.shown
            onToggled: ClockService.setShown(!ClockService.shown)
        }

        SettingToggle {
            icon: "person"
            label: "User card"
            checked: UserCardService.shown
            onToggled: UserCardService.setShown(!UserCardService.shown)
        }

        SettingToggle {
            icon: "calendar_month"
            label: "Calendar card"
            checked: CalendarCardService.shown
            onToggled: CalendarCardService.setShown(!CalendarCardService.shown)
        }

        SettingChoice {
            label: "Calendar card size"
            sublabel: "2 x 2 is the same size as the clock and user cards"
            current: CalendarCardService.size
            options: [
                { id: "full", label: "Full", icon: "open_in_full" },
                { id: "2x2", label: "2 x 2", icon: "close_fullscreen" }
            ]
            onPicked: id => CalendarCardService.setSize(id)
        }

        SettingToggle {
            icon: "palette"
            label: "Palette card"
            checked: PaletteService.shown
            onToggled: PaletteService.setShown(!PaletteService.shown)
        }

        SettingChoice {
            label: "Palette card size"
            sublabel: "2 x 2 is the same size as the clock and user cards"
            current: PaletteService.size
            options: [
                { id: "full", label: "Full", icon: "open_in_full" },
                { id: "2x2", label: "2 x 2", icon: "close_fullscreen" }
            ]
            onPicked: id => PaletteService.setSize(id)
        }

        SettingToggle {
            icon: "music_note"
            label: "Now Playing card"
            checked: MediaCardService.shown
            onToggled: MediaCardService.setShown(!MediaCardService.shown)
        }

        SettingToggle {
            icon: "task_alt"
            label: "To-Do"
            checked: TodoService.shown
            onToggled: TodoService.setShown(!TodoService.shown)
        }

        SettingChoice {
            label: "To-Do size"
            sublabel: "2 x 2 is the same size as the clock and user cards"
            current: TodoService.size
            options: [
                { id: "full", label: "Full", icon: "open_in_full" },
                { id: "2x2", label: "2 x 2", icon: "close_fullscreen" }
            ]
            onPicked: id => TodoService.setSize(id)
        }

        SettingToggle {
            icon: "sticky_note_2"
            label: "Sticky notes"
            detail: "Move, resize, pin. Esc leaves the text"
            checked: NotesService.active
            onToggled: NotesService.setShown(!NotesService.active)
        }

        SettingToggle {
            icon: "graphic_eq"
            label: "Visualizer"
            detail: "Needs python3 + numpy (or cava)"
            checked: VisualizerService.shown
            onToggled: VisualizerService.setShown(!VisualizerService.shown)
        }

        SettingToggle {
            icon: "image"
            label: "Custom images"
            detail: ImageService.count === 0 ? "None yet: add a frame below" : ImageService.count + (ImageService.count === 1 ? " frame" : " frames") + ", edit them in Edit Desktop"
            checked: ImageService.shown
            onToggled: ImageService.setShown(!ImageService.shown)
        }

        SettingAction {
            icon: "add_photo_alternate"
            label: "Add an image frame"
            detail: "Appears on the desktop; drop PNG, JPG, WebP, SVG or GIF files on it"
            busy: ImageService.busy
            onActivated: {
                ImageService.setShown(true)
                ImageService.addEmpty(EditMode.homeScreen(""))
            }
        }

        SettingToggle {
            icon: EditMode.widgetsLocked ? "lock" : "lock_open"
            label: "Lock widgets"
            detail: EditMode.widgetsLocked ? "Move in Edit Desktop" : "Drag on the desktop"
            checked: EditMode.widgetsLocked
            onToggled: EditMode.toggleWidgetsLocked()
        }

        SettingChoice {
            label: "Clock design"
            current: String(ClockService.design)
            options: [
                { id: "0", label: "Keys", icon: "piano" },
                { id: "1", label: "Tower", icon: "view_column" },
                { id: "2", label: "Sticker", icon: "sticky_note_2" },
                { id: "3", label: "Stack", icon: "stacks" }
            ]
            onPicked: id => ClockService.setDesign(Number(id))
        }

        SettingChoice {
            label: "Visualizer style"
            sublabel: "Sekai keys, Tide, Ribbons, Scope, Pulse, or end4's"
            current: VisualizerService.style
            options: [
                { id: "sekai", label: "Sekai", icon: "piano" },
                { id: "bars", label: "Bars", icon: "equalizer" },
                { id: "aurora", label: "Aurora", icon: "blur_on" },
                { id: "ring", label: "Ring", icon: "radio_button_unchecked" },
                { id: "dots", label: "Dots", icon: "more_horiz" },
                { id: "mirror", label: "Mirror", icon: "vertical_align_center" },
                { id: "tide", label: "Tide", icon: "waves" },
                { id: "ribbons", label: "Ribbons", icon: "ssid_chart" },
                { id: "scope", label: "Scope", icon: "monitor_heart" },
                { id: "pulse", label: "Pulse", icon: "blur_on" }
            ]
            onPicked: id => VisualizerService.setStyle(id)
        }

        SettingChoice {
            label: "Media pill visualizer"
            sublabel: "Little bars or wave in the bar's media pill (needs cava)"
            current: VisualizerService.pillStyle
            options: [
                { id: "none", label: "Off" },
                { id: "dots", label: "Dots" },
                { id: "wave", label: "Wave" }
            ]
            onPicked: id => VisualizerService.setPillStyle(id)
        }

        SettingChoice {
            label: "Visualizer colors"
            current: String(VisualizerService.colorMode)
            options: [
                { id: "0", label: "Cover" },
                { id: "1", label: "Sekai" },
                { id: "2", label: "Theme" }
            ]
            onPicked: id => VisualizerService.setColorMode(Number(id))
        }

        SettingChoice {
            label: "Visualizer size"
            current: String(VisualizerService.sizeIndex)
            options: [
                { id: "0", label: "S" },
                { id: "1", label: "M" },
                { id: "2", label: "L" },
                { id: "3", label: "XL" }
            ]
            onPicked: id => VisualizerService.setSize(Number(id))
        }

        SettingChoice {
            label: "Visualizer direction"
            sublabel: "Bands only. Vertical goes up the right edge; drag it to the left in Edit Desktop"
            current: VisualizerService.vertical ? "v" : "h"
            options: [
                { id: "h", label: "Horizontal", icon: "swap_horiz" },
                { id: "v", label: "Vertical", icon: "swap_vert" }
            ]
            onPicked: id => VisualizerService.setVertical(id === "v")
        }

        SettingChoice {
            label: "Visualizer performance"
            sublabel: "Lite for weak laptops"
            current: String(VisualizerService.perf)
            options: [
                { id: "0", label: "Full" },
                { id: "1", label: "Balanced" },
                { id: "2", label: "Lite" }
            ]
            onPicked: id => VisualizerService.setPerf(Number(id))
        }

        SettingSlider {
            width: page.halfWidth
            icon: "equalizer"
            label: "Visualizer sensitivity"
            from: 0.5
            to: 2.5
            step: 0.1
            decimals: 1
            suffix: "x"
            value: VisualizerService.sensitivity
            onMoved: v => VisualizerService.setSensitivity(v)
        }

        SettingToggle {
            icon: "pause_circle"
            label: "Visualizer: stay when paused"
            detail: VisualizerService.stayWhenPaused ? "Press play on the card" : "Only while music plays"
            checked: VisualizerService.stayWhenPaused
            onToggled: VisualizerService.setStayWhenPaused(!VisualizerService.stayWhenPaused)
        }

        SettingToggle {
            icon: "hearing"
            label: "Visualizer: listen to all audio"
            detail: VisualizerService.alwaysListen ? "Games and any app" : "Only media players"
            checked: VisualizerService.alwaysListen
            onToggled: VisualizerService.setAlwaysListen(!VisualizerService.alwaysListen)
        }

        SettingToggle {
            icon: "music_note"
            label: "Visualizer: note analyzer"
            detail: VisualizerService.analyzer ? "Kick, snare, hats, bass, voice" : "Plain cava bands"
            checked: VisualizerService.analyzer
            onToggled: VisualizerService.setAnalyzer(!VisualizerService.analyzer)
        }

        SettingToggle {
            icon: "tune"
            label: "Visualizer: use aubio"
            detail: VisualizerService.useAubio ? "python-aubio, if installed" : "Built-in tracker"
            checked: VisualizerService.useAubio
            onToggled: VisualizerService.setUseAubio(!VisualizerService.useAubio)
        }

        SettingAction {
            icon: "stylus"
            label: "Edit Desktop"
            detail: "Drag widgets around"
            onActivated: if (page.host) page.host.desktopEditRequested()
        }
    }

    // Desktop widget plugins (services/PluginService.qml, docs/PLUGIN-SETTINGS.md): what is
    // installed, what did not load and why, and each plugin's settings.
    SettingsPluginsCard {
        settingsPage: page
    }

    // Desktop Focus Mode (services/FocusService.qml, modules/sekai/desktopWidgets/FocusGate.qml):
    // the widgets above go away while applications are on the workspace.
    SectionCard {
        title: "Desktop Focus"

        SettingToggle {
            icon: "center_focus_strong"
            label: "Desktop Focus Mode"
            detail: SettingsService.flag("focus.enabled") ? "Widgets leave while you work" : "OFF"
            checked: SettingsService.flag("focus.enabled")
            onToggled: SettingsService.toggle("focus.enabled")
        }

        SettingToggle {
            icon: "view_quilt"
            label: "Hide with tiled windows"
            detail: SettingsService.flag("focus.hideTiled") ? "A tiled window hides them" : "Tiled windows leave them"
            checked: SettingsService.flag("focus.hideTiled")
            opacity: SettingsService.flag("focus.enabled") ? 1 : 0.5
            onToggled: SettingsService.toggle("focus.hideTiled")
        }

        SettingToggle {
            icon: "picture_in_picture"
            label: "Hide with floating windows"
            detail: SettingsService.flag("focus.hideFloating") ? "A floating window hides them" : "Floating windows leave them"
            checked: SettingsService.flag("focus.hideFloating")
            opacity: SettingsService.flag("focus.enabled") ? 1 : 0.5
            onToggled: SettingsService.toggle("focus.hideFloating")
        }

        SettingToggle {
            icon: "pause_circle"
            label: "Suspend hidden widgets"
            detail: SettingsService.flag("focus.suspend") ? "Clocks and fetches pause" : "Hidden widgets keep working"
            checked: SettingsService.flag("focus.suspend")
            opacity: SettingsService.flag("focus.enabled") ? 1 : 0.5
            onToggled: SettingsService.toggle("focus.suspend")
        }

        SettingToggle {
            icon: "delete_sweep"
            label: "Unload hidden widgets"
            detail: !SettingsService.flag("focus.suspend") ? "Needs suspension on"
                : (SettingsService.flag("focus.unload") ? "Freed while hidden, rebuilt on return" : "Kept in memory while hidden")
            checked: SettingsService.flag("focus.unload")
            opacity: SettingsService.flag("focus.enabled") ? 1 : 0.5
            onToggled: SettingsService.toggle("focus.unload")
        }

        SettingToggle {
            icon: "graphic_eq"
            label: "Visualizer in background"
            detail: !SettingsService.flag("focus.suspend") ? "Listening (nothing is suspended)"
                : (SettingsService.flag("focus.visualizerBackground") ? "Keeps listening while hidden" : "Stops listening while hidden")
            checked: SettingsService.flag("focus.visualizerBackground")
            opacity: SettingsService.flag("focus.enabled") ? 1 : 0.5
            onToggled: SettingsService.toggle("focus.visualizerBackground")
        }

        SettingToggle {
            icon: "speed"
            label: "Reduce effects while focused"
            detail: SettingsService.flag("focus.reduceEffects") ? "Video wallpaper pauses" : "Effects stay as they are"
            checked: SettingsService.flag("focus.reduceEffects")
            opacity: SettingsService.flag("focus.enabled") ? 1 : 0.5
            onToggled: SettingsService.toggle("focus.reduceEffects")
        }
    }

    // One switch for the three savings that change how the desktop behaves (not how it looks);
    // services/SettingsService.qml `perf.lowEnd`, read by EditMode.qml and FocusService.qml.
    SectionCard {
        title: "Low-end mode"

        SettingToggle {
            icon: "battery_saver"
            label: "Low-end mode"
            detail: SettingsService.flag("perf.lowEnd")
                ? "Widget windows shrink to their cards, hidden widgets are freed, a video wallpaper pauses while a window is open"
                : "Off: nothing is changed"
            checked: SettingsService.flag("perf.lowEnd")
            onToggled: SettingsService.toggle("perf.lowEnd")
        }
    }

    SectionCard {
        title: "App colours"

        Repeater {
            model: AppThemeService.targets

            delegate: Item {
                id: appRow
                required property var modelData
                readonly property string themeState: AppThemeService.stateOf(modelData.id)
                width: parent ? parent.width : 600
                height: 78

                SettingToggle {
                    id: appToggle
                    icon: appRow.modelData.icon
                    label: appRow.modelData.label
                    detail: appRow.themeState === "not installed" ? "Not installed"
                            : appRow.themeState === "conflict" ? "Config needs review · see the shell log"
                            : appRow.themeState === "pending" ? "Waiting for the current palette"
                            : appRow.modelData.note
                    checked: AppThemeService.enabled(appRow.modelData.id)
                    onToggled: AppThemeService.setEnabled(appRow.modelData.id, !checked)
                }

                SettingAction {
                    x: appToggle.width + 16
                    icon: "undo"
                    label: "Revert"
                    detail: appRow.themeState === "applied" || appToggle.checked
                            ? "Take our colours off" : "Nothing applied"
                    onActivated: AppThemeService.revert(appRow.modelData.id)
                }
            }
        }
    }

    SectionCard {
        title: "Effects"

        SettingToggle {
            icon: "sports_esports"
            label: "Game Mode"
            detail: GameModeService.enabled ? "Bare bar, no widgets" : "OFF"
            checked: GameModeService.enabled
            onToggled: GameModeService.toggle()
        }
    }
}
