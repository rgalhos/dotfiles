import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../mediaControls/MediaMath.js" as MM
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.sekai.editMode

PanelWindow {
    id: win

    readonly property var mt: Theme.of(screen)
    readonly property real backgroundAlpha: 0.75

    function resetPosition(): void {
        win.clearSpot();
        win.place(true);
        win.saveSpot(card.x, card.y);
    }

    property string monitor: ""

    property bool clone: false

    readonly property var cloneSpot: win.clone ? WidgetClones.spot("mediacard", win.wantedScreen) : null
    readonly property bool spotReady: win.clone ? (WidgetClones.loaded && win.cloneSpot !== null) : MediaCardService.loaded
    readonly property real spotX: win.clone ? (win.cloneSpot ? win.cloneSpot.x : -1) : MediaCardService.posX
    readonly property real spotY: win.clone ? (win.cloneSpot ? win.cloneSpot.y : -1) : MediaCardService.posY
    readonly property real spotScale: win.clone ? (win.cloneSpot ? win.cloneSpot.scale : 0) : MediaCardService.posScale

    function saveSpot(x, y): void {
        if (win.clone)
            WidgetClones.setSpot("mediacard", win.wantedScreen, x, y, win.uiScale)
        else
            MediaCardService.setPosition(x, y, win.screen ? win.screen.name : "", win.uiScale)
    }

    function clearSpot(): void {
        if (win.clone) {
            WidgetClones.clearSpot("mediacard", win.wantedScreen)
        } else {
            MediaCardService.posX = -1
            MediaCardService.posY = -1
        }
    }

    function fixSpotScale(): void {
        if (win.clone) {
            WidgetClones.setSpot("mediacard", win.wantedScreen, win.spotX, win.spotY, win.uiScale)
        } else {
            MediaCardService.posScale = win.uiScale
            MediaCardService.persist()
        }
    }

    readonly property string wantedScreen: win.monitor !== "" ? win.monitor : MediaCardService.screenName
    screen: Quickshell.screens.find(s => s.name === win.wantedScreen) ?? DesktopMonitors.fallbackScreen

    readonly property real uiScale: ShellScale.forScreen(win.screen)
    readonly property real fullW: win.screen ? win.screen.width : 0
    readonly property real fullH: win.screen ? win.screen.height : 0
    readonly property real roomW: win.fullW / win.uiScale
    readonly property real roomH: win.fullH / win.uiScale

    readonly property bool compact: !EditMode.active && !win.gliding && EditMode.screenName === ""
        && EditMode.compactWindows && !EditMode.desktopDragAllowed && win.fullW > 0 && win.placed
    readonly property real boxPad: Math.ceil((0.16 * Math.max(card.width, card.height) + 24) * win.uiScale)
    readonly property real boxX: win.compact ? Math.max(0, Math.floor(card.x * win.uiScale - win.boxPad)) : 0
    readonly property real boxY: win.compact ? Math.max(0, Math.floor(card.y * win.uiScale - win.boxPad)) : 0
    readonly property real boxW: Math.max(1, Math.min(win.fullW,
        Math.ceil((card.x + card.width) * win.uiScale + win.boxPad)) - win.boxX)
    readonly property real boxH: Math.max(1, Math.min(win.fullH,
        Math.ceil((card.y + card.height) * win.uiScale + win.boxPad)) - win.boxY)

    FocusGate {
        id: gate
        widgetId: "mediacard"
        screenName: win.screen ? win.screen.name : ""
    }

    readonly property bool switchedOn: MediaCardService.shown && MediaCardService.loaded
    readonly property bool want: win.switchedOn && gate.show
    property real reveal: 0

    property bool armed: false

    property bool placed: false

    onWantChanged: {
        if (!win.armed) {
            popIn.stop()
            swallow.stop()
            win.reveal = win.want ? 1 : 0
        } else if (win.want) {
            swallow.stop()
            popIn.restart()
        } else {
            popIn.stop()
            swallow.restart()
        }
    }

    NumberAnimation {
        id: popIn
        target: win
        property: "reveal"
        to: 1
        duration: 460
        easing.type: Easing.OutBack
        easing.overshoot: 1.9
    }

    NumberAnimation {
        id: swallow
        target: win
        property: "reveal"
        to: 0
        duration: 300
        easing.type: Easing.InCubic
    }

    Timer {
        interval: 800
        running: MediaCardService.loaded
        onTriggered: win.armed = true
    }

    readonly property bool live: win.want || win.reveal > 0.001

    readonly property bool working: win.live || (win.switchedOn && !gate.suspended)

    visible: MediaCardService.loaded && (win.live || EditMode.active)

    WlrLayershell.layer: (chrome.raised || WallpaperService.restacking) ? WlrLayer.Bottom : WlrLayer.Background
    WlrLayershell.namespace: "sekaipop-mediacard"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    anchors {
        top: true
        left: true
        right: !win.compact
        bottom: !win.compact
    }

    margins {
        left: win.boxX
        top: win.boxY
    }

    implicitWidth: win.boxW
    implicitHeight: win.boxH

    mask: Region {
        item: cardMask
    }

    Item {
        id: cardMask
        readonly property real m: stage.editing ? 38 : 0
        readonly property real k: win.uiScale * stage.scale
        readonly property real x1: shifter.x + stage.x + (card.x + card.width + m) * k
        readonly property real y1: shifter.y + stage.y + (card.y + card.height + m) * k
        x: !win.live ? 0 : Math.max(0, Math.round(shifter.x + stage.x + (card.x - m) * k))
        y: !win.live ? 0 : Math.max(0, Math.round(shifter.y + stage.y + (card.y - m) * k))
        width: !win.live ? 1 : Math.max(0, Math.ceil(x1) - x)
        height: !win.live ? 1 : Math.max(0, Math.ceil(y1) - y)
    }

    MediaSource {
        id: media
    }

    readonly property var player: media.player
    readonly property bool present: media.present
    readonly property bool playing: media.playing
    readonly property bool hasLength: win.player !== null && win.player.lengthSupported === true
        && win.player.length > 0

    function seekBy(sec) {
        if (!lane.seekable)
            return
        win.player.positionChanged()
        const target = Math.max(0, Math.min(lane.length, win.player.position + sec))
        win.player.position = target
        lane.shownFrac = lane.length > 0 ? target / lane.length : 0
    }

    Timer {
        interval: 400
        repeat: true
        triggeredOnStart: true
        running: win.live && win.player !== null && win.player.positionSupported
        onTriggered: {
            if (win.playing)
                win.player.positionChanged()
            lane.readPosition()
        }
    }

    Connections {
        target: media

        function onTitleChanged() { lane.readPosition() }
        function onPlayerChanged() { lane.readPosition() }
    }

    function place(force) {
        if (win.roomW <= 0 || win.roomH <= 0)
            return
        if (!force && (!MediaCardService.loaded || win.roomW < card.width || win.roomH < card.height))
            return
        let x = win.spotX
        let y = win.spotY
        if (x < 0 || y < 0) {
            x = 48
            y = win.roomH - card.height - 120
        } else if (win.spotScale > 0 && win.uiScale > 0) {
            const k = win.spotScale / win.uiScale
            x *= k
            y *= k
        }
        card.x = Math.max(0, Math.min(x, win.roomW - card.width))
        card.y = Math.max(0, Math.min(y, win.roomH - card.height))
        win.placed = true
    }

    Timer {
        id: settle
        interval: 300
        onTriggered: {
            if (win.spotReady && win.spotX >= 0 && win.spotScale <= 0 && !dragArea.drag.active)
                win.fixSpotScale()
            if (!chrome.dragging && !dragArea.drag.active)
                win.place(!win.placed && MediaCardService.loaded)
        }
    }

    onWidthChanged: { Qt.callLater(win.place); settle.restart() }
    onHeightChanged: { Qt.callLater(win.place); settle.restart() }
    onUiScaleChanged: { win.place(); settle.restart() }
    onScreenChanged: { win.place(); settle.restart() }
    onVisibleChanged: settle.restart()
    Component.onCompleted: {
        win.reveal = win.want ? 1 : 0
        win.place()
    }

    Connections {
        target: WidgetClones
        enabled: win.clone
        function onSpotsChanged() { follow.restart() }
    }

    Connections {
        target: MediaCardService
        function onLoadedChanged() {
            win.place()
            settle.restart()
        }
        function onPosXChanged() { follow.restart() }
        function onPosYChanged() { follow.restart() }
        function onPosScaleChanged() { follow.restart() }
    }

    property bool gliding: false
    property bool glideOn: false

    Timer {
        id: follow
        interval: 16
        onTriggered: {
            if (chrome.dragging || dragArea.drag.active)
                return
            const ox = card.x
            const oy = card.y
            win.place()
            if (Math.abs(card.x - ox) + Math.abs(card.y - oy) < 2)
                return
            card.x = ox
            card.y = oy
            win.gliding = true
            glideStart.restart()
        }
    }

    Timer {
        id: glideStart
        interval: 80
        onTriggered: {
            win.glideOn = true
            win.place()
            glideEnd.restart()
        }
    }

    Timer {
        id: glideEnd
        interval: 640
        onTriggered: {
            win.glideOn = false
            win.gliding = false
        }
    }

    EditPreview {
        widgetId: win.clone ? "" : "mediacard"
        target: card
        pixelRatio: win.uiScale
    }

    Item {
        id: shifter
        x: -win.boxX
        y: -win.boxY
        width: win.fullW
        height: win.fullH

    EditStage {
        id: stage
        screenObj: win.screen
        uiScale: win.uiScale

        ScaleHost {
            anchors.fill: parent
            factor: win.uiScale

            Item {
                id: card

                Behavior on x {
                    enabled: win.glideOn
                    NumberAnimation { duration: 520; easing.type: Easing.OutBack; easing.overshoot: 0.9 }
                }
                Behavior on y {
                    enabled: win.glideOn
                    NumberAnimation { duration: 520; easing.type: Easing.OutBack; easing.overshoot: 0.9 }
                }

                readonly property bool classicPanel: true

                readonly property int artSize: 92
                readonly property int laneGap: 12
                readonly property int laneH: 22
                readonly property int timesH: 14
                readonly property int keysH: 40
                readonly property int keysY: card.artSize + card.laneGap + card.laneH + 2 + card.timesH + 10

                readonly property int contentW: 340
                readonly property int contentH: card.keysY + card.keysH
                readonly property int inset: mt.borderWidth + mt.outerRingWidth + 14

                width: card.contentW + card.inset * 2
                height: card.contentH + card.inset * 2 + mt.shadowOffset

                scale: Math.max(0, win.reveal) * (win.placed ? 1 : 0)
                opacity: win.reveal > 0.001 ? 1 : 0
                transformOrigin: Item.Center

                onWidthChanged: {
                    if (!chrome.dragging && !dragArea.drag.active)
                        win.place()
                }

                onHeightChanged: {
                    if (!chrome.dragging && !dragArea.drag.active)
                        win.place()
                }

                Pill {
                    anchors.fill: parent
                    cornerRadius: mt.radiusOuter
                    ringWidth: mt.borderWidth + mt.outerRingWidth
                    ringColorTop: mt.pSurfaceRing
                    ringColorBottom: ringColorTop
                    fillColor: mt.pSurface
                    opacity: win.backgroundAlpha
                    layer.enabled: win.backgroundAlpha < 1
                }

                EditChrome {
                    id: chrome
                    widgetId: "mediacard"
                    target: card
                    roomW: win.roomW
                    roomH: win.roomH
                    screenName: win.screen ? win.screen.name : ""
                    onMoved: win.saveSpot(card.x, card.y)
                    onRemoveRequested: EditMode.removeFrom("mediacard", win.screen ? win.screen.name : "")
                }

                MouseArea {
                    id: dragArea
                    z: 1
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton
                    cursorShape: EditMode.desktopDragAllowed || chrome.selected
                        ? (pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor) : Qt.ArrowCursor

                    drag.target: EditMode.desktopDragAllowed || chrome.selected ? card : null
                    drag.axis: Drag.XAndYAxis
                    drag.minimumX: 0
                    drag.maximumX: Math.max(0, win.roomW - card.width)
                    drag.minimumY: 0
                    drag.maximumY: Math.max(0, win.roomH - card.height)

                    drag.onActiveChanged: {
                        chrome.ownDrag = drag.active
                        if (!drag.active)
                            win.saveSpot(card.x, card.y)
                    }
                }

                Item {
                    id: content
                    z: 2
                    x: card.inset
                    y: card.inset
                    width: card.contentW
                    height: card.contentH

                    Rectangle {
                        id: art
                        width: card.artSize
                        height: card.artSize
                        radius: 16
                        color: mt.pSurfaceDivider
                        border.width: 3
                        border.color: mt.pLine
                        antialiasing: true

                        ClippingRectangle {
                            anchors.fill: parent
                            anchors.margins: 3
                            radius: 13
                            color: "transparent"

                            Image {
                                id: cover
                                anchors.fill: parent
                                visible: status === Image.Ready
                                asynchronous: true
                                smooth: true
                                fillMode: Image.PreserveAspectCrop
                                sourceSize: Qt.size(184, 184)
                                source: media.artUrl
                                opacity: win.playing || !win.present ? 1 : 0.65

                                Behavior on opacity {
                                    NumberAnimation { duration: 200 }
                                }
                            }
                        }

                        MaterialIcon {
                            anchors.centerIn: parent
                            visible: cover.status !== Image.Ready
                            name: win.present ? "genres" : "music_off"
                            size: 38
                            color: mt.pInkSub
                        }
                    }

                    Item {
                        id: titleBox
                        x: card.artSize + 14
                        width: card.contentW - card.artSize - 14
                        height: card.artSize

                        Column {
                            anchors.top: parent.top
                            width: parent.width
                            spacing: 2

                            Text {
                                width: parent.width
                                text: win.present ? media.title : "Nothing playing"
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                color: mt.pInk
                                font.family: mt.fontFamily
                                font.pixelSize: 17
                                font.weight: Font.ExtraBold
                                font.styleName: mt.fontStyleBold
                            }

                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: win.present ? media.artist : "Play something in any player"
                                visible: text !== ""
                                color: mt.pInkSub
                                font.family: mt.fontFamily
                                font.pixelSize: 13
                                font.weight: Font.Bold
                            }
                        }

                        Rectangle {
                            id: whoChip
                            readonly property string who: win.player && win.player.identity ? win.player.identity : ""
                            readonly property real maxTextW: titleBox.width - 16 - 18
                            visible: who !== ""
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            height: 22
                            width: Math.min(titleBox.width, whoRow.implicitWidth + 16)
                            radius: 8
                            color: mt.pSurfaceDivider
                            antialiasing: true

                            Row {
                                id: whoRow
                                anchors.centerIn: parent
                                spacing: 4

                                MaterialIcon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: win.playing ? "graphic_eq" : "pause"
                                    size: 14
                                    color: mt.pInkSub
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.min(implicitWidth, whoChip.maxTextW)
                                    elide: Text.ElideRight
                                    text: whoChip.who
                                    color: mt.pInkSub
                                    font.family: mt.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.ExtraBold
                                    font.styleName: mt.fontStyleBold
                                }
                            }
                        }
                    }

                    Item {
                        id: lane
                        y: card.artSize + card.laneGap
                        width: card.contentW
                        height: card.laneH

                        readonly property real length: win.player && win.player.lengthSupported ? Math.max(0, win.player.length) : 0
                        readonly property bool seekable: win.player !== null && win.player.canSeek && win.player.positionSupported && length > 0
                        property real shownFrac: 0
                        property bool dragging: false
                        property real dragFrac: 0
                        property real hoverFrac: 0
                        readonly property bool previewing: dragging || laneArea.containsMouse
                        readonly property real frac: dragging ? dragFrac : shownFrac

                        function readPosition() {
                            if (!win.player || length <= 0 || !win.player.positionSupported) {
                                shownFrac = 0
                                return
                            }
                            const f = Math.max(0, Math.min(1, win.player.position / length))
                            if (win.playing && !dragging && (shownFrac - f) * length > 0 && (shownFrac - f) * length < 2.5)
                                return
                            shownFrac = f
                        }

                        Item {
                            id: track
                            x: 4
                            width: parent.width - 8
                            height: parent.height

                            readonly property real headSize: 13
                            readonly property real headX: Math.min(width - headSize, Math.max(0, width * lane.frac - headSize / 2))

                            opacity: lane.seekable ? 1 : 0.55

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width
                                height: 12
                                radius: 6
                                color: mt.pSurfaceDivider
                                border.width: 2
                                border.color: mt.pLine
                            }

                            Rectangle {
                                x: 2
                                anchors.verticalCenter: parent.verticalCenter
                                height: 8
                                radius: 4
                                width: Math.max(0, track.headX + track.headSize / 2 - 2)

                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: mt.accentMint }
                                    GradientStop { position: 1.0; color: mt.accentCyan }
                                }

                                Behavior on width {
                                    enabled: !lane.dragging && win.live
                                    NumberAnimation { duration: 400 }
                                }
                            }

                            Repeater {
                                model: 3

                                Rectangle {
                                    required property int index
                                    x: track.width * (index + 1) / 4 - 1.5
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 3
                                    height: 12
                                    radius: 1.5
                                    color: mt.pLine
                                    opacity: 0.35
                                }
                            }

                            Rectangle {
                                visible: laneArea.containsMouse && !lane.dragging && lane.seekable
                                x: Math.max(0, Math.min(track.width - width, track.width * lane.hoverFrac - width / 2))
                                anchors.verticalCenter: parent.verticalCenter
                                width: 3
                                height: 16
                                radius: 1.5
                                color: mt.pInk
                                opacity: 0.5
                            }

                            Rectangle {
                                id: head
                                x: track.headX
                                y: (track.height - height) / 2 - (lane.dragging ? 3 : 0)
                                width: track.headSize
                                height: track.headSize
                                radius: 3
                                rotation: 45
                                scale: lane.dragging ? 1.25 : (laneArea.containsMouse && lane.seekable ? 1.12 : 1)
                                color: mt.accentMint
                                border.width: 2
                                border.color: mt.pLine

                                Behavior on x {
                                    enabled: !lane.dragging && win.live
                                    NumberAnimation { duration: 400 }
                                }

                                Behavior on scale {
                                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                                }
                            }

                            Pill {
                                visible: opacity > 0.01
                                opacity: lane.dragging ? 1 : 0
                                x: Math.max(-4, Math.min(track.width - width + 4, track.headX + track.headSize / 2 - width / 2))
                                y: -height - 2
                                z: 5
                                width: chipText.implicitWidth + 18
                                height: 25
                                cornerRadius: 8
                                borderWidth: 2
                                ringWidth: 2.5
                                shadowDy: 3
                                fillColor: mt.chipFill

                                Behavior on opacity {
                                    NumberAnimation { duration: 110 }
                                }

                                Text {
                                    id: chipText
                                    anchors.centerIn: parent
                                    anchors.verticalCenterOffset: -1
                                    text: MM.fmt(lane.dragFrac * lane.length)
                                    color: mt.chipInk
                                    font.family: mt.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.ExtraBold
                                    font.styleName: mt.fontStyleBold
                                }
                            }
                        }

                        MouseArea {
                            id: laneArea
                            anchors.fill: parent
                            anchors.topMargin: -6
                            anchors.bottomMargin: -4
                            enabled: lane.seekable
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true

                            function fracAt(mx) {
                                return Math.max(0, Math.min(1, (mx - track.x) / track.width))
                            }

                            onPressed: mouse => {
                                lane.dragFrac = fracAt(mouse.x)
                                lane.dragging = true
                            }

                            onPositionChanged: mouse => {
                                lane.hoverFrac = fracAt(mouse.x)
                                if (lane.dragging)
                                    lane.dragFrac = lane.hoverFrac
                            }

                            onReleased: mouse => {
                                if (!lane.dragging)
                                    return
                                lane.dragging = false
                                lane.shownFrac = lane.dragFrac
                                win.player.position = lane.dragFrac * lane.length
                            }

                            onCanceled: lane.dragging = false

                            onWheel: wheel => win.seekBy(wheel.angleDelta.y > 0 ? 5 : -5)
                        }
                    }

                    Item {
                        visible: win.hasLength
                        y: lane.y + card.laneH + 2
                        width: card.contentW
                        height: card.timesH

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            text: MM.fmt(lane.previewing ? (lane.dragging ? lane.dragFrac : lane.hoverFrac) * lane.length
                                                         : lane.shownFrac * lane.length)
                            color: lane.previewing ? mt.pInk : mt.pInkSub
                            font.family: mt.fontFamily
                            font.pixelSize: 11
                            font.weight: lane.previewing ? Font.ExtraBold : Font.Bold
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            text: MM.fmt(lane.length)
                            color: mt.pInkSub
                            font.family: mt.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                    }

                    Row {
                        x: (card.contentW - width) / 2
                        y: card.keysY
                        spacing: 8

                        Repeater {
                            model: [
                                { icon: "replay_10", act: "back", w: 38, h: 32 },
                                { icon: "skip_previous", act: "prev", w: 44, h: 36 },
                                { icon: win.playing ? "pause" : "play_arrow", act: "toggle", w: 62, h: 40 },
                                { icon: "skip_next", act: "next", w: 44, h: 36 },
                                { icon: "forward_10", act: "fwd", w: 38, h: 32 }
                            ]

                            delegate: Item {
                                id: btn
                                required property var modelData

                                readonly property bool usable: {
                                    if (!win.player)
                                        return false
                                    switch (btn.modelData.act) {
                                    case "prev": return win.player.canGoPrevious
                                    case "next": return win.player.canGoNext
                                    case "toggle": return win.player.canTogglePlaying
                                    default: return lane.seekable
                                    }
                                }
                                readonly property bool main: btn.modelData.act === "toggle"
                                readonly property bool small: btn.modelData.act === "back" || btn.modelData.act === "fwd"

                                width: btn.modelData.w
                                height: card.keysH
                                opacity: btn.usable ? 1 : 0.4

                                Pill {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: btn.modelData.w
                                    height: btn.modelData.h
                                    cornerRadius: btn.main ? 13 : 11
                                    ringWidth: btn.small ? 4 : 5
                                    fillColor: btn.main ? mt.accentCyan : mt.pSurface
                                    pressed: btnArea.pressed

                                    MaterialIcon {
                                        anchors.centerIn: parent
                                        name: btn.modelData.icon
                                        size: btn.main ? 24 : (btn.small ? 18 : 20)
                                        fill: 1
                                        color: btn.main ? mt.colBorder : mt.pInk
                                    }
                                }

                                MouseArea {
                                    id: btnArea
                                    anchors.fill: parent
                                    enabled: btn.usable
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const a = btn.modelData.act
                                        if (a === "prev")
                                            media.previous()
                                        else if (a === "next")
                                            media.next()
                                        else if (a === "back")
                                            win.seekBy(-10)
                                        else if (a === "fwd")
                                            win.seekBy(10)
                                        else
                                            media.togglePlaying()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    }
}
