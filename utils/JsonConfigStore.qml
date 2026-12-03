import Quickshell
import Quickshell.Io
import QtQuick

// Reusable debounced atomic JSON config store (FileView + echo guard + os.replace write).
Scope {
    id: store

    required property string path
    property var serializeFn: null      // () => Object
    property int debounceMs: 150
    property bool loaded: false

    signal configLoaded(var parsed)
    signal saved()

    property string _lastSavedJson: ""
    property bool _savePending: false

    function scheduleSave() {
        if (!store.loaded) return;
        saveDebounce.restart();
    }

    function flushSave() {
        if (!store.loaded || typeof store.serializeFn !== "function") return;
        if (saveProc.running) {
            store._savePending = true;
            return;
        }
        store._savePending = false;
        const jsonStr = JSON.stringify(store.serializeFn(), null, 2);
        store._lastSavedJson = jsonStr;
        saveProc.command = [
            "python3", "-c",
            "import os, sys; p = sys.argv[1]; tmp = p + '.tmp'; open(tmp, 'w').write(sys.argv[2] + '\\n'); os.replace(tmp, p)",
            store.path,
            jsonStr
        ];
        saveProc.running = true;
    }

    function _handleRaw(raw) {
        if (!raw || raw.trim().length === 0) {
            store.loaded = true;
            return;
        }
        if (store._lastSavedJson !== "" && raw.trim() === store._lastSavedJson.trim()) {
            store.loaded = true;
            return;
        }
        try {
            const parsed = JSON.parse(raw);
            store.configLoaded(parsed);
        } catch (e) {
            console.error("JsonConfigStore: failed to parse", store.path, e);
        } finally {
            store.loaded = true;
        }
    }

    Timer {
        id: saveDebounce
        interval: store.debounceMs
        repeat: false
        onTriggered: store.flushSave()
    }

    FileView {
        id: configFile
        path: store.path
        watchChanges: true
        onFileChanged: configFile.reload()
        onTextChanged: store._handleRaw(configFile.text())
    }

    Process {
        id: saveProc
        running: false
        onExited: {
            store.saved();
            if (store._savePending) {
                store._savePending = false;
                store.flushSave();
            }
        }
    }

    Component.onCompleted: {
        store._handleRaw(configFile.text());
    }
}
