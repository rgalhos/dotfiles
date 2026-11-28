import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.modules.common
import qs.modules.sekai.wallpaperSelector

Scope {
    id: root

    Connections {
        target: SettingsPanel

        function onOpenChanged() {
            if (!SettingsPanel.open)
                hold.restart()
        }
    }

    Timer {
        id: hold
        interval: 220
    }

    LazyLoader {
        active: SettingsPanel.open || hold.running

        PanelWindow {
            id: win

            readonly property var mt: Theme.of(screen)

            screen: Quickshell.screens.find(s => s.name === SettingsPanel.screenName) ?? Quickshell.screens[0]

            readonly property real uiScale: ShellScale.forScreen(win.screen)
            readonly property real dpr: win.screen ? (win.screen.devicePixelRatio ?? 1) : 1
            readonly property real faceW: 1440
            readonly property real faceH: 760
            readonly property real radius: 36
            readonly property real fit: Math.max(0.1, Math.min(win.uiScale, (win.width - 48) / win.faceW, (win.height - 48) / win.faceH))

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "sekaipop-settings"
            WlrLayershell.keyboardFocus: SettingsPanel.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            property real shownK: 0
            Component.onCompleted: win.shownK = Qt.binding(() => SettingsPanel.open ? 1 : 0)
            Behavior on shownK {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            SystemClock {
                id: clock
                precision: SystemClock.Minutes
            }

            function pad(n) {
                return n < 10 ? "0" + n : String(n)
            }

            readonly property string clockText: {
                const d = clock.date
                if (SettingsService.flag("time.use24h"))
                    return win.pad(d.getHours()) + ":" + win.pad(d.getMinutes())
                const h = d.getHours()
                return win.pad(h % 12 === 0 ? 12 : h % 12) + ":" + win.pad(d.getMinutes()) + (h < 12 ? "AM" : "PM")
            }
            readonly property string dateText: clock.date.toLocaleDateString(Qt.locale(), "ddd, d  MMM")

            Rectangle {
                anchors.fill: parent
                color: win.mt.scrim
                opacity: 0.55 * win.shownK

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onPressed: SettingsPanel.close()
                }
            }

            Item {
                id: card

                width: win.faceW
                height: win.faceH
                x: (win.width - width) / 2
                y: (win.height - height) / 2
                scale: win.fit * (0.94 + 0.06 * win.shownK)
                opacity: win.shownK

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: win.mt.shadowOffset
                    anchors.bottomMargin: -win.mt.shadowOffset
                    radius: win.radius
                    color: win.mt.pLineShadow
                }

                Rectangle {
                    anchors.fill: parent
                    radius: win.radius
                    color: win.mt.pSurface
                }

                FocusScope {
                    id: keys

                    anchors.fill: parent
                    visible: SettingsPanel.content === "settings"
                    enabled: visible
                    focus: visible

                    Keys.onPressed: event => {
                        const face = settingsFace
                        if (event.key === Qt.Key_Escape) {
                            if (face.hub)
                                SettingsPanel.close()
                            else
                                face.showHub()
                        } else if (event.key === Qt.Key_Backspace) {
                            face.showHub()
                        } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Right || (event.key === Qt.Key_Tab && !(event.modifiers & Qt.ShiftModifier))) {
                            face.step(1)
                        } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
                            face.step(-1)
                        } else if (event.key >= Qt.Key_1 && event.key < Qt.Key_1 + face.pages.length) {
                            face.go(event.key - Qt.Key_1)
                        } else if (!(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                                   && event.text.length === 1 && event.text.charCodeAt(0) > 32 && event.text.charCodeAt(0) !== 127) {
                            face.typeIntoSearch(event.text)
                        } else {
                            return
                        }
                        event.accepted = true
                    }

                    SettingsFace {
                        id: settingsFace

                        anchors.fill: parent
                        focus: true

                        screenName: SettingsPanel.screenName
                        clockText: win.clockText
                        dateText: win.dateText
                        active: SettingsPanel.settingsOpen
                        calm: true
                        screenInset: 0
                        cornerRadius: win.radius
                        renderScale: win.fit * win.dpr

                        onCloseRequested: SettingsPanel.close()
                        onWallpapersRequested: SettingsPanel.content = "wallpapers"
                        onDesktopEditRequested: SettingsPanel.editDesktop()

                        function applyWantedPage() {
                            const want = SettingsPanel.wantedPage
                            if (want === "")
                                return
                            for (let i = 0; i < settingsFace.pages.length; i++) {
                                if (settingsFace.pages[i].id === want)
                                    settingsFace.go(i)
                            }
                            SettingsPanel.wantedPage = ""
                        }

                        Component.onCompleted: settingsFace.applyWantedPage()

                        Connections {
                            target: SettingsPanel

                            function onPageRequestChanged() {
                                settingsFace.applyWantedPage()
                            }
                        }
                    }
                }

                Loader {
                    id: wallLoader

                    anchors.fill: parent
                    active: SettingsPanel.content === "wallpapers"
                    focus: active

                    onLoaded: wallLoader.item.forceActiveFocus()

                    sourceComponent: Component {
                        WallpaperFace {
                            screenName: SettingsPanel.screenName
                            clockText: win.clockText
                            dateText: win.dateText
                            screenInset: 0
                            cornerRadius: win.radius
                            renderScale: win.fit * win.dpr

                            onCloseRequested: SettingsPanel.close()
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: win.radius
                    color: "transparent"
                    border.color: win.mt.pLine
                    border.width: win.mt.borderWidth
                }
            }

            Connections {
                target: SettingsPanel

                function onContentChanged() {
                    if (SettingsPanel.content === "settings")
                        keys.forceActiveFocus()
                }
            }
        }
    }
}
