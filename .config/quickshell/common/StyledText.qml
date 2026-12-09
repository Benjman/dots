import QtQuick

Text {
    color: Theme.fg
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    font.weight: Font.Medium
    font.features: { "tnum": 1, "cv11": 1 }  // tabular digits; single-storey a
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
    renderType: Text.QtRendering

    Behavior on color {
        ColorAnimation { duration: Theme.animFast }
    }
}
