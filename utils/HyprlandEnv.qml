pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Shared Hyprland config-format probe (replaces 5 separate startup shell Processes).
Singleton {
    id: root

    property string configFormat: "conf"   // "lua" | "conf"
    readonly property bool isLua: configFormat === "lua"
    property bool ready: false

    Process {
        id: probeProc
        command: ["sh", "-c", "[ -f \"$HOME/.config/hypr/hyprland.lua\" ] && echo lua || echo conf"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.configFormat = (text.trim() === "lua") ? "lua" : "conf";
                root.ready = true;
            }
        }
    }
}
