import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root

    readonly property int barCount: Math.max(1, Math.min(10, Math.round(Number(SettingsService.get("bar.workspaceCount")) || 5)))

    function setBarCount(n) {
        SettingsService.set("bar.workspaceCount", Math.max(1, Math.min(10, n)))
    }

    Flow {
        id: groups
        x: 6
        width: root.width - 12
        y: Math.max(0, Math.round((root.height - groups.height) / 2))
        spacing: 32

        Column {
            spacing: 9

            EditPickHead {
                title: "BAR PILLS"
                value: String(root.barCount)
            }

            Row {
                spacing: 8

                EditPickKey {
                    icon: "remove"
                    onPicked: root.setBarCount(root.barCount - 1)
                }

                EditPickKey {
                    icon: "add"
                    onPicked: root.setBarCount(root.barCount + 1)
                }
            }
        }
    }
}
