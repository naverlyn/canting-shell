pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "AppFrecencyUtils.js" as AppFrecencyUtils

// Shared app launch usage / frecency store (single FileView + debounced atomic write).
Singleton {
    id: root

    readonly property string cachePath: (Quickshell.env("HOME") || "/tmp") + "/.cache/qs_app_usage.json"
    property var appUsage: ({})
    property string _lastSavedJson: ""
    property bool _savePending: false

    function load() {
        usageFile.reload();
    }

    function clear() {
        root.appUsage = ({});
        root._scheduleSave();
    }

    function getAppKey(entry) {
        return AppFrecencyUtils.getAppKey(entry);
    }

    function getFrecencyScore(entry, usageMap) {
        return AppFrecencyUtils.getFrecencyScore(entry, usageMap !== undefined ? usageMap : root.appUsage);
    }

    function recordAppLaunch(entry) {
        const key = AppFrecencyUtils.getAppKey(entry);
        if (!key) return;
        const next = Object.assign({}, root.appUsage);
        const prev = next[key] || { count: 0, lastUsed: 0 };
        next[key] = {
            count: (prev.count || 0) + 1,
            lastUsed: Date.now()
        };
        root.appUsage = next;
        root._scheduleSave();
    }

    function _scheduleSave() {
        saveDebounce.restart();
    }

    function _flushSave() {
        if (saveProc.running) {
            root._savePending = true;
            return;
        }
        root._savePending = false;
        const payload = JSON.stringify(root.appUsage);
        root._lastSavedJson = payload;
        saveProc.command = [
            "python3", "-c",
            "import os, sys; p = sys.argv[1]; os.makedirs(os.path.dirname(p), exist_ok=True); tmp = p + '.tmp'; open(tmp, 'w').write(sys.argv[2]); os.replace(tmp, p)",
            root.cachePath,
            payload
        ];
        saveProc.running = true;
    }

    function _parseText(raw) {
        const trimmed = (raw || "").trim();
        if (!trimmed) {
            root.appUsage = ({});
            return;
        }
        if (trimmed === root._lastSavedJson) return;
        try {
            const parsed = JSON.parse(trimmed);
            if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
                root.appUsage = parsed;
            }
        } catch (e) {
            // Keep previous valid map on partial/corrupt read
        }
    }

    Timer {
        id: saveDebounce
        interval: 150
        repeat: false
        onTriggered: root._flushSave()
    }

    FileView {
        id: usageFile
        path: root.cachePath
        watchChanges: true
        onLoaded: root._parseText(usageFile.text())
        onFileChanged: usageFile.reload()
    }

    Process {
        id: saveProc
        running: false
        onExited: {
            if (root._savePending) {
                root._savePending = false;
                root._flushSave();
            }
        }
    }
}
