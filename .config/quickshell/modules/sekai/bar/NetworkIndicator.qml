import QtQuick
import Quickshell
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root

    readonly property var mt: Theme.of(QsWindow.window)

    property string downLabel: "0 KB/s"
    property string upLabel: "0 KB/s"
    property string localIp: ""
    property bool vertical: false
    property string barPosition: "top"

    readonly property string tipText: (root.localIp !== "" ? root.localIp + " · " : "") + "Download " + root.downLabel + " · Upload " + root.upLabel

    implicitWidth: pill.implicitWidth
    implicitHeight: pill.implicitHeight

    TextMetrics {
        id: widest
        font.family: mt.fontFamily
        font.pixelSize: mt.fontSizeInfo
        font.weight: mt.fontWeightBold
        font.styleName: mt.fontStyleBold
        text: "9.9 MB/s"
    }

    component Speed: RowLayout {
        property string icon
        property string value
        spacing: 4

        MaterialIcon {
            Layout.alignment: Qt.AlignVCenter
            name: icon
            size: 18
            color: mt.chipInk
        }

        Text {
            Layout.preferredWidth: Math.ceil(widest.width)
            horizontalAlignment: Text.AlignRight
            text: value
            color: mt.chipInk
            font.family: mt.fontFamily
            font.pixelSize: mt.fontSizeInfo
            font.weight: mt.fontWeightBold
            font.styleName: mt.fontStyleBold
        }
    }

    component VSpeed: Column {
        property string icon
        property string value
        spacing: 1

        MaterialIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: icon
            size: 18
            color: mt.chipInk
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: value.replace(" ", "\n")
            horizontalAlignment: Text.AlignHCenter
            color: mt.chipInk
            font.family: mt.fontFamily
            font.pixelSize: mt.fontSizeInfo
            font.weight: mt.fontWeightBold
            font.styleName: mt.fontStyleBold
        }
    }

    Pill {
        id: pill
        anchors.fill: parent
        cornerRadius: mt.radiusBadge
        fillColor: mt.chipFill
        ringWidth: 6
        implicitWidth: root.vertical ? pill.barVWidth : row.implicitWidth + (pill.capsule ? 20 : 24)
        implicitHeight: root.vertical
            ? vcol.implicitHeight + (pill.capsule ? 4 : 2 * ringWidth) + 12 + mt.shadowOffset
            : mt.pillHeight + mt.shadowOffset

        Column {
            id: vcol
            visible: root.vertical
            anchors.centerIn: parent
            spacing: 6

            VSpeed { anchors.horizontalCenter: parent.horizontalCenter; icon: "download_minimalistic"; value: root.downLabel }
            VSpeed { anchors.horizontalCenter: parent.horizontalCenter; icon: "upload_minimalistic"; value: root.upLabel }
        }

        RowLayout {
            id: row
            visible: !root.vertical
            anchors.centerIn: parent
            spacing: 10

            Speed { icon: "download_minimalistic"; value: root.downLabel }
            Speed { icon: "upload_minimalistic"; value: root.upLabel }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
    }

    BarTip {
        shown: area.containsMouse
        text: root.tipText
        barPosition: root.barPosition
    }
}
