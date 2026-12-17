import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

// The wallpaper for one monitor, on the background layer. Follows Theme.wallpaper,
// which wallust updates (hypr/scripts/wallpaper.sh), cross-fading to each new image.
PanelWindow {
    id: root

    required property var modelData

    screen: modelData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    // Deliberately outside "quickshell:*", which Hyprland blurs.
    WlrLayershell.namespace: "quickshell-wallpaper"
    color: Theme.schemeBg

    function show(path: string): void {
        if (path === "" || `file://${path}` === front.source.toString())
            return;
        back.source = front.source;
        front.opacity = 0;
        front.source = `file://${path}`;
    }

    Component.onCompleted: show(Theme.wallpaper)

    Connections {
        target: Theme
        function onWallpaperChanged() {
            root.show(Theme.wallpaper);
        }
    }

    // The previous image stays underneath while the new one fades in.
    Image {
        id: back

        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
    }

    Image {
        id: front

        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        onStatusChanged: if (status === Image.Ready) fadeIn.restart()

        NumberAnimation on opacity {
            id: fadeIn

            running: false
            to: 1
            duration: 1600
            easing.type: Easing.InOutQuad
            onFinished: back.source = ""
        }
    }
}
