import QtQuick
import Quickshell

Item {
    id: root
    visible: false

    property string artUrl: ""
    property bool enabled: false

    readonly property string coverUrl: root.enabled && root.artUrl.startsWith("file://") ? root.artUrl : ""

    readonly property var palette: {
        const list = Array.from(quantizer.colors).sort((a, b) => b.hslSaturation - a.hslSaturation);
        if (list.length < 3) return null;
        const lifted = list.map(c => Qt.hsla(Math.max(c.hslHue, 0), Math.max(c.hslSaturation, 0.45),
            Math.min(Math.max(c.hslLightness, 0.62), 0.85), 1));
        return lifted.slice(0, 3);
    }

    ColorQuantizer {
        id: quantizer
        source: root.coverUrl
        depth: 2
        rescaleSize: 64
    }
}
