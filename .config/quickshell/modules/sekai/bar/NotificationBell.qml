import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root

    readonly property var mt: Theme.of(QsWindow.window)

    property bool vertical: false
    property string barPosition: "top"
    property int count: 0
    property bool dnd: false

    signal togglePanel()
    signal toggleDnd()

    readonly property color warn: "#f38ba8"
    readonly property string countText: root.count > 99 ? "99+" : String(root.count)

    implicitWidth: pill.implicitWidth
    implicitHeight: pill.implicitHeight

    Pill {
        id: pill
        anchors.fill: parent
        bare: true
        cornerRadius: mt.radiusBadge
        ringWidth: 0

        implicitWidth: root.vertical ? pill.barVWidth : glyph.width + sup.extra + 12
        implicitHeight: root.vertical ? glyph.height + 18 + mt.shadowOffset
                                      : mt.pillHeight + mt.shadowOffset

        Item {
            id: glyph
            width: icon.width
            height: icon.height
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -sup.extra / 2

            MaterialIcon {
                id: icon
                name: root.dnd ? "bell_off" : "bell"
                size: 16
                fill: 1
                color: mt.chipInk
                opacity: root.dnd ? 0.6 : 1
            }

            Text {
                id: sup
                readonly property real extra: visible ? Math.max(0, x + implicitWidth - icon.width) : 0
                visible: root.count > 0
                x: icon.width - 3
                y: -implicitHeight * 0.35
                text: root.countText
                color: root.warn
                font.family: mt.fontFamily
                font.pixelSize: Math.round(mt.fontSizeInfo * 0.7)
                font.weight: mt.fontWeightBold
                font.styleName: mt.fontStyleBold
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                root.toggleDnd()
            else
                root.togglePanel()
        }
    }

    BarTip {
        shown: area.containsMouse
        pressed: area.pressed
        text: (root.count === 1 ? "1 notification" : root.count + " notifications") + (root.dnd ? " · Do not disturb" : "")
        barPosition: root.barPosition
    }
}
