import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root

    readonly property var mt: Theme.of(QsWindow.window)

    property bool vertical: false
    property string barPosition: "top"
    property bool micLive: false
    property bool audioLive: false
    property bool screenLive: false
    property string detailText: ""

    readonly property bool live: micLive || audioLive || screenLive

    property real reveal: live ? 1 : 0
    Behavior on reveal {
        NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
    }
    visible: reveal > 0.001
    opacity: Math.min(1, reveal * 1.5)
    scale: 0.55 + 0.45 * reveal

    property bool micShown: false
    property bool audioShown: false
    property bool screenShown: false
    function refreshShown() {
        if (micLive || audioLive || screenLive) {
            micShown = micLive
            audioShown = audioLive
            screenShown = screenLive
        }
    }
    onMicLiveChanged: {
        refreshShown()
        if (!micLive)
            pulse = 1
    }
    onAudioLiveChanged: refreshShown()
    onScreenLiveChanged: refreshShown()
    Component.onCompleted: refreshShown()

    readonly property color warn: "#f38ba8"

    property real pulse: 1
    SequentialAnimation on pulse {
        running: root.micLive
        loops: Animation.Infinite
        NumberAnimation { to: 0.45; duration: 900; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1.0; duration: 900; easing.type: Easing.InOutSine }
    }

    implicitWidth: pill.implicitWidth
    implicitHeight: pill.implicitHeight

    component Glyph: MaterialIcon {
        property bool mic: false
        size: 16
        fill: 1
        color: mic ? root.warn : mt.chipInk
        opacity: mic ? root.pulse : 1
    }

    Pill {
        id: pill
        anchors.fill: parent
        bare: true
        cornerRadius: mt.radiusBadge
        ringWidth: 0

        implicitWidth: root.vertical ? pill.barVWidth : row.implicitWidth + 12
        implicitHeight: root.vertical ? col.implicitHeight + 12 + mt.shadowOffset
                                      : mt.pillHeight + mt.shadowOffset

        Row {
            id: row
            visible: !root.vertical
            anchors.centerIn: parent
            spacing: 5

            Glyph { visible: root.micShown; mic: true; anchors.verticalCenter: parent.verticalCenter; name: "mic" }
            Glyph { visible: root.audioShown; anchors.verticalCenter: parent.verticalCenter; name: "graphic_eq" }
            Glyph { visible: root.screenShown; anchors.verticalCenter: parent.verticalCenter; name: "screen_record" }
        }

        Column {
            id: col
            visible: root.vertical
            anchors.centerIn: parent
            spacing: 4

            Glyph { visible: root.micShown; mic: true; anchors.horizontalCenter: parent.horizontalCenter; name: "mic" }
            Glyph { visible: root.audioShown; anchors.horizontalCenter: parent.horizontalCenter; name: "graphic_eq" }
            Glyph { visible: root.screenShown; anchors.horizontalCenter: parent.horizontalCenter; name: "screen_record" }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
    }
    BarTip {
        shown: area.containsMouse
        pressed: area.pressed
        text: root.detailText
        barPosition: root.barPosition
    }
}
