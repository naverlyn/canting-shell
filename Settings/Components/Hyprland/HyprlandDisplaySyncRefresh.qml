import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"
import ".."

ColumnLayout {
    id: miscTabRoot
    required property var root
    visible: root.currentSubTab === 4
    Layout.fillWidth: true
    spacing: 16

    property bool luaMode: false
    property string miscLuaText: ""
    property string savedLuaText: ""
    property bool isSavingLua: false
    readonly property bool isDirty: miscLuaText !== savedLuaText
    readonly property string miscLuaPath: (Quickshell.env("HOME") || "") + "/.config/hypr/Configs/Misc.lua"

    readonly property var builtinKeys: ({
        "misc.vrr": true,
        "misc.vfr": true,
        "misc.mouse_move_enables_dpms": true,
        "misc.middle_click_paste": true,
        "misc.disable_hyprland_logo": true,
        "misc.disable_splash_rendering": true
    })

    function formatKeyTitle(k) {
        return String(k || "")
            .split("_")
            .filter(Boolean)
            .map(w => w.charAt(0).toUpperCase() + w.slice(1))
            .join(" ");
    }

    readonly property var customLuaEntries: {
        const txt = miscTabRoot.miscLuaText || "";
        const out = [];
        if (!txt) return out;
        const lines = txt.split("\n");
        const stack = [];
        for (let i = 0; i < lines.length; i++) {
            const raw = lines[i].replace(/--.*$/, "").trim();
            if (!raw) continue;
            // Track section open: e.g. `cursor = {` or `misc = {`
            const secMatch = raw.match(/^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{(.*)$/);
            if (secMatch) {
                const secName = secMatch[1];
                const rest = secMatch[2] || "";
                if (rest.indexOf("}") === -1) {
                    stack.push(secName);
                }
                continue;
            }
            if (raw.startsWith("}")) {
                if (stack.length > 0) stack.pop();
                continue;
            }
            if (stack.length === 0) continue;
            const kv = raw.match(/^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([^,]+),?$/);
            if (!kv) continue;
            const section = stack.join(".");
            const key = kv[1];
            const valStr = kv[2].trim();
            const fullKey = section + "." + key;
            if (miscTabRoot.builtinKeys[fullKey]) continue;
            const isBool = (valStr === "true" || valStr === "false");
            out.push({
                section: section,
                key: key,
                fullKey: fullKey,
                title: miscTabRoot.formatKeyTitle(key),
                isBool: isBool,
                boolVal: valStr === "true",
                rawVal: valStr.replace(/^["']|["']$/g, "")
            });
        }
        return out;
    }

    Timer {
        id: refreshMiscLuaTimer
        interval: 220
        repeat: false
        onTriggered: miscTabRoot.loadMiscLua()
    }

    Component.onCompleted: loadMiscLua()

    Process {
        id: loadMiscLuaProc
        command: ["sh", "-c", "cat \"$1\" 2>/dev/null || true", "--", miscTabRoot.miscLuaPath]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                miscTabRoot.miscLuaText = text;
                miscTabRoot.savedLuaText = text;
            }
        }
    }

    Process {
        id: saveMiscLuaProc
        running: false
        onExited: (exitCode) => {
            miscTabRoot.isSavingLua = false;
            if (exitCode === 0) {
                miscTabRoot.savedLuaText = miscTabRoot.miscLuaText;
                if (typeof miscTabRoot.root.reloadHyprConfig === "function") {
                    miscTabRoot.root.reloadHyprConfig();
                }
                if (typeof miscTabRoot.root.showToast === "function") {
                    miscTabRoot.root.showToast("Saved Misc.lua and reloaded Hyprland");
                }
            } else if (typeof miscTabRoot.root.showToast === "function") {
                miscTabRoot.root.showToast("Failed to save Misc.lua", true);
            }
        }
    }

    function loadMiscLua() {
        if (!loadMiscLuaProc.running) {
            loadMiscLuaProc.command = ["sh", "-c", "cat \"$1\" 2>/dev/null || true", "--", miscTabRoot.miscLuaPath];
            loadMiscLuaProc.running = true;
        }
    }

    function saveMiscLua() {
        if (saveMiscLuaProc.running) return;
        miscTabRoot.isSavingLua = true;
        saveMiscLuaProc.command = [
            "python3", "-c",
            "import os, sys, subprocess; p = sys.argv[1]; os.makedirs(os.path.dirname(p), exist_ok=True); tmp = p + '.tmp'; open(tmp, 'w', encoding='utf-8').write(sys.argv[2]); os.replace(tmp, p); subprocess.run(['hyprctl', 'reload'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)",
            miscTabRoot.miscLuaPath,
            miscTabRoot.miscLuaText
        ];
        saveMiscLuaProc.running = true;
    }

    // Header bar with [ Form | Lua ] mode switcher
    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 8

        Text {
            text: miscTabRoot.luaMode ? "Misc.lua Editor" : "Display Sync & Refresh"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            font.letterSpacing: Style.letterSpacing
            font.hintingPreference: Style.fontHintingEnum
            antialiasing: Style.fontAntialiasing
            renderType: Style.fontRenderTypeEnum
            color: Style.theme.textSecondary
            Layout.minimumWidth: implicitWidth
            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
        }

        Item { Layout.fillWidth: true }

        Rectangle {
            id: miscModeTrack
            readonly property int activeIdx: miscTabRoot.luaMode ? 1 : 0
            implicitWidth: 124
            height: 28
            radius: 8
            color: root.theme.bgBase
            border.color: root.theme.bgBorder
            border.width: 1

            Rectangle {
                y: 3
                height: parent.height - 6
                width: (parent.width - 6 - 3) / 2
                x: 3 + miscModeTrack.activeIdx * (width + 3)
                radius: 6
                color: root.theme.bgSelected
                border.color: root.theme.accentPrimary
                border.width: 1
                Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 3
                spacing: 3

                Repeater {
                    model: [
                        { label: "Form", lua: false },
                        { label: "Lua",  lua: true }
                    ]
                    delegate: Rectangle {
                        id: modeBtn
                        required property var modelData
                        readonly property bool isSel: miscTabRoot.luaMode === modelData.lua
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 6
                        color: !isSel && modeHov.hovered ? root.theme.bgHover : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }

                        HoverHandler { id: modeHov }

                        Text {
                            anchors.centerIn: parent
                            text: modeBtn.modelData.label
                            font.family: root.font
                            font.pixelSize: Style.px(10)
                            font.bold: modeBtn.isSel
                            color: modeBtn.isSel ? root.theme.accentPrimary : root.theme.textSecondary
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (modeBtn.modelData.lua && !miscTabRoot.luaMode) {
                                    miscTabRoot.luaMode = true;
                                    miscTabRoot.loadMiscLua();
                                } else if (!modeBtn.modelData.lua && miscTabRoot.luaMode) {
                                    miscTabRoot.luaMode = false;
                                    if (typeof miscTabRoot.root.reloadHyprConfig === "function") {
                                        miscTabRoot.root.reloadHyprConfig();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Strict Misc.lua Editor View
    Rectangle {
        visible: miscTabRoot.luaMode
        Layout.fillWidth: true
        implicitHeight: luaEditorCol.implicitHeight + 24
        radius: 12
        color: Style.theme.bgSurface
        border.color: Style.theme.bgBorder
        border.width: 1

        ColumnLayout {
            id: luaEditorCol
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 12
            }
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 280
                radius: 8
                color: root.theme.bgBase
                border.color: miscLuaArea.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: miscLuaArea.activeFocus ? 2 : 1
                clip: true

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true

                    TextArea {
                        id: miscLuaArea
                        text: miscTabRoot.miscLuaText
                        font.family: Style.monoFont
                        font.pixelSize: Style.px(12)
                        color: root.theme.textPrimary
                        selectionColor: root.theme.bgSelected
                        selectedTextColor: root.theme.textPrimary
                        wrapMode: TextEdit.NoWrap
                        background: null
                        onTextChanged: if (text !== miscTabRoot.miscLuaText) miscTabRoot.miscLuaText = text
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Target: ~/.config/hypr/Configs/Misc.lua (reloads Hyprland on save)"
                    font.family: root.font
                    font.pixelSize: Style.px(10)
                    color: root.theme.textMuted
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                ActionButton {
                    label: "Reload"
                    btnHeight: 28
                    onClicked: miscTabRoot.loadMiscLua()
                }

                ActionButton {
                    label: miscTabRoot.isSavingLua ? "Saving…" : "Save & Apply"
                    btnEnabled: miscTabRoot.isDirty && !miscTabRoot.isSavingLua
                    btnHeight: 28
                    onClicked: miscTabRoot.saveMiscLua()
                }
            }
        }
    }

    // Form View
    ColumnLayout {
        visible: !miscTabRoot.luaMode
        Layout.fillWidth: true
        spacing: 16

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: innerCol1.implicitHeight + 8 * 2
            radius: 12
            color: Style.theme.bgSurface
            border.color: Style.theme.bgBorder
            border.width: 1

            ColumnLayout {
                id: innerCol1
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 0

                Item {
                    id: vrrRow
                    Layout.fillWidth: true
                    height: 44

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12

                        Text {
                            text: "Variable Refresh Rate (VRR)"
                            font.family: Style.font
                            font.pixelSize: Style.px(13)
                            font.bold: Style.boldHeadings
                            font.letterSpacing: Style.letterSpacing
                            font.hintingPreference: Style.fontHintingEnum
                            antialiasing: Style.fontAntialiasing
                            renderType: Style.fontRenderTypeEnum
                            color: Style.theme.textPrimary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        AppDropdown {
                            theme: root.theme
                            font: root.font
                            Layout.preferredWidth: 380
                            implicitWidth: 380
                            menuWidth: 380
                            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                            options: [
                                { desktop: "0", name: "Off",        desc: "" },
                                { desktop: "1", name: "Always On",  desc: "" },
                                { desktop: "2", name: "Fullscreen", desc: "" }
                            ]
                            currentValue: String(Number(root.miscVrr) || 0)
                            onSelected: (val) => {
                                const n = Number(val) || 0;
                                root.miscVrr = n;
                                root.setHyprVar("misc", "vrr", n);
                            }
                        }
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0 }

                SettingToggleRow {
                    announce: true
                    title: "Mouse Movement Wakes Monitors"
                    checked: root.miscMouseMoveDpms
                    onToggled: (val) => {
                        root.miscMouseMoveDpms = val;
                        root.setHyprVar("misc", "mouse_move_enables_dpms", val);
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                Layout.rightMargin: 4
                spacing: 8
                Text {
                    text: "Interaction & System Branding"
                    font.family: Style.font
                    font.pixelSize: Style.px(13)
                    font.bold: Style.boldHeadings
                    font.letterSpacing: Style.letterSpacing
                    font.hintingPreference: Style.fontHintingEnum
                    antialiasing: Style.fontAntialiasing
                    renderType: Style.fontRenderTypeEnum
                    color: Style.theme.textSecondary
                    Layout.minimumWidth: implicitWidth
                    Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                }
                Item { Layout.fillWidth: true }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: innerCol2.implicitHeight + 8 * 2
                radius: 12
                color: Style.theme.bgSurface
                border.color: Style.theme.bgBorder
                border.width: 1

                ColumnLayout {
                    id: innerCol2
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 8
                    }
                    spacing: 0
                    SettingToggleRow {
                        announce: true
                        title: "Middle-Click Paste"
                        checked: root.miscMiddleClickPaste
                        onToggled: (val) => {
                            root.miscMiddleClickPaste = val;
                            root.setHyprVar("misc", "middle_click_paste", val);
                        }
                    }

                    RowDivider { sideMargin: 0; alpha: 1.0 }

                    SettingToggleRow {
                        announce: true
                        title: "Hide Hyprland Boot Logo"
                        checked: root.miscDisableLogo
                        onToggled: (val) => {
                            root.miscDisableLogo = val;
                            root.setHyprVar("misc", "disable_hyprland_logo", val);
                        }
                    }

                    RowDivider { sideMargin: 0; alpha: 1.0 }

                    SettingToggleRow {
                        announce: true
                        title: "Hide Splash Rendering"
                        checked: root.miscDisableSplash
                        onToggled: (val) => {
                            root.miscDisableSplash = val;
                            root.setHyprVar("misc", "disable_splash_rendering", val);
                        }
                    }
                }
            }
        }

        // Dynamic section showing any additional keys defined in Misc.lua
        ColumnLayout {
            visible: miscTabRoot.customLuaEntries.length > 0
            Layout.fillWidth: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                Layout.rightMargin: 4
                spacing: 8

                Text {
                    text: "Additional Misc.lua Keys"
                    font.family: Style.font
                    font.pixelSize: Style.px(13)
                    font.bold: Style.boldHeadings
                    font.letterSpacing: Style.letterSpacing
                    font.hintingPreference: Style.fontHintingEnum
                    antialiasing: Style.fontAntialiasing
                    renderType: Style.fontRenderTypeEnum
                    color: Style.theme.textSecondary
                    Layout.minimumWidth: implicitWidth
                    Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: customLuaCol.implicitHeight + 8 * 2
                radius: 12
                color: Style.theme.bgSurface
                border.color: Style.theme.bgBorder
                border.width: 1

                ColumnLayout {
                    id: customLuaCol
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 8
                    }
                    spacing: 0

                    Repeater {
                        model: miscTabRoot.customLuaEntries
                        delegate: ColumnLayout {
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true
                            spacing: 0

                            RowDivider {
                                visible: index > 0
                                sideMargin: 0
                                alpha: 1.0
                            }

                            SettingToggleRow {
                                visible: modelData.isBool
                                announce: true
                                title: modelData.title
                                desc: modelData.fullKey
                                checked: modelData.boolVal
                                onToggled: (val) => {
                                    root.setHyprVar(modelData.section, modelData.key, val);
                                    refreshMiscLuaTimer.restart();
                                }
                            }

                            Item {
                                visible: !modelData.isBool
                                Layout.fillWidth: true
                                height: 52

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 12

                                    ColumnLayout {
                                        spacing: 2
                                        Layout.fillWidth: true

                                        Text {
                                            text: modelData.title
                                            font.family: Style.font
                                            font.pixelSize: Style.px(13)
                                            font.bold: Style.boldHeadings
                                            font.letterSpacing: Style.letterSpacing
                                            font.hintingPreference: Style.fontHintingEnum
                                            antialiasing: Style.fontAntialiasing
                                            renderType: Style.fontRenderTypeEnum
                                            color: Style.theme.textPrimary
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            text: modelData.fullKey
                                            font.family: Style.font
                                            font.pixelSize: Style.px(11)
                                            color: Style.theme.textSecondary
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }

                                    Rectangle {
                                        implicitWidth: rawValTxt.implicitWidth + 16
                                        height: 26
                                        radius: 6
                                        color: rawValHov.hovered ? root.theme.bgHover : root.theme.bgBase
                                        border.color: root.theme.bgBorder
                                        border.width: 1
                                        Behavior on color { ColorAnimation { duration: 120 } }

                                        HoverHandler { id: rawValHov }

                                        Text {
                                            id: rawValTxt
                                            anchors.centerIn: parent
                                            text: modelData.rawVal
                                            font.family: Style.monoFont
                                            font.pixelSize: Style.px(11)
                                            color: root.theme.accentPrimary
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                miscTabRoot.luaMode = true;
                                                miscTabRoot.loadMiscLua();
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
