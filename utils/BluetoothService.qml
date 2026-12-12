pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Shared Bluetooth state & bluetoothctl singleton (prevents per-bar/per-monitor polling duplication).
Singleton {
    id: root

    property bool available: true
    property bool enabled: false
    property string connectedDeviceName: ""
    property string busyMac: ""
    property string lastError: ""
    property var devices: []
    property bool fastPoll: false
    readonly property bool scanning: scanProc.running

    function clearError() {
        root.lastError = "";
    }

    function refresh() {
        if (!scanProc.running) scanProc.running = true;
    }

    function setEnabled(next) {
        if (!root.available) return;
        root.lastError = "";
        root.enabled = next;
        if (!next) {
            root.connectedDeviceName = "";
            root.devices = [];
        }
        actionProc.command = next
            ? ["sh", "-c", "rfkill unblock bluetooth 2>/dev/null || true; bluetoothctl power on"]
            : ["bluetoothctl", "power", "off"];
        actionProc.running = true;
    }

    function toggleRadio() {
        setEnabled(!root.enabled);
    }

    function connectDevice(mac) {
        if (!mac || actionProc.running) return;
        root.lastError = "";
        root.busyMac = mac;
        actionProc.command = [
            "python3",
            Qt.resolvedUrl("../Settings/scripts/bt_connect.py").toString().replace(/^file:\/\//, ""),
            mac
        ];
        actionProc.running = true;
    }

    function disconnectDevice(mac) {
        if (!mac || actionProc.running) return;
        root.lastError = "";
        root.busyMac = mac;
        actionProc.command = ["bluetoothctl", "disconnect", mac];
        actionProc.running = true;
    }

    function forgetDevice(mac) {
        if (!mac || actionProc.running) return;
        root.lastError = "";
        root.busyMac = mac;
        actionProc.command = ["bluetoothctl", "remove", mac];
        actionProc.running = true;
    }

    function toggleDeviceConnection(mac, isConnected) {
        if (isConnected) disconnectDevice(mac);
        else connectDevice(mac);
    }

    Process {
        id: scanProc
        command: [
            "sh", "-c",
            "if ! command -v bluetoothctl >/dev/null 2>&1 || [ -z \"$(ls -A /sys/class/bluetooth 2>/dev/null)\" ]; then " +
            "echo 'STATE:none'; exit 0; fi; " +
            "if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then echo 'STATE:on'; else echo 'STATE:off'; exit 0; fi; " +
            "conn_macs=$(bluetoothctl devices Connected 2>/dev/null | awk '{print $2}'); " +
            "paired_macs=$(bluetoothctl devices Paired 2>/dev/null | awk '{print $2}'); " +
            "bluetoothctl devices 2>/dev/null | while read -r _ mac name; do " +
            "[ -z \"$mac\" ] && continue; " +
            "c='0'; for cm in $conn_macs; do [ \"$cm\" = \"$mac\" ] && c='1' && break; done; " +
            "p='0'; for pm in $paired_macs; do [ \"$pm\" = \"$mac\" ] && p='1' && break; done; " +
            "printf 'DEV\\t%s\\t%s\\t%s\\t%s\\n' \"$c\" \"$p\" \"$mac\" \"$name\"; " +
            "done"
        ]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                const devs = [];
                let firstConn = "";
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (!line) continue;
                    if (line.startsWith("STATE:")) {
                        const st = line.substring(6).trim();
                        root.available = (st !== "none");
                        root.enabled = (st === "on");
                    } else if (line.startsWith("DEV\t")) {
                        const parts = line.split("\t");
                        if (parts.length >= 4) {
                            const c = parts[1] === "1";
                            const p = parts[2] === "1";
                            const mac = parts[3].trim();
                            const name = parts.slice(4).join("\t").trim() || mac;
                            if (c && !firstConn) firstConn = name;
                            devs.push({ mac: mac, name: name, connected: c, paired: p });
                        }
                    }
                }
                devs.sort((a, b) => {
                    if (a.connected !== b.connected) return a.connected ? -1 : 1;
                    if (a.paired !== b.paired) return a.paired ? -1 : 1;
                    return a.name.localeCompare(b.name);
                });
                root.connectedDeviceName = firstConn;
                root.devices = devs;
            }
        }
    }

    Process {
        id: actionProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t && /failed|error|not available/i.test(t) && !/successful/i.test(t)) {
                    root.lastError = t.split("\n").pop().trim();
                }
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t) root.lastError = t.split("\n").pop().trim();
            }
        }
        onExited: {
            root.busyMac = "";
            root.refresh();
        }
    }

    Timer {
        interval: root.fastPoll ? 5000 : 15000
        running: root.available || root.fastPoll
        repeat: true
        onTriggered: root.refresh()
    }
}
