import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import "../../Settings/Components/Common"

ColumnLayout {
    id: root

    required property var theme
    required property string font
    required property string selectedPreset
    required property var detectedTools
    required property var detectedHardware
    required property string scriptPath

    signal refreshToolsRequested()

    property bool isInstalling: false
    property bool showAllTools: false
    property string installingTarget: ""
    property string installLog: ""
    property int lastExitCode: -1

    readonly property var presetToolKeys: ({
        laptop: ["awww", "wallust", "wl-copy", "wpctl", "brightnessctl", "nmcli", "bluetoothctl", "grim", "wf-recorder", "hyprsunset", "hypridle", "kitty", "nerd-font"],
        pc: ["awww", "wallust", "wl-copy", "wpctl", "nmcli", "cliphist", "grim", "wf-recorder", "swappy", "magick", "cava", "hyprsunset", "hypridle", "curl", "kitty", "nerd-font"],
        gaming: ["awww", "wallust", "wl-copy", "wpctl", "nmcli", "cliphist", "grim", "wf-recorder", "jq", "kitty", "nerd-font"],
        minimal: ["awww", "wallust", "wl-copy", "wpctl", "nmcli", "bluetoothctl", "grim", "kitty", "nerd-font"]
    })

    readonly property var toolItems: [
        { key: "awww", label: "Wallpaper (awww/swww)" },
        { key: "wallust", label: "Palette (wallust/matugen)" },
        { key: "cliphist", label: "Clipboard (cliphist)" },
        { key: "cava", label: "Audio Visualizer (cava)" },
        { key: "grim", label: "Screenshot (grim/slurp)" },
        { key: "wf-recorder", label: "Screen Recorder (wf-recorder)" },
        { key: "swappy", label: "Screenshot Annotate (swappy)" },
        { key: "magick", label: "ImageMagick (magick)" },
        { key: "kitty", label: "Terminal (kitty/alacritty/foot)" },
        { key: "wl-copy", label: "Clipboard Copy (wl-copy)" },
        { key: "brightnessctl", label: "Brightness (brightnessctl)" },
        { key: "wpctl", label: "Audio Control (wireplumber)" },
        { key: "nmcli", label: "Wi-Fi (NetworkManager)" },
        { key: "bluetoothctl", label: "Bluetooth (bluez)" },
        { key: "hypridle", label: "Idle Daemon (hypridle)" },
        { key: "hyprsunset", label: "Night Light (hyprsunset)" },
        { key: "curl", label: "Network Fetch (curl)" },
        { key: "jq", label: "JSON Helper (jq)" },
        { key: "nerd-font", label: "Icons Font (Nerd Font)" }
    ]

    readonly property var visibleToolItems: {
        if (root.showAllTools || root.selectedPreset === "custom") return root.toolItems;
        const allowed = root.presetToolKeys[root.selectedPreset] || root.presetToolKeys.laptop;
        const hasBt = Boolean(root.detectedHardware && root.detectedHardware.bluetooth);
        const hasBl = Boolean(root.detectedHardware && root.detectedHardware.backlight);
        const out = [];
        for (let i = 0; i < root.toolItems.length; i++) {
            const item = root.toolItems[i];
            let include = allowed.indexOf(item.key) !== -1;
            if (item.key === "bluetoothctl") include = hasBt;
            if (item.key === "brightnessctl") include = hasBl || root.selectedPreset === "laptop";
            if (include) out.push(item);
        }
        return out;
    }

    readonly property var missingKeys: {
        const out = [];
        for (let i = 0; i < root.visibleToolItems.length; i++) {
            const k = root.visibleToolItems[i].key;
            if (!root.detectedTools || !root.detectedTools[k]) {
                out.push(k);
            }
        }
        return out;
    }

    function appendLog(line) {
        if (root.installLog !== "") {
            root.installLog += "\n" + line;
        } else {
            root.installLog = line;
        }
        Qt.callLater(() => {
            if (termFlickable.contentHeight > termFlickable.height) {
                termFlickable.contentY = termFlickable.contentHeight - termFlickable.height;
            }
        });
    }

    function installKeys(keys, label) {
        if (root.isInstalling || !keys || keys.length === 0) return;
        root.isInstalling = true;
        root.installingTarget = label;
        root.lastExitCode = -1;
        root.installLog = "";
        installProc.command = ["python3", root.scriptPath, "install_tools"].concat(keys);
        installProc.running = true;
    }

    Process {
        id: installProc
        running: false
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: data => root.appendLog(String(data))
        }
        stderr: SplitParser {
            splitMarker: "\n"
            onRead: data => root.appendLog(String(data))
        }
        onExited: (exitCode, exitStatus) => {
            root.isInstalling = false;
            root.lastExitCode = exitCode;
            root.refreshToolsRequested();
        }
    }

    spacing: 12

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: (root.showAllTools || root.selectedPreset === "custom")
                ? "All Optional Tools"
                : ("Optional Tools (" + root.selectedPreset + ")")
            font.family: root.font
            font.pixelSize: 14
            font.bold: true
            color: root.theme.textPrimary
            Layout.fillWidth: true
        }

        ActionButton {
            visible: root.selectedPreset !== "custom"
            label: root.showAllTools ? "Preset only" : "Show all (" + root.toolItems.length + ")"
            btnHeight: 28
            onClicked: root.showAllTools = !root.showAllTools
        }

        ActionButton {
            visible: root.missingKeys.length > 0
            label: root.isInstalling ? "Installing..." : "Install All Missing (" + root.missingKeys.length + ")"
            primary: true
            btnEnabled: !root.isInstalling
            btnHeight: 28
            onClicked: root.installKeys(root.missingKeys, "all missing tools")
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 140
        radius: 10
        color: root.theme.bgSurface
        border.color: root.theme.bgBorder
        border.width: 1
        clip: true

        Flickable {
            anchors.fill: parent
            anchors.margins: 8
            clip: true
            contentWidth: width
            contentHeight: toolsListCol.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            ColumnLayout {
                id: toolsListCol
                width: parent.width
                spacing: 4

                Repeater {
                    model: root.visibleToolItems
                    delegate: RowLayout {
                        required property var modelData
                        readonly property bool installed: Boolean(root.detectedTools && root.detectedTools[modelData.key])
                        Layout.fillWidth: true
                        height: 24
                        spacing: 5

                        Text {
                            text: modelData.label + " is"
                            font.family: root.font
                            font.pixelSize: 12
                            color: installed ? root.theme.textPrimary : root.theme.textMuted
                        }

                        Text {
                            text: installed ? "installed" : "not installed"
                            font.family: root.font
                            font.pixelSize: 12
                            font.bold: installed
                            color: installed ? root.theme.accentPrimary : root.theme.textMuted
                        }

                        Item { Layout.fillWidth: true }

                        ActionButton {
                            visible: !installed
                            label: "Install"
                            primary: true
                            btnEnabled: !root.isInstalling
                            btnHeight: 24
                            onClicked: root.installKeys([modelData.key], modelData.label)
                        }
                    }
                }
            }
        }
    }

    // Live terminal output when installing optional tools
    Rectangle {
        visible: root.isInstalling || root.installLog !== ""
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 110
        radius: 10
        color: root.theme.bgBase
        border.color: root.isInstalling
            ? root.theme.accentPrimary
            : (root.lastExitCode === 0 ? root.theme.accentGreen : root.theme.bgBorder)
        border.width: 1
        clip: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: root.isInstalling
                        ? ("Installing " + root.installingTarget + "...")
                        : (root.lastExitCode === 0 ? "Installation complete" : "Installation finished (exit " + root.lastExitCode + ")")
                    font.family: root.font
                    font.pixelSize: 11
                    font.bold: true
                    color: root.isInstalling
                        ? root.theme.accentPrimary
                        : (root.lastExitCode === 0 ? root.theme.accentGreen : root.theme.accentRed)
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                MiniIconButton {
                    visible: !root.isInstalling
                    iconText: "󰅖"
                    onClicked: {
                        root.installLog = "";
                        root.lastExitCode = -1;
                    }
                }
            }

            Flickable {
                id: termFlickable
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: width
                contentHeight: termLogText.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                TextEdit {
                    id: termLogText
                    width: termFlickable.width
                    readOnly: true
                    selectByMouse: true
                    wrapMode: TextEdit.WrapAnywhere
                    text: root.installLog
                    font.family: (root.theme && root.theme.monoFont) ? root.theme.monoFont : "JetBrainsMono Nerd Font"
                    font.pixelSize: 10
                    color: root.theme.textPrimary
                }
            }
        }
    }

    Rectangle {
        visible: !root.isInstalling && root.installLog === ""
        Layout.fillWidth: true
        implicitHeight: readyInfoCol.implicitHeight + 24
        radius: 10
        color: root.theme.bgSurface
        border.color: root.theme.bgBorder
        border.width: 1

        ColumnLayout {
            id: readyInfoCol
            anchors.fill: parent
            anchors.margins: 12
            spacing: 4

            Text {
                text: "You're ready to go"
                font.family: root.font
                font.pixelSize: 13
                font.bold: true
                color: root.theme.textPrimary
            }

            Text {
                text: "You can reopen this wizard anytime with `qs ipc call setup open`, or fine-tune everything in Settings (`SUPER + I`)."
                font.family: root.font
                font.pixelSize: 11
                color: root.theme.textMuted
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }
    }

    Item {
        visible: !root.isInstalling && root.installLog === ""
        Layout.fillHeight: true
    }
}
