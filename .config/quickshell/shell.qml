//@ pragma IconTheme Papirus-Dark
import Quickshell
import Quickshell.Io
import QtQuick
import Qt.labs.folderlistmodel
import qs.services
import qs.modules.common
import qs.modules.sekai.background
import qs.modules.sekai.bar
import qs.modules.sekai.desktopMenu
import qs.modules.sekai.desktopWidgets
import qs.modules.sekai.editMode
import qs.modules.sekai.framing
import qs.modules.sekai.onScreenDisplay
import qs.modules.sekai.settings
import qs.modules.sekai.visualizer

ShellRoot {
    id: shellRoot

    Variants {
        id: wallpaperLayers
        model: Quickshell.screens
        WallpaperLayer {}
    }

    Variants {
        model: Quickshell.screens

        delegate: LazyLoader {
            id: framerLoader
            required property var modelData
            active: PanelImages.framing !== ""
                && (PanelImages.framingScreen === "" || framerLoader.modelData.name === PanelImages.framingScreen)
            FramerWindow { modelData: framerLoader.modelData }
        }
    }

    FolderListModel {
        id: fallbackWallpapers
        folder: WallpaperService.directoryUrl
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp"]
        showDirs: false
        sortField: FolderListModel.Name
        onCountChanged: shellRoot.applyFallbackWallpaper()
    }

    Connections {
        target: WallpaperService
        function onRestoringChanged() {
            shellRoot.applyFallbackWallpaper();
        }

        function onReadyChanged() {
            shellRoot.applyFallbackWallpaper();
        }
    }

    property string defaultSeed: ""

    readonly property string bundledWallpaper: Directories.asset("images/default-wallpaper.png")
    readonly property string seedScript: Directories.script("wallpapers/default-wallpaper.sh")

    function applyFallbackWallpaper() {
        if (!WallpaperService.ready || WallpaperService.defaultPath.length > 0)
            return;
        if (shellRoot.defaultSeed === "") {
            shellRoot.defaultSeed = "running";
            seedDefaultWallpaper.running = true;
            return;
        }
        if (shellRoot.defaultSeed === "failed" && fallbackWallpapers.count > 0)
            WallpaperService.ensureDefault(fallbackWallpapers.get(0, "filePath"));
    }

    Process {
        id: seedDefaultWallpaper
        command: ["sh", shellRoot.seedScript, "seed", shellRoot.bundledWallpaper, WallpaperService.directory]
        stdout: StdioCollector {
            onStreamFinished: {
                const path = text.trim();
                if (path !== "") {
                    shellRoot.defaultSeed = "done";
                    WallpaperService.ensureDefault(path);
                } else {
                    shellRoot.defaultSeed = "failed";
                    shellRoot.applyFallbackWallpaper();
                }
            }
        }
    }

    readonly property bool focusModeOn: FocusService.enabled
    readonly property bool appThemingOn: AppThemeService.ready

    TraySource {
        id: trayState
    }

    OSDPopup {}

    readonly property bool settingsPanelOpen: SettingsPanel.open

    SettingsWindow {}

    ReloadPopup {}

    Variants {
        id: bars
        model: {
            const list = []
            if (BarPositionService.loaded && GameModeService.loaded && SettingsService.flag("bar.visible")) {
                for (const s of Quickshell.screens)
                    list.push({ screen: s, position: BarPositionService.position })
            }
            return list
        }
        Bar {
            traySource: trayState
        }
    }

    IpcHandler {
        target: "bar"

        function toggle(): void {
            SettingsService.toggle("bar.visible")
        }

        function show(): void {
            SettingsService.set("bar.visible", true)
        }

        function hide(): void {
            SettingsService.set("bar.visible", false)
        }

        function peek(): void {
            for (const b of bars.instances)
                b.peek()
        }

        function hidemode(mode: string): void {
            if (mode === "off" || mode === "auto")
                SettingsService.set("bar.hideMode", mode)
        }
    }

    IpcHandler {
        target: "pictures"

        function pick(kind: string): void {
            if (kind === "banner" || kind === "avatar")
                PanelImages.pick(kind, "")
        }

        function frame(kind: string): void {
            PanelImages.frame(kind, false, "")
        }

        function close(): void {
            PanelImages.closeFramer(false)
        }

        function unframe(kind: string): void {
            if (kind === "banner" || kind === "avatar")
                PanelImages.setFraming(kind, null)
        }
    }

    readonly property bool widgetsAllowed: GameModeService.loaded && !GameModeService.enabled

    property bool todoResetRequested: false
    property bool clockResetRequested: false
    property bool visualizerResetRequested: false
    property bool userCardResetRequested: false
    property bool calendarCardResetRequested: false
    property bool paletteCardResetRequested: false
    property bool mediaCardResetRequested: false

    FocusGate {
        id: todoGate
        widgetId: "todo"
        unloads: true
        screenName: DesktopMonitors.homeFor("todo")
    }

    LazyLoader {
        id: todoWidgetLoader
        active: shellRoot.widgetsAllowed && DesktopMonitors.loaded && ((TodoService.loaded && TodoService.shown && !todoGate.gone) || EditMode.active || shellRoot.todoResetRequested)
        TodoWidget {}
    }

    FocusGate {
        id: clockGate
        widgetId: "clock"
        unloads: true
        screenName: EditMode.homeScreen(ClockService.screenName)
    }

    LazyLoader {
        id: clockWidgetLoader
        active: shellRoot.widgetsAllowed && ((ClockService.loaded && ClockService.shown && !clockGate.gone) || EditMode.active || shellRoot.clockResetRequested)
        ClockWidget {}
    }

    Variants {
        model: WidgetClones.screens["clock"] ?? []

        delegate: LazyLoader {
            id: clClockWidget
            required property string modelData
            active: shellRoot.widgetsAllowed && ClockService.loaded && ClockService.shown
            ClockWidget { clone: true; monitor: clClockWidget.modelData }
        }
    }

    FocusGate {
        id: visualizerGate
        widgetId: "visualizer"
        unloads: true
        screenName: EditMode.homeScreen(VisualizerService.screenName)
    }

    LazyLoader {
        id: visualizerWidgetLoader
        active: shellRoot.widgetsAllowed && ((VisualizerService.loaded && VisualizerService.shown && !visualizerGate.gone) || EditMode.active || shellRoot.visualizerResetRequested)
        VisualizerWidget {}
    }

    FocusGate {
        id: usercardGate
        widgetId: "usercard"
        unloads: true
        screenName: EditMode.homeScreen(UserCardService.screenName)
    }

    LazyLoader {
        id: userCardWidgetLoader
        active: shellRoot.widgetsAllowed && ((UserCardService.loaded && UserCardService.shown && !usercardGate.gone) || EditMode.active || shellRoot.userCardResetRequested)
        UserCardWidget {}
    }

    Variants {
        model: WidgetClones.screens["usercard"] ?? []

        delegate: LazyLoader {
            id: clUserCardWidget
            required property string modelData
            active: shellRoot.widgetsAllowed && UserCardService.loaded && UserCardService.shown
            UserCardWidget { clone: true; monitor: clUserCardWidget.modelData }
        }
    }

    LazyLoader {
        id: imageWidgetsLoader
        active: shellRoot.widgetsAllowed && ImageService.loaded
            && ((ImageService.shown && ImageService.count > 0) || EditMode.active)

        Scope {
            Variants {
                model: ImageService.ids

                ImageWidget {}
            }
        }
    }

    FocusGate {
        id: notesGate
        widgetId: "notes"
        unloads: true
        screenName: DesktopMonitors.homeFor("notes")
    }

    LazyLoader {
        id: notesWidgetLoader
        active: shellRoot.widgetsAllowed && DesktopMonitors.loaded && NotesService.loaded && NotesService.shown && !notesGate.gone
        StickyNotesWidget { pinnedLayer: false }
    }

    LazyLoader {
        id: pinnedNotesLoader
        active: shellRoot.widgetsAllowed && DesktopMonitors.loaded && NotesService.loaded && NotesService.shown && NotesService.pinnedCount > 0
        StickyNotesWidget { pinnedLayer: true }
    }

    FocusGate {
        id: calendarcardGate
        widgetId: "calendarcard"
        unloads: true
        screenName: EditMode.homeScreen(CalendarCardService.screenName)
    }

    LazyLoader {
        id: calendarCardWidgetLoader
        active: shellRoot.widgetsAllowed && ((CalendarCardService.loaded && CalendarCardService.shown && !calendarcardGate.gone) || EditMode.active || shellRoot.calendarCardResetRequested)
        CalendarCardWidget {}
    }

    Variants {
        model: WidgetClones.screens["calendarcard"] ?? []

        delegate: LazyLoader {
            id: clCalendarCardWidget
            required property string modelData
            active: shellRoot.widgetsAllowed && CalendarCardService.loaded && CalendarCardService.shown
            CalendarCardWidget { clone: true; monitor: clCalendarCardWidget.modelData }
        }
    }

    FocusGate {
        id: palettecardGate
        widgetId: "palettecard"
        unloads: true
        screenName: EditMode.homeScreen(PaletteService.screenName)
    }

    LazyLoader {
        id: paletteCardWidgetLoader
        active: shellRoot.widgetsAllowed && ((PaletteService.loaded && PaletteService.shown && !palettecardGate.gone) || EditMode.active || shellRoot.paletteCardResetRequested)
        PaletteWidget {}
    }

    Variants {
        model: WidgetClones.screens["palettecard"] ?? []

        delegate: LazyLoader {
            id: clPaletteWidget
            required property string modelData
            active: shellRoot.widgetsAllowed && PaletteService.loaded && PaletteService.shown
            PaletteWidget { clone: true; monitor: clPaletteWidget.modelData }
        }
    }

    FocusGate {
        id: mediacardGate
        widgetId: "mediacard"
        unloads: true
        screenName: EditMode.homeScreen(MediaCardService.screenName)
    }

    LazyLoader {
        id: mediaCardWidgetLoader
        active: shellRoot.widgetsAllowed && ((MediaCardService.loaded && MediaCardService.shown && !mediacardGate.gone) || EditMode.active || shellRoot.mediaCardResetRequested)
        MediaCardWidget {}
    }

    Variants {
        model: WidgetClones.screens["mediacard"] ?? []

        delegate: LazyLoader {
            id: clMediaCardWidget
            required property string modelData
            active: shellRoot.widgetsAllowed && MediaCardService.loaded && MediaCardService.shown
            MediaCardWidget { clone: true; monitor: clMediaCardWidget.modelData }
        }
    }

    Variants {
        model: PluginService.ids

        delegate: Scope {
            id: plg
            required property string modelData
            readonly property var st: PluginService.stateFor(plg.modelData)
            readonly property string wid: "plugin:" + plg.modelData
            readonly property bool ready: !!plg.st && plg.st.loaded

            FocusGate {
                id: pluginGate
                widgetId: plg.wid
                unloads: true
                screenName: EditMode.homeScreen(plg.st ? plg.st.screenName : "")
            }

            LazyLoader {
                active: shellRoot.widgetsAllowed && plg.ready && ((plg.st.shown && !pluginGate.gone) || EditMode.active)
                PluginWidgetHost { pluginId: plg.modelData }
            }

            Variants {
                model: WidgetClones.screens[plg.wid] ?? []

                delegate: LazyLoader {
                    id: clPluginWidget
                    required property string modelData
                    active: shellRoot.widgetsAllowed && plg.ready && plg.st.shown
                    PluginWidgetHost { pluginId: plg.modelData; clone: true; monitor: clPluginWidget.modelData }
                }
            }
        }
    }

    IpcHandler {
        target: "todo"
        function toggle(): void { TodoService.setShown(!TodoService.shown) }
        function show(): void { TodoService.setShown(true) }
        function hide(): void { TodoService.setShown(false) }
        function size(mode: string): void { TodoService.setSize(mode) }
        function toggleSize(): void { TodoService.toggleSize() }
        function resetPosition(): void {
            shellRoot.todoResetRequested = true
            if (todoWidgetLoader.item) todoWidgetLoader.item.resetPosition()
            shellRoot.todoResetRequested = false
        }
    }

    IpcHandler {
        target: "clock"
        function toggle(): void { ClockService.setShown(!ClockService.shown) }
        function show(): void { ClockService.setShown(true) }
        function hide(): void { ClockService.setShown(false) }
        function toggleFormat(): void { ClockService.toggleFormat() }
        function nextDesign(): void { ClockService.cycleDesign() }
        function setDesign(index: int): void { ClockService.setDesign(index) }
        function resetPosition(): void {
            shellRoot.clockResetRequested = true
            if (clockWidgetLoader.item) clockWidgetLoader.item.resetPosition()
            WidgetClones.clearAll("clock")
            shellRoot.clockResetRequested = false
        }
    }

    IpcHandler {
        target: "visualizer"
        function toggle(): void { VisualizerService.setShown(!VisualizerService.shown) }
        function show(): void { VisualizerService.setShown(true) }
        function hide(): void { VisualizerService.setShown(false) }
        function nextSize(): void { VisualizerService.cycleSize() }
        function vertical(on: bool): void { VisualizerService.setVertical(on) }
        function toggleVertical(): void { VisualizerService.toggleVertical() }
        function style(name: string): void { VisualizerService.setStyle(name) }
        function nextStyle(): void { VisualizerService.cycleStyle() }
        function pillStyle(name: string): void { VisualizerService.setPillStyle(name) }
        function setSize(index: int): void { VisualizerService.setSize(index) }
        function stayPaused(on: bool): void { VisualizerService.setStayWhenPaused(on) }
        function colors(mode: int): void { VisualizerService.setColorMode(mode) }
        function sensitivity(value: real): void { VisualizerService.setSensitivity(value) }
        function listenAll(on: bool): void { VisualizerService.setAlwaysListen(on) }
        function analyzer(on: bool): void { VisualizerService.setAnalyzer(on) }
        function aubio(on: bool): void { VisualizerService.setUseAubio(on) }
        function performance(mode: int): void { VisualizerService.setPerf(mode) }
        function resetPosition(): void {
            shellRoot.visualizerResetRequested = true
            if (visualizerWidgetLoader.item) visualizerWidgetLoader.item.resetPosition()
            shellRoot.visualizerResetRequested = false
        }
    }

    IpcHandler {
        target: "usercard"
        function toggle(): void { UserCardService.setShown(!UserCardService.shown) }
        function show(): void { UserCardService.setShown(true) }
        function hide(): void { UserCardService.setShown(false) }
        function resetPosition(): void {
            shellRoot.userCardResetRequested = true
            if (userCardWidgetLoader.item) userCardWidgetLoader.item.resetPosition()
            WidgetClones.clearAll("usercard")
            shellRoot.userCardResetRequested = false
        }
    }

    IpcHandler {
        target: "image"
        function toggle(): void { ImageService.setShown(!ImageService.shown) }
        function show(): void { ImageService.setShown(true) }
        function hide(): void { ImageService.setShown(false) }
        function add(): void { ImageService.addEmpty("") }
        function addPath(file: string): void { ImageService.addPath(file, "") }
        function list(): string {
            return ImageService.items.map(r => r.id + " " + r.mode + " " + r.path).join("\n")
        }
        function resetPosition(): void { ImageService.resetAllPositions() }
        function pin(): void { ImageService.setAllPinned(true) }
        function unpin(): void { ImageService.setAllPinned(false) }
    }

    IpcHandler {
        target: "notes"
        function toggle(): void { NotesService.setShown(!NotesService.active) }
        function show(): void { NotesService.setShown(true) }
        function hide(): void { NotesService.setShown(false) }
        function create(): void { NotesService.add("") }
        function arrange(): void {
            const s = Quickshell.screens.find(x => x.name === DesktopMonitors.homeFor("notes")) ?? Quickshell.screens[0]
            if (!s) return
            const k = ShellScale.forScreen(s)
            NotesService.arrange(s.width / k, s.height / k)
        }
    }

    IpcHandler {
        target: "calendarcard"
        function toggle(): void { CalendarCardService.setShown(!CalendarCardService.shown) }
        function show(): void { CalendarCardService.setShown(true) }
        function hide(): void { CalendarCardService.setShown(false) }
        function size(mode: string): void { CalendarCardService.setSize(mode) }
        function toggleSize(): void { CalendarCardService.toggleSize() }
        function add(title: string, date: string, time: string, kind: string): void {
            CalendarCardService.add({ title: title, date: date, time: time, kind: kind })
        }
        function resetPosition(): void {
            shellRoot.calendarCardResetRequested = true
            if (calendarCardWidgetLoader.item) calendarCardWidgetLoader.item.resetPosition()
            WidgetClones.clearAll("calendarcard")
            shellRoot.calendarCardResetRequested = false
        }
    }

    IpcHandler {
        target: "palettecard"
        function toggle(): void { PaletteService.setShown(!PaletteService.shown) }
        function show(): void { PaletteService.setShown(true) }
        function hide(): void { PaletteService.setShown(false) }
        function size(mode: string): void { PaletteService.setSize(mode) }
        function toggleSize(): void { PaletteService.toggleSize() }
        function shuffle(): void { PaletteService.shuffle() }
        function resetPosition(): void {
            shellRoot.paletteCardResetRequested = true
            if (paletteCardWidgetLoader.item) paletteCardWidgetLoader.item.resetPosition()
            WidgetClones.clearAll("palettecard")
            shellRoot.paletteCardResetRequested = false
        }
    }

    IpcHandler {
        target: "mediacard"
        function toggle(): void { MediaCardService.setShown(!MediaCardService.shown) }
        function show(): void { MediaCardService.setShown(true) }
        function hide(): void { MediaCardService.setShown(false) }
        function resetPosition(): void {
            shellRoot.mediaCardResetRequested = true
            if (mediaCardWidgetLoader.item) mediaCardWidgetLoader.item.resetPosition()
            WidgetClones.clearAll("mediacard")
            shellRoot.mediaCardResetRequested = false
        }
    }

    DesktopMenu {}
    EditTray {}
    EditDragGhost {}

    Connections {
        target: GameModeService
        function onEnabledChanged() {
            if (GameModeService.enabled) {
                EditMode.closeMenu()
                EditMode.close()
            }
        }
    }

    LazyLoader {
        active: EditMode.screenName !== ""

        Scope {
            Variants {
                model: Quickshell.screens
                EditGuides {}
            }
        }
    }
}
