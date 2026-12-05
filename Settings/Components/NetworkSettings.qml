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

    property bool ethernetEnabled: true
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

    function importVpn(vpnType, filePath, customName) {
        if (actionProc.running) return;
        root.busy = true;
        const cmd = ["python3", root.scriptPath, "import-vpn", vpnType, filePath];
        if (customName && customName.trim() !== "") cmd.push(customName.trim());
        actionProc.command = cmd;
        actionProc.running = true;
    }

    function deleteVpn(uuid) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "delete-vpn", uuid];
        actionProc.running = true;
    }

    function setEthernetEnabled(enabled) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "set-eth-enabled", enabled ? "on" : "off"];
        actionProc.running = true;
    }

    function toggleEthernet(deviceName, action) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "toggle-eth", deviceName, action];
        actionProc.running = true;
    }

    function saveEthernetConfig(payload) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "config-eth", JSON.stringify(payload)];
        actionProc.running = true;
    }

    function openEthernetModal(iface) {
        ethConfigModal.openForInterface(iface);
    }

    function openImportModal() {
        importVpnModal.openFresh();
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

    Timer {
        interval: 5000
        repeat: true
        running: root.visible && !root.busy
        onTriggered: root.refresh()
    }

    Process {
        id: statusProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false;
                try {
                    const data = JSON.parse(text.trim() || "{}");
                    if (data.ok) {
                        if (data.ethernet_enabled !== undefined) root.ethernetEnabled = Boolean(data.ethernet_enabled);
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

            Text {
                text: "Ethernet & VPN"
                font.family: Style.font
                font.pixelSize: Style.px(20)
                font.bold: Style.boldHeadings
                color: Style.theme.textPrimary
                Layout.alignment: Qt.AlignVCenter
            }

            Item { Layout.fillWidth: true }

            SwitchToggle {
                checked: root.ethernetEnabled
                autoToggle: false
                invertThumb: true
                enabled: !root.busy && root.interfaces.length > 0
                onToggled: (nextState) => root.setEthernetEnabled(nextState)
            }
        }

        NetworkInterfacesCard { pageRoot: root }
        NetworkVpnCard { pageRoot: root }
    }

    NetworkEthernetModal {
        id: ethConfigModal
        onConfigSaved: (payload) => root.saveEthernetConfig(payload)
    }

    NetworkImportVpnModal {
        id: importVpnModal
        onBrowseRequested: vpnFilePicker.openPicker("")
        onImportConfirmed: (vpnType, filePath, profileName) => root.importVpn(vpnType, filePath, profileName)
    }

    FilePickerModal {
        id: vpnFilePicker
        root: root
        title: "Select VPN Config File"
        extensions: [".conf", ".ovpn"]
        showThumbnails: false
        onFileSelected: (path) => importVpnModal.setSelectedFile(path)
    }
}
