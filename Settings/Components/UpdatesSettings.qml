import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "./Common"
import "./Updates"

Item {
    id: root
    property var theme: Style.theme
    property string font: Style.font

    property bool checking: false
    property bool hasChecked: false
    property int repoCount: 0
    property int aurCount: 0
    property int totalCount: 0
    property string aurHelper: "yay"
    property string lastChecked: ""
    property var packages: []

    readonly property string scriptPath: Qt.resolvedUrl("../scripts/manage_updates.py").toString().replace(/^file:\/\//, "")

    function checkUpdates() {
        if (checkProc.running) return;
        root.checking = true;
        checkProc.command = ["python3", root.scriptPath, "check"];
        checkProc.running = true;
    }

    function launchTerminalUpdate() {
        const helper = root.aurHelper !== "" ? root.aurHelper : "sudo pacman";
        const cmd = helper + " -Syu; echo; read -n 1 -s -r -p 'Press any key to close...'";
        Quickshell.execDetached(["kitty", "--title", "System Update", "-e", "bash", "-c", cmd]);
        Style.notify("Launched system update in Kitty");
    }

    onVisibleChanged: {
        if (visible && !root.hasChecked) checkUpdates();
    }

    Process {
        id: checkProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.checking = false;
                root.hasChecked = true;
                try {
                    const data = JSON.parse(text.trim() || "{}");
                    if (data.ok) {
                        root.repoCount = data.repoCount || 0;
                        root.aurCount = data.aurCount || 0;
                        root.totalCount = data.totalCount || 0;
                        root.aurHelper = data.aurHelper || "";
                        root.lastChecked = data.lastChecked || "";
                        root.packages = data.packages || [];
                    }
                } catch (e) {}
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
                    text: "System Updates"
                    font.family: Style.font
                    font.pixelSize: Style.px(20)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                }

                Text {
                    text: "Pending Arch repository and AUR package updates"
                    font.family: Style.font
                    font.pixelSize: Style.px(12)
                    color: Style.theme.textSecondary
                }
            }

            Item { Layout.fillWidth: true }
        }

        UpdatesHeroCard { pageRoot: root }
        UpdatesPackageListCard { pageRoot: root }
    }
}
