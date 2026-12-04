pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Shared backlight brightness singleton (single sysfs FileView + single brightnessctl runner).
Singleton {
    id: root

    property real value: 0.0        // 0.0 .. 1.0
    property int percent: 100       // 0 .. 100
    property real maxBrightness: 1
    property bool hasBacklight: false
    property bool ready: false

    signal brightnessUpdated(real value, int percent)

    function _applyRaw(rawVal) {
        if (isNaN(rawVal) || root.maxBrightness <= 0) return;
        const nextVal = Math.max(0.0, Math.min(1.0, rawVal / root.maxBrightness));
        const nextPct = Math.max(0, Math.min(100, Math.round(nextVal * 100)));
        const changed = Math.abs(nextVal - root.value) > 0.001 || nextPct !== root.percent;
        root.value = nextVal;
        root.percent = nextPct;
        if (root.ready && changed) {
            root.brightnessUpdated(nextVal, nextPct);
        }
        root.ready = true;
    }

    function refresh() {
        if (backlightFile.path !== "") {
            backlightFile.reload();
        }
    }

    function setPercent(pct) {
        const clamped = Math.max(1, Math.min(100, Math.round(pct)));
        root.percent = clamped;
        root.value = clamped / 100.0;
        const cmd = root.hasBacklight
            ? ["brightnessctl", "-c", "backlight", "set", clamped + "%"]
            : ["brightnessctl", "set", clamped + "%"];
        Quickshell.execDetached(cmd);
    }

    function setNormalized(val) {
        const clamped = Math.max(0.01, Math.min(1.0, Number(val) || 0.01));
        setPercent(Math.round(clamped * 100));
    }

    FileView {
        id: backlightFile
        path: ""
        watchChanges: true
        onFileChanged: reload()
        onTextChanged: {
            const raw = parseInt(text().trim());
            if (!isNaN(raw)) root._applyRaw(raw);
        }
    }

    Process {
        id: discoveryProc
        command: [
            "sh", "-c",
            "p=$(ls -d /sys/class/backlight/*/brightness 2>/dev/null | head -1); " +
            "[ -n \"$p\" ] && echo \"$p\" && cat \"${p%brightness}max_brightness\""
        ]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                if (lines.length >= 2) {
                    const max = parseInt(lines[1]);
                    if (!isNaN(max) && max > 0) root.maxBrightness = max;
                    root.hasBacklight = true;
                    backlightFile.path = lines[0].trim();
                    backlightFile.reload();
                } else {
                    root.hasBacklight = false;
                    root.ready = true;
                }
            }
        }
    }
}
