import QtQuick
import Quickshell
import qs.services
import qs.modules.common

// General: how the shell looks and behaves. Light or dark and the colours,
// time, and the shell itself.
SettingsPage {
    id: page

    // With one theme per monitor, Colours picks for this one
    // (ThemeService.pickTheme; the main monitor's is the shell's theme).
    readonly property string screenName: QsWindow.window && QsWindow.window.screen ? String(QsWindow.window.screen.name) : ""

    SectionCard {
        title: "Look"

        SettingChoice {
            label: "Mode"
            sublabel: "Light, dark, or near-black"
            current: ThemeService.mode
            options: [
                { id: "light", label: "Light", icon: "light_mode" },
                { id: "dark", label: "Dark", icon: "dark_mode" },
                { id: "darker", label: "Darker", icon: "bedtime" }
            ]
            onPicked: id => ThemeService.setModeAndSystem(id)
        }

        SettingChoice {
            label: "Colours"
            sublabel: "Whose colours the shell wears"
            current: ThemeService.themeFor(page.screenName)
            options: ThemeService.groups.map(g => ({
                id: g.id,
                label: g.name,
                swatch: [g.c.border, g.c.A, g.c.B]
            }))
            onPicked: id => ThemeService.pickTheme(page.screenName, id)
        }
    }

    SectionCard {
        title: "Time"
        icon: "schedule"

        SettingToggle {
            icon: "schedule"
            label: "24-hour time"
            checked: SettingsService.flag("time.use24h")
            onToggled: {
                const on = !SettingsService.flag("time.use24h")
                SettingsService.set("time.use24h", on)
                // The desktop clock card keeps its own copy of this.
                ClockService.setUse24h(on)
            }
        }
    }

    SectionCard {
        title: "Shell"

        SettingAction {
            icon: "refresh"
            label: "Reload shell"
            detail: "Rebuild every window"
            onActivated: Quickshell.reload(true)
        }

        SettingAction {
            icon: "restart_alt"
            label: "Reset settings"
            detail: SettingsService.changedCount === 0 ? "Nothing changed"
                : SettingsService.changedCount + (SettingsService.changedCount === 1 ? " change" : " changes")
            onActivated: SettingsService.reset()
        }

        SettingChoice {
            label: "Picture picker"
            sublabel: "The window that opens when you pick a picture (avatar, banner, pictures on the desktop). Auto: KDE's if installed. GTK / system goes through the desktop portal and can be slow"
            current: SettingsService.get("files.chooser")
            options: [
                { id: "auto", label: "Auto", icon: "auto_awesome" },
                { id: "kdialog", label: "KDE", icon: "folder_open" },
                { id: "zenity", label: "GTK / system", icon: "desktop_windows" },
                { id: "yad", label: "yad", icon: "folder" }
            ]
            onPicked: id => SettingsService.set("files.chooser", id)
        }
    }

    SectionCard {
        title: "Hooks"

        Text {
            width: page.fullWidth
            text: "Run custom scripts when system events occur. Each value is passed as a separate argument. The input placeholders show the argument order."
            color: Theme.pInkSub
            font.family: Theme.fontFamily
            font.pixelSize: 15
            wrapMode: Text.WordWrap
        }

        Repeater {
            model: HookService.definitions
            delegate: Column {
                required property var modelData
                width: page.fullWidth
                spacing: 4

                Text {
                    width: parent.width
                    text: modelData.label
                    color: Theme.pInk
                    font.family: Theme.fontFamily
                    font.pixelSize: 18
                    font.weight: Font.ExtraBold
                    font.styleName: Theme.fontStyleBold
                    wrapMode: Text.WordWrap
                }

                Text {
                    width: parent.width
                    text: modelData.args
                    color: Theme.pInkSub
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                SettingText {
                    width: parent.width
                    label: ""
                    labelWidth: 0
                    value: SettingsService.get(modelData.key)
                    placeholder: modelData.example
                    onSubmitted: text => SettingsService.set(modelData.key, text);
                    onCleared: SettingsService.set(modelData.key, "");
                }
            }
        }
    }
}
