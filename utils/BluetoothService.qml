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
    property var devices: []
    property bool fastPoll: false
    readonly property bool scanning: scanProc.running

    function refresh() {
        if (!scanProc.running) scanProc.running = true;
    }

    function toggleRadio() {
        if (!root.available) return;
        const next = !root.enabled;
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

    function toggleDeviceConnection(mac, isConnected) {
        if (!mac) return;
        root.busyMac = mac;
        actionProc.command = ["bluetoothctl", isConnected ? "disconnect" : "connect", mac];
        actionProc.running = true;
    }

    Process {
        id: scanProc
        command: [
            "sh", "-c",
            "if ! command -v bluetoothctl >/dev/null 2>&1 || [ -z \"$(ls -A /sys/class/bluetooth 2>/dev/null)\" ]; then " +
            "echo 'STATE:none'; exit 0; fi; " +
            "if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then echo 'STATE:on'; else echo 'STATE:off'; exit 0; fi; " +
            "conn_macs=$(bluetoothctl devices Connected 2>/dev/null | awk '{print $2}'); " +
            "bluetoothctl devices 2>/dev/null | while read -r _ mac name; do " +
            "[ -z \"$mac\" ] && continue; " +
            "c='0'; for cm in $conn_macs; do [ \"$cm\" = \"$mac\" ] && c='1' && break; done; " +
            "printf 'DEV\\t%s\\t%s\\t%s\\n' \"$c\" \"$mac\" \"$name\"; " +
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
                        if (parts.length >= 3) {
                            const c = parts[1] === "1";
                            const mac = parts[2].trim();
                            const name = parts.slice(3).join("\t").trim() || mac;
                            if (c && !firstConn) firstConn = name;
                            devs.push({ mac: mac, name: name, connected: c });
                        }
                    }
                }
                devs.sort((a, b) => {
                    if (a.connected !== b.connected) return a.connected ? -1 : 1;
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
