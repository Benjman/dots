//@ pragma UseQApplication
// UseQApplication is required for native tray menus (QsMenuAnchor).

import QtQuick
import Quickshell
import qs.bar
import qs.notifications

ShellRoot {
    // One bar per connected monitor; bars are created/destroyed as monitors come and go.
    Variants {
        model: Quickshell.screens

        Bar {}
    }

    // Notification popups follow the focused monitor.
    NotificationPopups {}
}
