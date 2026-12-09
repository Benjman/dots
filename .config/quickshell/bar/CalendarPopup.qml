import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.common

BarPopup {
    id: root

    property date today: new Date()
    property int monthOffset: 0
    readonly property date shownMonth: new Date(today.getFullYear(), today.getMonth() + monthOffset, 1)

    contentWidth: 312
    onOpenChanged: if (open) monthOffset = 0

    PopupHeader {
        icon: "calendar_month"
        title: Qt.formatDateTime(root.today, "dddd")
        subtitle: Qt.formatDateTime(root.today, "d MMMM yyyy")
    }

    // Month navigation.
    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4

        StyledText {
            text: Qt.formatDateTime(root.shownMonth, "MMMM yyyy")
            font.weight: Font.DemiBold
            Layout.fillWidth: true
            Layout.leftMargin: 4
        }

        Repeater {
            model: [{ icon: "chevron_left", step: -1 }, { icon: "chevron_right", step: 1 }]

            delegate: MouseArea {
                id: nav

                required property var modelData

                implicitWidth: 28
                implicitHeight: 28
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.monthOffset += modelData.step

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: nav.containsMouse ? Theme.surfaceHover : "transparent"
                }

                Icon {
                    anchors.centerIn: parent
                    icon: nav.modelData.icon
                    color: Theme.fgMuted
                }
            }
        }
    }

    DayOfWeekRow {
        Layout.fillWidth: true
        locale: grid.locale

        delegate: StyledText {
            required property string shortName

            text: shortName.slice(0, 2)
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.fgDim
        }
    }

    MonthGrid {
        id: grid

        Layout.fillWidth: true
        month: root.shownMonth.getMonth()
        year: root.shownMonth.getFullYear()
        spacing: 2

        delegate: Item {
            id: day

            required property var model
            readonly property bool isToday: model.today
            readonly property bool inMonth: model.month === grid.month

            implicitWidth: 36
            implicitHeight: 34

            Rectangle {
                anchors.centerIn: parent
                width: 30
                height: 30
                radius: width / 2
                color: day.isToday ? Theme.accent : "transparent"
            }

            StyledText {
                anchors.centerIn: parent
                text: day.model.day
                font.weight: day.isToday ? Font.DemiBold : Font.Normal
                color: day.isToday ? Theme.accentText : day.inMonth ? Theme.fg : Theme.fgDim
            }
        }
    }
}
