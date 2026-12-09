pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Every color, size and timing lives here. Colors are derived live from the pywal
// palette (~/.cache/wal/colors.json), so the shell follows your wallpaper.
Singleton {
    id: root

    // ── pywal ────────────────────────────────────────────────────────────────
    property var wal: ({})

    readonly property color walBg: Qt.lighter(wal.special?.background ?? "#0b1010", 1)
    readonly property color walFg: Qt.lighter(wal.special?.foreground ?? "#adbec3", 1)
    readonly property var walColors: wal.colors
        ? Object.keys(wal.colors).map(k => Qt.lighter(wal.colors[k], 1))
        : [Qt.lighter("#3a636e", 1)]

    FileView {
        path: `${Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache"}/wal/colors.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.wal = JSON.parse(text());
            } catch (e) {
                console.warn("Theme: could not parse pywal colors:", e);
            }
        }
    }

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t);
    }

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    // The most colorful palette entry, which carries the wallpaper's hue.
    readonly property color seed: {
        let best = walColors[0], bestScore = -1;
        for (const c of walColors) {
            const score = c.hslSaturation * (1 - Math.abs(c.hslLightness - 0.5));
            if (c.hslHue >= 0 && score > bestScore) {
                best = c;
                bestScore = score;
            }
        }
        return best;
    }
    readonly property real hue: Math.max(0, seed.hslHue)
    readonly property real sat: Math.min(0.7, Math.max(0.42, seed.hslSaturation * 1.5))

    // ── Palette ──────────────────────────────────────────────────────────────
    readonly property color base: mix(walBg, seed, 0.08)
    readonly property color bg: alpha(base, 0.62)            // islands (blurred by Hyprland)
    readonly property color popupBg: alpha(base, 0.80)       // popups and notification cards
    readonly property color fg: mix(walFg, "#ffffff", 0.55)
    readonly property color fgMuted: alpha(fg, 0.62)
    readonly property color fgDim: alpha(fg, 0.34)
    readonly property color surface: alpha(fg, 0.07)
    readonly property color surfaceHover: alpha(fg, 0.12)
    readonly property color border: alpha(fg, 0.08)
    readonly property color track: alpha(fg, 0.12)

    readonly property color accent: Qt.hsla(hue, sat, 0.78, 1)                 // lightning
    readonly property color accentSoft: alpha(accent, 0.16)
    readonly property color accentText: mix(walBg, "#000000", 0.2)
    readonly property color accent2: Qt.hsla((hue + 0.11) % 1, sat * 0.9, 0.80, 1)  // a cooler sibling
    readonly property color warm: Qt.hsla(0.07, 0.62, 0.78, 1)                 // peach

    readonly property color good: Qt.hsla(0.36, 0.38, 0.74, 1)
    readonly property color warn: Qt.hsla(0.11, 0.72, 0.74, 1)
    readonly property color critical: Qt.hsla(0.99, 0.70, 0.74, 1)

    // ── Typography ───────────────────────────────────────────────────────────
    readonly property string fontFamily: "Inter"
    readonly property string iconFamily: "Material Symbols Rounded"
    readonly property int fontSize: 13
    readonly property int fontSizeSmall: 11
    readonly property int fontSizeLarge: 15
    readonly property int iconSize: 17

    // ── Geometry ─────────────────────────────────────────────────────────────
    readonly property int barHeight: 34      // island height
    readonly property int barMargin: 5       // matches Hyprland gaps_out
    readonly property int islandGap: 6       // between neighbouring islands
    readonly property int islandPadding: 4
    readonly property int radius: 12
    readonly property int innerRadius: 9
    readonly property int popupGap: 6
    readonly property int popupPadding: 16
    readonly property int popupRadius: 18

    // ── Motion ───────────────────────────────────────────────────────────────
    readonly property int animFast: 140
    readonly property int animNormal: 260
    readonly property int animSlow: 420
    readonly property int easing: Easing.OutCubic
    readonly property int easingBouncy: Easing.OutBack
}
