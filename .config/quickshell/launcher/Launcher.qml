import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.common

// App launcher on the focused monitor. Toggle: `qs ipc call launcher toggle`.
// Type to filter, Up/Down (or Ctrl+K/J) to pick, Enter to launch, Escape to close.
Scope {
    id: root

    property bool open: false

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.open = !root.open;
        }
    }

    LazyLoader {
        active: root.open

        PanelWindow {
            id: window

            property string query: ""
            property int current: 0

            // Lower score is a better match; -1 is no match.
            function score(app: DesktopEntry, q: string): int {
                const name = app.name.toLowerCase();
                if (name.startsWith(q))
                    return 0;
                if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q)))
                    return 1;
                if (name.includes(q))
                    return 2;
                const extra = [app.genericName, app.comment, ...(app.keywords ?? [])].join(" ").toLowerCase();
                return extra.includes(q) ? 3 : -1;
            }

            readonly property var results: {
                const q = query.trim().toLowerCase();
                return DesktopEntries.applications.values
                    .filter(a => !a.noDisplay)
                    .map(a => ({ app: a, score: q === "" ? 0 : score(a, q) }))
                    .filter(r => r.score >= 0)
                    .sort((a, b) => a.score - b.score || a.app.name.localeCompare(b.app.name))
                    .map(r => r.app);
            }

            function launch(app: DesktopEntry): void {
                if (!app)
                    return;
                if (app.runInTerminal)
                    Run.app(["kitty", "--"].concat(app.command));
                else
                    Run.app([app.id.endsWith(".desktop") ? app.id : `${app.id}.desktop`]);
                root.open = false;
            }

            onQueryChanged: current = 0

            screen: {
                const name = Hyprland.focusedMonitor?.name;
                return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
            }
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.namespace: "quickshell:launcher"
            // Below the blur rule's ignore_alpha, so only the panel itself is frosted.
            color: Qt.rgba(0, 0, 0, 0.25)

            // Click outside the panel to close.
            MouseArea {
                anchors.fill: parent
                onClicked: root.open = false
            }

            Rectangle {
                id: panel

                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.18
                width: 560
                height: column.implicitHeight + Theme.popupPadding * 2
                radius: Theme.popupRadius
                color: Theme.popupBg
                border.color: Theme.border
                border.width: 1

                // Ease in on open (the window is created fresh each time).
                ParallelAnimation {
                    running: true

                    NumberAnimation { target: panel; property: "opacity"; from: 0; to: 1; duration: Theme.animNormal; easing.type: Theme.easing }
                    NumberAnimation { target: panel; property: "scale"; from: 0.96; to: 1; duration: Theme.animNormal; easing.type: Theme.easing }
                }

                // Swallow clicks so they don't reach the close-on-click area.
                MouseArea {
                    anchors.fill: parent
                }

                ColumnLayout {
                    id: column

                    anchors.fill: parent
                    anchors.margins: Theme.popupPadding
                    spacing: 10

                    // Search field
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 44
                        radius: Theme.radius
                        color: Theme.surface

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 10

                            Icon {
                                icon: "search"
                                color: Theme.fgMuted
                            }

                            TextInput {
                                id: input

                                Layout.fillWidth: true
                                focus: true
                                color: Theme.fg
                                selectionColor: Theme.accentSoft
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeLarge
                                clip: true
                                onTextChanged: window.query = text
                                onAccepted: window.launch(window.results[window.current])

                                Keys.onPressed: event => {
                                    const n = window.results.length;
                                    const ctrl = event.modifiers & Qt.ControlModifier;
                                    if (event.key === Qt.Key_Escape) {
                                        root.open = false;
                                    } else if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J) || event.key === Qt.Key_Tab) {
                                        if (n > 0)
                                            window.current = (window.current + 1) % n;
                                    } else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K) || event.key === Qt.Key_Backtab) {
                                        if (n > 0)
                                            window.current = (window.current - 1 + n) % n;
                                    } else {
                                        return;
                                    }
                                    event.accepted = true;
                                }

                                StyledText {
                                    visible: input.text === ""
                                    text: "Search apps"
                                    color: Theme.fgDim
                                    font.pixelSize: Theme.fontSizeLarge
                                    font.weight: Font.Normal
                                }
                            }
                        }
                    }

                    ListView {
                        id: list

                        readonly property int rowHeight: 48

                        Layout.fillWidth: true
                        implicitHeight: Math.min(count, 8) * rowHeight
                        visible: count > 0
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: window.results
                        currentIndex: window.current
                        highlightMoveDuration: Theme.animFast

                        highlight: Rectangle {
                            radius: Theme.innerRadius
                            color: Theme.surfaceHover
                        }

                        delegate: MouseArea {
                            id: row

                            required property DesktopEntry modelData
                            required property int index

                            width: ListView.view.width
                            height: list.rowHeight
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: window.current = index
                            onClicked: window.launch(modelData)

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 12

                                IconImage {
                                    implicitSize: 28
                                    source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    StyledText {
                                        Layout.fillWidth: true
                                        text: row.modelData.name
                                    }

                                    StyledText {
                                        Layout.fillWidth: true
                                        visible: text !== ""
                                        text: row.modelData.genericName || row.modelData.comment
                                        color: Theme.fgMuted
                                        font.pixelSize: Theme.fontSizeSmall
                                        font.weight: Font.Normal
                                    }
                                }
                            }
                        }
                    }

                    StyledText {
                        visible: list.count === 0
                        text: "No matching apps"
                        color: Theme.fgMuted
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: 6
                        Layout.bottomMargin: 6
                    }
                }
            }
        }
    }
}
