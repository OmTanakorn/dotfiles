import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Image {
    id: cover
    readonly property var player: Mpris.players.values.find(p =>
        p.dbusName === "org.mpris.MediaPlayer2.spotify" || p.dbusName.startsWith("org.mpris.MediaPlayer2.spotify.")) ?? null
    readonly property alias theme: albumTheme
    property string paletteSource: ""
    property bool paletteSlot: false

    source: player?.trackArtUrl ?? ""
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    sourceSize: Qt.size(64, 64)

    onSourceChanged: {
        paletteSource = "";
        if (paletteTimer.ready)
            paletteTimer.restart();
    }

    Timer {
        id: paletteTimer
        readonly property bool ready: cover.status === Image.Ready && (cover.Window.window?.visible ?? false)
        interval: 100
        onReadyChanged: {
            if (ready)
                restart();
            else
                stop();
        }
        onTriggered: {
            const requestedSource = cover.source.toString();
            // Quantize the rendered artwork so local and remote covers use the same path.
            cover.grabToImage(result => {
                if (cover.source.toString() !== requestedSource || cover.status !== Image.Ready)
                    return;
                cover.paletteSlot = !cover.paletteSlot;
                const path = Quickshell.cachePath("spotify-cover-" + Number(cover.paletteSlot) + ".png");
                if (result.saveToFile(path))
                    cover.paletteSource = "file://" + path;
            }, Qt.size(64, 64));
        }
    }

    ColorQuantizer {
        id: palette
        source: cover.paletteSource
        depth: 3
        rescaleSize: 64
    }
    AlbumTheme {
        id: albumTheme
        artworkSource: cover.source
        artworkReady: cover.status === Image.Ready && cover.paletteSource.length > 0
        colors: palette.colors
    }
}
