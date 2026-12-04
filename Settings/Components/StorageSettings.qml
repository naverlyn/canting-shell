import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "./Common"
import "./Storage"

Item {
    id: root
    property var theme: Style.theme
    property string font: Style.font

    property var mounts: []
    property var removable: []
    property var caches: []
    property bool loading: false
    property bool busy: false

    readonly property string scriptPath: Qt.resolvedUrl("../scripts/manage_storage.py").toString().replace(/^file:\/\//, "")

    function refresh() {
        if (statusProc.running) return;
        root.loading = true;
        statusProc.command = ["python3", root.scriptPath, "status"];
        statusProc.running = true;
    }

    function runDiskAction(action, device) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.pendingLabel = action;
        actionProc.command = ["python3", root.scriptPath, action, device];
        actionProc.running = true;
    }

    function cleanCache(targetId, label) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.pendingLabel = label;
        actionProc.command = ["python3", root.scriptPath, "clean-cache", targetId];
        actionProc.running = true;
    }

    onVisibleChanged: {
        if (visible) refresh();
    }

    Component.onCompleted: refresh()

    Process {
        id: statusProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false;
                try {
                    const data = JSON.parse(text.trim() || "{}");
                    if (data.ok) {
                        root.mounts = data.mounts || [];
                        root.removable = data.removable || [];
                        root.caches = data.caches || [];
                    }
                } catch (e) {}
            }
        }
    }

    Process {
        id: actionProc
        property string pendingLabel: ""
        stdout: StdioCollector {
            onStreamFinished: {
                root.busy = false;
                try {
                    const data = JSON.parse(text.trim() || "{}");
                    if (data.ok) {
                        Style.notify(data.message || (actionProc.pendingLabel + " complete"));
                    } else {
                        Style.notify(data.error || "Storage action failed", true);
                    }
                } catch (e) {
                    Style.notify("Storage action finished");
                }
                root.refresh();
            }
        }
    }

    SettingsScrollPage {
        contentSpacing: 16
        showScrollBar: false

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: "Storage & Disks"
                    font.family: Style.font
                    font.pixelSize: Style.px(20)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                }

                Text {
                    text: "Mounted drives, removable USB devices, and user cache cleanup"
                    font.family: Style.font
                    font.pixelSize: Style.px(12)
                    color: Style.theme.textSecondary
                }
            }

            Item { Layout.fillWidth: true }

            ActionButton {
                label: root.loading ? "Scanning..." : "Refresh"
                btnHeight: 30
                btnEnabled: !root.loading
                onClicked: root.refresh()
            }
        }

        StorageDrivesCard { pageRoot: root }
        StorageRemovableCard { pageRoot: root }
        StorageCacheCard { pageRoot: root }
    }
}
