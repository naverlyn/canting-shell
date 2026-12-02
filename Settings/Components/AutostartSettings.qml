/*
 * AutostartSettings.qml
 *
 * Hyprland Autostart & Environment Variables Manager for Quickshell Settings.
 * Connects directly to:
 *   - ~/.config/hypr/Configs/AutoStart.lua (system hl.exec_cmd entries & local envs)
 *   - ~/.config/hypr/custom_autostart.lua (user-added apps & custom commands)
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "./Autostart"
import "./Common"

Item {
    id: root

    property var theme
    property string font: "Lato Nerd Font"

    /* Sub-tabs: 0: Startup Commands, 1: Environment Variables */
    property int currentSubTab: 0

    /* Loading state & data arrays */
    property bool isLoading: true
    property var hyprCommands: []
    property var envsList: []

    /* Search states */
    property string cmdSearchQuery: ""
    property string envSearchQuery: ""

    /* Modals state */
    property bool addAppModalOpen: false
    property bool addCmdModalOpen: false
    property bool envModalOpen: false
    property string addAppQuery: ""
    property string editingCmdId: ""
    property bool editingCmdIsSystem: false
    property string newCmdName: ""
    property string newCmdExec: ""
    property string editingEnvOldKey: ""
    property string envKeyInput: ""
    property string envValueInput: ""

    property string pendingToastMsg: ""

    function showToast(msg, isWarn) {
        Style.notify(msg, isWarn);
    }

    readonly property string scriptPath: Qt.resolvedUrl("../scripts/manage_autostart.py").toString().replace(/^file:\/\//, "")

    /* Process runner for fetching autostart state */
    Process {
        id: listProc
        command: ["python3", root.scriptPath, "list"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                root.isLoading = false;
                try {
                    const data = JSON.parse(text);
                    if (data.success) {
                        root.hyprCommands = data.hypr_commands || [];
                        root.envsList = data.envs || [];
                    }
                } catch(e) {
                    console.error("Failed to parse autostart list:", e);
                }
            }
        }
    }

    function reload() {
        if (!listProc.running) {
            listProc.running = true;
        }
    }

    Component.onCompleted: {
        root.reload();
    }

    /* Process runner for mutations */
    Process {
        id: actionProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                let handled = false;
                try {
                    const res = JSON.parse(text);
                    handled = true;
                    if (res.success) {
                        root.showToast(root.pendingToastMsg || res.message || "Saved", false);
                    } else {
                        root.showToast(res.error || "Action failed", true);
                    }
                } catch(e) {
                    // Fallback if stdout wasn't JSON
                }
                if (!handled && root.pendingToastMsg) {
                    root.showToast(root.pendingToastMsg, false);
                }
                root.pendingToastMsg = "";
                root.reload();
            }
        }
    }

    function runAction(args, successMsg) {
        if (actionProc.running) return;
        root.pendingToastMsg = successMsg || "";
        actionProc.command = ["python3", root.scriptPath].concat(args);
        actionProc.running = true;
    }

    function toggleHyprCommand(cmdId, enabled, name) {
        runAction(
            ["toggle_hypr_cmd", cmdId, enabled ? "true" : "false"],
            (enabled ? "Enabled " : "Disabled ") + name
        );
    }

    function addApp(name, execCmd, icon) {
        if (!execCmd || !execCmd.trim()) {
            root.showToast("Application has no executable command", true);
            return;
        }
        root.addAppModalOpen = false;
        runAction(
            ["add_hypr_cmd", name.trim(), execCmd.trim(), icon || ""],
            "Added '" + name.trim() + "' to Hyprland autostart"
        );
    }

    function openAddCmdModal() {
        root.editingCmdId = "";
        root.editingCmdIsSystem = false;
        root.newCmdName = "";
        root.newCmdExec = "";
        root.addCmdModalOpen = true;
    }

    function openEditCmdModal(item) {
        if (!item) return;
        root.editingCmdId = item.id || "";
        root.editingCmdIsSystem = Boolean(item.is_system);
        root.newCmdName = item.name || "";
        root.newCmdExec = item.cmd || "";
        root.addCmdModalOpen = true;
    }

    function saveCommand(name, execCmd, editingId) {
        const cleanName = (name || "").trim();
        const cleanExec = (execCmd || "").trim();
        if (!cleanExec || (!editingId && !cleanName)) return;
        root.addCmdModalOpen = false;
        root.editingCmdId = "";
        root.editingCmdIsSystem = false;
        root.newCmdName = "";
        root.newCmdExec = "";
        if (editingId) {
            runAction(
                ["edit_hypr_cmd", editingId, cleanName, cleanExec],
                "Updated startup command '" + (cleanName || cleanExec) + "'"
            );
        } else {
            runAction(
                ["add_hypr_cmd", cleanName, cleanExec],
                "Added startup command '" + cleanName + "'"
            );
        }
    }

    function deleteCustomCommand(cmdId, name) {
        runAction(
            ["delete_hypr_cmd", cmdId],
            "Deleted startup command '" + name + "'"
        );
    }

    function testRun(execCmd) {
        runAction(
            ["test_run", execCmd],
            "Testing '" + execCmd + "' in background..."
        );
    }

    function openAddEnvModal() {
        root.editingEnvOldKey = "";
        root.envKeyInput = "";
        root.envValueInput = "";
        root.envModalOpen = true;
    }

    function openEditEnvModal(key, value) {
        root.editingEnvOldKey = key;
        root.envKeyInput = key;
        root.envValueInput = value;
        root.envModalOpen = true;
    }

    function saveEnvVar(key, value, oldKey) {
        if (!key.trim()) return;
        root.envModalOpen = false;
        runAction(
            ["set_env", key.trim(), value, oldKey || ""],
            "Saved environment variable " + key.trim()
        );
    }

    function deleteEnvVar(key) {
        runAction(
            ["delete_env", key],
            "Removed environment variable " + key
        );
    }

    /* Filtered lists */
    readonly property var filteredCommands: {
        const q = root.cmdSearchQuery.toLowerCase().trim();
        return (root.hyprCommands || []).filter(c => {
            if (!q) return true;
            return (c.name || "").toLowerCase().includes(q) ||
                   (c.cmd || "").toLowerCase().includes(q) ||
                   (c.file || "").toLowerCase().includes(q);
        });
    }

    readonly property var filteredEnvs: {
        const q = root.envSearchQuery.toLowerCase().trim();
        return (root.envsList || []).filter(e => {
            if (!q) return true;
            return (e.key || "").toLowerCase().includes(q) ||
                   (e.value || "").toLowerCase().includes(q);
        });
    }

    // Installed system applications list for the "+ Add App" modal
    readonly property var allInstalledApps: {
        try {
            const list = [...DesktopEntries.applications.values];
            return list.sort((a, b) => (a.name || "").localeCompare(b.name || ""));
        } catch(e) {
            return [];
        }
    }

    readonly property var filteredAvailableApps: {
        const q = root.addAppQuery.toLowerCase().trim();
        return (root.allInstalledApps || []).filter(app => {
            if (!q) return true;
            return (app.name || "").toLowerCase().includes(q) ||
                   (app.genericName || "").toLowerCase().includes(q) ||
                   (app.comment || "").toLowerCase().includes(q);
        });
    }

    // Main UI Layout
    SettingsScrollPage {
        id: mainScroll
        showScrollBar: false
        contentSpacing: 16
        bottomPadding: 8

            // Header Section
            Text {
                text: "Hyprland Autostart & Environment"
                font.family: Style.font
                font.pixelSize: Style.px(20)
                font.bold: Style.boldHeadings
                color: Style.theme.textPrimary
                Layout.fillWidth: true
            }

            /* Sub-Tab Switch Transition Animation */
            ParallelAnimation {
                id: subTabContentAnim
                NumberAnimation {
                    target: subTabContentContainer
                    property: "opacity"
                    from: 0.35
                    to: 1.0
                    duration: 200
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: subTabContentTranslate
                    property: "y"
                    from: 8
                    to: 0
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            /* Sub-Tab Navigation Bar */
            SubTabBar {
                currentIndex: root.currentSubTab
                tabs: [
                    { idx: 0, label: "Startup Commands (" + root.hyprCommands.length + ")", icon: "" },
                    { idx: 1, label: "Environment Variables (" + root.envsList.length + ")", icon: "󰒲" }
                ]
                onTabSelected: (idx) => {
                    root.currentSubTab = idx;
                    subTabContentAnim.restart();
                }
            }

            /* Sub-Tab Dynamic Animated Container */
            ColumnLayout {
                id: subTabContentContainer
                Layout.fillWidth: true
                spacing: 16
                transform: Translate { id: subTabContentTranslate; y: 0 }

                AutostartCommandsTab { root: root }
                AutostartEnvTab { root: root }
            }
    }

    AutostartAddAppModal { root: root }
    AutostartAddCmdModal { root: root }
    AutostartEnvModal { root: root }
}
