pragma Singleton

import Quickshell
import QtQuick
import "../utils"

Singleton {
    id: root

    property string saveDirectory: "~/Pictures/Screenshots"
    property string filenamePrefix: "Screenshot"
    property bool copyToClipboard: true
    property bool playShutterSound: true
    property int defaultDelaySeconds: 0
    property bool autoAnnotate: false
    property string annotator: "swappy"

    property string recordingDirectory: "~/Videos/Recordings"
    property int recordingFps: 60
    property bool recordingAudio: true
    property string recorderTool: "wf-recorder"

    function save() {
        store.scheduleSave();
    }

    function resetDefaults() {
        saveDirectory = "~/Pictures/Screenshots";
        filenamePrefix = "Screenshot";
        copyToClipboard = true;
        playShutterSound = true;
        defaultDelaySeconds = 0;
        autoAnnotate = false;
        annotator = "swappy";
        recordingDirectory = "~/Videos/Recordings";
        recordingFps = 60;
        recordingAudio = true;
        recorderTool = "wf-recorder";
        save();
    }

    JsonConfigStore {
        id: store
        path: (Quickshell.env("HOME") || "") + "/.config/quickshell/screenshot_config.json"
        serializeFn: function() {
            return {
                saveDirectory: root.saveDirectory,
                filenamePrefix: root.filenamePrefix,
                copyToClipboard: root.copyToClipboard,
                playShutterSound: root.playShutterSound,
                defaultDelaySeconds: root.defaultDelaySeconds,
                autoAnnotate: root.autoAnnotate,
                annotator: root.annotator,
                recordingDirectory: root.recordingDirectory,
                recordingFps: root.recordingFps,
                recordingAudio: root.recordingAudio,
                recorderTool: root.recorderTool
            };
        }
        onConfigLoaded: (d) => {
            if (!d) return;
            if (typeof d.saveDirectory === "string" && d.saveDirectory.trim() !== "") root.saveDirectory = d.saveDirectory;
            if (typeof d.filenamePrefix === "string" && d.filenamePrefix.trim() !== "") root.filenamePrefix = d.filenamePrefix;
            if (typeof d.copyToClipboard === "boolean") root.copyToClipboard = d.copyToClipboard;
            if (typeof d.playShutterSound === "boolean") root.playShutterSound = d.playShutterSound;
            if (typeof d.defaultDelaySeconds === "number") root.defaultDelaySeconds = d.defaultDelaySeconds;
            if (typeof d.autoAnnotate === "boolean") root.autoAnnotate = d.autoAnnotate;
            if (typeof d.annotator === "string" && d.annotator !== "") root.annotator = d.annotator;
            if (typeof d.recordingDirectory === "string" && d.recordingDirectory.trim() !== "") root.recordingDirectory = d.recordingDirectory;
            if (typeof d.recordingFps === "number") root.recordingFps = d.recordingFps;
            if (typeof d.recordingAudio === "boolean") root.recordingAudio = d.recordingAudio;
            if (typeof d.recorderTool === "string" && d.recorderTool !== "") root.recorderTool = d.recorderTool;
        }
    }
}
