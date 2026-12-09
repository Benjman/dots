import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.common

// Time and date. Click for a calendar.
BarButton {
    id: root

    required property var bar

    padding: 12
    active: bar.openPopup === "calendar"
    onClicked: bar.togglePopup("calendar")

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    StyledText {
        text: Qt.formatDateTime(clock.date, "HH:mm")
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }

    Rectangle {
        implicitWidth: 3
        implicitHeight: 3
        radius: 1.5
        color: Theme.fgDim
    }

    StyledText {
        text: Qt.formatDateTime(clock.date, "ddd d MMM")
        color: Theme.fgMuted
    }

    CalendarPopup {
        trigger: root
        bar: root.bar
        open: root.active
        today: clock.date
        onCloseRequested: root.bar.openPopup = ""
    }
}
