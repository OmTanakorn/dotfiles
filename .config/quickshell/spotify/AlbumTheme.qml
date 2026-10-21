import QtQuick

QtObject {
    id: theme
    property url artworkSource
    property bool artworkReady: true
    property var colors: []
    readonly property bool available: artworkReady && artworkSource.toString().length > 0 && colors.length > 0
    readonly property color dominant: {
        if (!available)
            return "#111313";
        // Prefer a chromatic background over white/black areas of the cover.
        for (const color of colors) {
            if (color.hslSaturation >= 0.15 && color.hslLightness >= 0.12 && color.hslLightness <= 0.85)
                return color;
        }
        return colors[0];
    }
    // Cap lightness so white controls remain legible even on bright artwork.
    readonly property color background: available
        ? Qt.hsla(dominant.hslHue, Math.min(0.65, dominant.hslSaturation), Math.max(0.10, Math.min(0.22, dominant.hslLightness * 0.5)), 1)
        : "#111313"
    readonly property color border: available ? Qt.tint(background, "#30ffffff") : "#303333"
    readonly property color hover: available ? Qt.tint(background, "#20ffffff") : "#303533"
    readonly property color track: available ? Qt.tint(background, "#60ffffff") : "#414644"
    readonly property color muted: available ? Qt.tint(background, "#bfffffff") : "#a7acaa"
}
