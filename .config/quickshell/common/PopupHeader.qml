import QtQuick
import QtQuick.Layouts

// Icon tile + title + subtitle, with room on the right for a control.
RowLayout {
    id: root

    property string icon
    property string title
    property string subtitle
    property bool highlighted: true
    default property alias trailing: trailingRow.data

    Layout.fillWidth: true
    spacing: 12

    IconChip {
        icon: root.icon
        highlighted: root.highlighted
    }

    ColumnLayout {
        spacing: 1
        Layout.fillWidth: true

        StyledText {
            text: root.title
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Font.DemiBold
            Layout.fillWidth: true
        }

        StyledText {
            visible: text !== ""
            text: root.subtitle
            font.pixelSize: 12
            font.weight: Font.Normal
            color: Theme.fgMuted
            Layout.fillWidth: true
        }
    }

    RowLayout {
        id: trailingRow

        spacing: 8
    }
}
