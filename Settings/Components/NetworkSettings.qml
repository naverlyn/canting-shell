import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "./Common"
import "./Network"

Item {
    id: root
    property var theme: Style.theme
    property string font: Style.font

    property var interfaces: []
    property var vpns: []
    property var tailscale: ({ installed: false, running: false, state: "Stopped", ip: "", hostname: "", peers: 0 })
    property bool loading: false
    property bool busy: false

    readonly property string scriptPath: Qt.resolvedUrl("../scripts/manage_network.py").toString().replace(/^file:\/\//, "")

    function refresh() {
        if (statusProc.running) return;
        root.loading = true;
        statusProc.command = ["python3", root.scriptPath, "status"];
        statusProc.running = true;
    }

    function toggleVpn(uuid, action) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "toggle-vpn", uuid, action];
        actionProc.running = true;
    }

    function toggleTailscale(action) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "toggle-tailscale", action];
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
                        root.interfaces = data.interfaces || [];
                        root.vpns = data.vpns || [];
                        root.tailscale = data.tailscale || root.tailscale;
                    }
                } catch (e) {}
            }
        }
    }

    Process {
        id: actionProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.busy = false;
                try {
                    const data = JSON.parse(text.trim() || "{}");
                    if (data.ok) Style.notify(data.message || "Network updated");
                    else Style.notify(data.error || "Network action failed", true);
                } catch (e) {}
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
                    text: "Network & VPN"
                    font.family: Style.font
                    font.pixelSize: Style.px(20)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                }

                Text {
                    text: "Active Ethernet and wireless interfaces, IP details, WireGuard, and Tailscale"
                    font.family: Style.font
                    font.pixelSize: Style.px(12)
                    color: Style.theme.textSecondary
                }
            }

            Item { Layout.fillWidth: true }

            ActionButton {
                label: root.loading ? "Refreshing..." : "Refresh"
                btnHeight: 30
                btnEnabled: !root.loading
                onClicked: root.refresh()
            }
        }

        NetworkInterfacesCard { pageRoot: root }
        NetworkVpnCard { pageRoot: root }
    }
}
