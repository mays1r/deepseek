// Quickshell shell.qml — bar for niri (Tokyo Night inspired)
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.SystemTray

ShellRoot {
    id: shell

    readonly property color cBg:    "#eb0a0e14"
    readonly property color cFg:    "#d8dee9"
    readonly property color cFgDim: "#7c8a9c"
    readonly property color cAcc:   "#7aa2f7"
    readonly property color cAcc2:  "#bb9af7"
    readonly property color cBord:  "#267aa2f7"

    PanelWindow {
        id: bar
        anchors.top = true
        anchors.left = true
        anchors.right = true
        implicitHeight: 44
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            anchors.topMargin: 6
            radius: 14
            color: shell.cBg
            border.color: shell.cBord
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 14

                Row {
                    id: wsRow
                    spacing: 6
                    Layout.alignment: Qt.AlignVCenter
                    property var workspaces: []
                    property int focusedId: -1

                    Process {
                        command: ["niri", "msg", "--json", "event-stream"]
                        running: true
                        stdout: SplitParser {
                            onRead: data => {
                                try {
                                    const ev = JSON.parse(data);
                                    if (ev.WorkspacesChanged) {
                                        wsRow.workspaces = ev.WorkspacesChanged.workspaces
                                            .filter(w => w.active_window_id !== null || w.id <= 9)
                                            .sort((a, b) => a.idx - b.idx);
                                    } else if (ev.WorkspaceActivated) {
                                        wsRow.focusedId = ev.WorkspaceActivated.id;
                                    }
                                } catch(e) { }
                            }
                        }
                    }

                    Repeater {
                        model: wsRow.workspaces
                        Rectangle {
                            width: modelData.id === wsRow.focusedId ? 26 : 10
                            height: 10
                            radius: 5
                            color: modelData.id === wsRow.focusedId
                                   ? shell.cAcc
                                   : (modelData.active_window_id ? shell.cAcc2 : "#2a3040")
                            Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Item {
                    Layout.alignment: Qt.AlignVCenter
                    implicitWidth: clk.implicitWidth + 16
                    implicitHeight: 28
                    property var now: new Date()
                    Timer {
                        interval: 1000; running: true; repeat: true
                        onTriggered: parent.now = new Date()
                    }
                    Text {
                        id: clk
                        anchors.centerIn: parent
                        text: Qt.formatTime(parent.now, "HH:mm")
                        color: shell.cFg
                        font.family: "Inter"
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        font.letterSpacing: 0.5
                    }
                }

                Item { Layout.fillWidth: true }

                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 10
                    property int cpu: 0
                    property int mem: 0

                    Process {
                        command: ["sh", Quickshell.env("HOME") + "/.config/quickshell/scripts/stats.sh"]
                        running: true
                        stdout: SplitParser {
                            onRead: data => {
                                try {
                                    const d = JSON.parse(data);
                                    parent.cpu = d.cpu;
                                    parent.mem = d.mem;
                                } catch(e) { }
                            }
                        }
                    }

                    Text {
                        text: "▲ " + parent.cpu + "%"
                        color: parent.cpu > 70 ? "#f7768e" : shell.cFgDim
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: "▮ " + parent.mem + "%"
                        color: parent.mem > 80 ? "#f7768e" : shell.cFgDim
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 8
                    Repeater {
                        model: SystemTray.items
                        IconImage {
                            source: modelData.icon
                            implicitSize: 18
                            MouseArea {
                                anchors.fill: parent
                                onClicked: modelData.activate()
                            }
                        }
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: ""
                    color: shell.cFgDim
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 16
                    MouseArea {
                        anchors.fill: parent
                        onClicked: Quickshell.execDetached(["fuzzel", "--dmenu", "--prompt=⏻ "])
                    }
                }
            }
        }
    }
}
