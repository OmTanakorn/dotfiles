import QtQuick
import QtTest
import "../../.config/quickshell/spotify" as Music

TestCase {
    name: "SpotifyAlbumTheme"
    Music.AlbumTheme { id: theme }

    function artwork(color) {
        theme.artworkSource = "file:///test-cover.png";
        theme.colors = [Qt.color(color)];
    }
    function luminance(color) {
        const channels = [color.r, color.g, color.b].map(c => c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4));
        return channels[0] * 0.2126 + channels[1] * 0.7152 + channels[2] * 0.0722;
    }
    function init() {
        theme.artworkSource = "";
        theme.artworkReady = true;
        theme.colors = [];
    }
    function test_missing_or_loading_artwork_uses_neutral_background() {
        compare(theme.background, "#111313");
        artwork("#28518a");
        verify(theme.available);
        theme.artworkReady = false;
        compare(theme.background, "#111313");
    }
    function test_new_artwork_changes_hue() {
        artwork("#28518a");
        verify(theme.background.b > theme.background.r * 1.5);
        artwork("#b42d26");
        verify(theme.background.r > theme.background.b * 1.5);
    }
    function test_bright_artwork_keeps_text_readable_data() {
        return [
            {tag: "white", color: "#ffffff"},
            {tag: "yellow", color: "#ffff00"},
            {tag: "green", color: "#00ff00"},
            {tag: "blue", color: "#28518a"},
            {tag: "black", color: "#000000"}
        ];
    }
    function test_bright_artwork_keeps_text_readable(data) {
        artwork(data.color);
        verify(theme.available);
        const background = luminance(theme.background);
        verify((luminance(theme.muted) + 0.05) / (background + 0.05) >= 4.5);
        verify((1.05) / (background + 0.05) >= 4.5);
    }
}
