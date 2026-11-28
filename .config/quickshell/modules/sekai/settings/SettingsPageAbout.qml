import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets

// About: what this shell is and who made the parts.
SettingsPage {
    id: page

    SectionCard {
        id: heroCard
        title: "This shell"

        // The mark: the same cyan-mint ring the selected tab has, big.
        Item {
            width: 96
            height: 96

            Rectangle {
                x: mt.quickFlat ? 0 : 5
                y: 4
                width: 90
                height: 90
                radius: 45
                color: mt.pLineShadow
                antialiasing: true
            }

            Rectangle {
                width: 90
                height: 90
                radius: 45
                color: mt.pSurface
                border.width: 5
                border.color: mt.pLine
                antialiasing: true

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 11
                    radius: width / 2
                    antialiasing: true
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: mt.accentMint }
                        GradientStop { position: 1.0; color: mt.accentCyan }
                    }

                    MaterialIcon {
                        anchors.centerIn: parent
                        size: 38
                        name: "palette"
                        weight: mt.settingsIconWeight
                        fill: mt.iconFill
                        color: mt.colBorder
                    }
                }
            }
        }

        Column {
            width: page.fullWidth - 96 - 16
            height: 96
            spacing: 2

            Text {
                text: "SekaiPop"
                color: mt.pInk
                font.family: mt.fontFamily
                font.pixelSize: 34
                font.weight: Font.ExtraBold
                font.styleName: mt.fontStyleBold
            }

            Text {
                text: "A Quickshell shell for Hyprland, styled like a phone."
                color: mt.pInkSub
                font.family: mt.fontFamily
                font.pixelSize: 17
            }

            Row {
                spacing: 10
                topPadding: 8

                SettingChip {
                    label: SettingsService.changedCount === 0 ? "Default settings"
                        : SettingsService.changedCount + (SettingsService.changedCount === 1 ? " setting changed" : " settings changed")
                    icon: "tune"
                }
            }
        }
    }

    SectionCard {
        title: "Credits"

        Repeater {
            model: [
                { who: "end4 · dots-hyprland", what: "The foundation of this shell: the Hyprland config, the Anti-Flashbang shaders and how the pages are organised (GPL-3.0)" },
                { who: "pCtrade · end4-pC", what: "Inspiration for the shell's customizability, his support, and the aurora, dots, mirror and ring visualizers" },
                { who: "p3dro", what: "The Discord Voice service, ported from his fork of Illogical Impulse" },
                { who: "ilyaMiro · Serpentium", what: "The equalizer engine behind the Sekai Pad, and the structure of the welcome screen" },
                { who: "Quickshell & Hyprland", what: "The toolkit and the compositor this runs on" },
                { who: "InioX · matugen", what: "Colours drawn from the wallpaper" },
                { who: "CapnKitten · refact0r", what: "Material Discord and system24, the base of the Discord theme" },
                { who: "Material Symbols & Google Sans Flex", what: "Every icon and every letter" },
                { who: "emojibase", what: "The emoji data in the launcher (MIT)" },
                { who: "yayuuu", what: "hyprland-scroll-overview, the optional scrolling Overview plugin" },
                { who: "Open-Meteo & lyric providers", what: "Weather, and lyrics from LRCLIB, LyricsPlus, NetEase, QQ Music and Kugou" }
            ]

            delegate: Column {
                required property var modelData
                width: page.halfWidth
                spacing: 1

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: modelData.who
                    color: mt.pInk
                    font.family: mt.fontFamily
                    font.pixelSize: 17
                    font.weight: Font.ExtraBold
                    font.styleName: mt.fontStyleBold
                }

                Text {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: modelData.what
                    color: mt.pInkSub
                    font.family: mt.fontFamily
                    font.pixelSize: 15
                }
            }
        }
    }
}
