import QtQuick
import QtTest
import "../../.config/quickshell/spotify" as Music

TestCase {
    id: test
    name: "SpotifySeekBar"
    when: windowShown
    width: 400
    height: 100
    visible: true
    QtObject {
        id: player
        property real position: 15
        property real length: 200
        property bool canSeek: true
        property bool positionSupported: true
        property string uniqueId: "first-track"
    }
    Music.SeekBar {
        id: bar
        width: 360
        anchors.centerIn: parent
        player: player
    }
    function init() {
        bar.player = player;
        player.position = 15;
        player.canSeek = true;
        player.uniqueId = "first-track";
    }
    function test_drag_commits_only_on_release_and_keeps_drag_position() {
        const slider = findChild(bar, "track-position");
        mousePress(slider, 20, slider.height / 2);
        mouseMove(slider, slider.width * 0.75, slider.height / 2);
        compare(player.position, 15);
        // Playback updates must not reset the thumb during a drag.
        player.position = 30;
        verify(slider.value > 100);
        mouseRelease(slider, slider.width * 0.75, slider.height / 2);
        verify(player.position > 100 && player.position < 180);
    }
    function test_track_change_during_drag_does_not_seek_new_track() {
        const slider = findChild(bar, "track-position");
        mousePress(slider, 20, slider.height / 2);
        mouseMove(slider, slider.width * 0.75, slider.height / 2);
        player.uniqueId = "next-track";
        player.position = 0;
        mouseRelease(slider, slider.width * 0.75, slider.height / 2);
        compare(player.position, 0);
    }
    function test_missing_player_disables_seeking() {
        bar.player = null;
        const slider = findChild(bar, "track-position");
        compare(slider.enabled, false);
        mouseClick(slider, slider.width * 0.75, slider.height / 2);
        compare(player.position, 15);
    }
}
