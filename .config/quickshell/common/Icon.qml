import QtQuick

// A Material Symbols glyph, selected by its ligature name (e.g. "bluetooth").
Text {
    property string icon
    property real size: Theme.iconSize
    property bool filled: true

    text: icon
    color: Theme.fg
    font.family: Theme.iconFamily
    font.pixelSize: size
    font.variableAxes: { "FILL": filled ? 1 : 0, "opsz": 20, "wght": 450, "GRAD": 0 }
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
    renderType: Text.QtRendering

    Behavior on color {
        ColorAnimation { duration: Theme.animFast }
    }
}
