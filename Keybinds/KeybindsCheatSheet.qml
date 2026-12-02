import Quickshell
import Quickshell.Io
import QtQuick
import "KeybindUtils.js" as KeybindUtils
import "Components"
import "../ThemeSwitcher"

Scope {
    id: root

    property var theme: Theme
    property string font: (root.theme && root.theme.fontFamily) ? root.theme.fontFamily : "Lato Nerd Font"
    property bool panelVisible: false
    property bool loading: false
    property var binds: []

    readonly property string scriptPath: Quickshell.shellPath("Settings/scripts/manage_keybind.py")

    function reloadBinds() {
        root.loading = true;
        queryBindsProc.running = true;
    }

    function _resolveBindCommand(bindItem) {
        if (!bindItem) return { disp: "", arg: "" };
        let disp = String(bindItem.dispatcher || "").trim();
        let arg = String(bindItem.arg || "").trim();
        if (!disp && bindItem.dispatcherLabel) {
            const parts = String(bindItem.dispatcherLabel).split("·");
            disp = (parts[0] || "").trim();
            arg = parts.slice(1).join("·").trim();
        }
        return { disp: disp, arg: arg };
    }

    function executeBind(bindItem) {
        const parsed = root._resolveBindCommand(bindItem);
        if (!parsed.disp) return;
        if (parsed.disp === "exec" && parsed.arg !== "") {
            Quickshell.execDetached(["sh", "-c", parsed.arg]);
        } else {
            Quickshell.execDetached(
                parsed.arg !== ""
                    ? ["hyprctl", "dispatch", parsed.disp, parsed.arg]
                    : ["hyprctl", "dispatch", parsed.disp]
            );
        }
    }

    function copyBindCommand(bindItem) {
        const parsed = root._resolveBindCommand(bindItem);
        if (!parsed.disp) return;
        const textToCopy = (parsed.disp === "exec" && parsed.arg !== "")
            ? parsed.arg
            : (parsed.arg !== "" ? ("hyprctl dispatch " + parsed.disp + " " + parsed.arg) : ("hyprctl dispatch " + parsed.disp));
        if (!textToCopy.trim()) return;
        Quickshell.execDetached(["wl-copy", textToCopy]);
    }

    IpcHandler {
        target: "keybinds"

        function toggle() {
            if (!root.panelVisible) {
                root.reloadBinds();
                root.panelVisible = true;
            } else {
                root.panelVisible = false;
            }
        }
    }

    onPanelVisibleChanged: {
        if (!root.panelVisible) {
            root.binds = [];
            Qt.callLater(() => gc());
        }
    }

    Process {
        id: queryBindsProc
        command: ["python3", root.scriptPath, "list"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false;
                try {
                    const parsed = JSON.parse(text.trim() || "[]");
                    root.binds = KeybindUtils.normalizeBinds(parsed);
                } catch (e) {
                    console.warn("KeybindsCheatSheet: failed to parse binds:", e);
                    root.binds = [];
                }
            }
        }
    }

    Loader {
        active: root.panelVisible
        sourceComponent: Component {
            KeybindsWindow {
                theme: root.theme
                font: root.font
                binds: root.binds
                loading: root.loading

                onOverlayClosed: root.panelVisible = false
                onRefreshRequested: root.reloadBinds()
                onExecuteRequested: (item) => root.executeBind(item)
                onCopyRequested: (item) => root.copyBindCommand(item)
            }
        }
    }
}
