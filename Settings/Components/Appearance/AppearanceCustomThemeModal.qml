import QtQuick
import QtQuick.Layouts
import "../Common"

SettingsModal {
    id: themeModal
    required property var root
    modalWidth: 480

    property string editingOriginalName: ""
    property string themeName: "My Theme"
    property string activeRole: "accentPrimary"

    property string cBgBase: "#1a1b26"
    property string cBgSurface: "#24283b"
    property string cTextPrimary: "#c0caf5"
    property string cAccentPrimary: "#7aa2f7"
    property string cAccentCyan: "#7dcfff"
    property string cAccentGreen: "#9ece6a"
    property string cAccentOrange: "#ff9e64"
    property string cAccentRed: "#f7768e"

    readonly property var roleDefs: [
        { key: "bgBase",        label: "Background" },
        { key: "bgSurface",     label: "Surface" },
        { key: "textPrimary",   label: "Text" },
        { key: "accentPrimary", label: "Primary" },
        { key: "accentCyan",    label: "Cyan" },
        { key: "accentGreen",   label: "Green" },
        { key: "accentOrange",  label: "Orange" },
        { key: "accentRed",     label: "Red" }
    ]

    function _hexFromColor(c, fallback) {
        if (!c) return fallback;
        const s = String(c).trim();
        if (/^#[0-9a-fA-F]{6}$/.test(s)) return s.toLowerCase();
        const col = Qt.color(s);
        function b(v) { const n = Math.max(0, Math.min(255, Math.round(v * 255))); return (n < 16 ? "0" : "") + n.toString(16); }
        return "#" + b(col.r) + b(col.g) + b(col.b);
    }

    function _mixHex(hexA, hexB, t) {
        const a = Qt.color(hexA);
        const b = Qt.color(hexB);
        function byteHex(v) { const n = Math.max(0, Math.min(255, Math.round(v * 255))); return (n < 16 ? "0" : "") + n.toString(16); }
        const r = a.r + (b.r - a.r) * t;
        const g = a.g + (b.g - a.g) * t;
        const bl = a.b + (b.b - a.b) * t;
        return "#" + byteHex(r) + byteHex(g) + byteHex(bl);
    }

    function getRoleColor(key) {
        switch (key) {
            case "bgBase": return cBgBase;
            case "bgSurface": return cBgSurface;
            case "textPrimary": return cTextPrimary;
            case "accentPrimary": return cAccentPrimary;
            case "accentCyan": return cAccentCyan;
            case "accentGreen": return cAccentGreen;
            case "accentOrange": return cAccentOrange;
            case "accentRed": return cAccentRed;
            default: return cAccentPrimary;
        }
    }

    function setRoleColor(key, hex) {
        switch (key) {
            case "bgBase": cBgBase = hex; break;
            case "bgSurface": cBgSurface = hex; break;
            case "textPrimary": cTextPrimary = hex; break;
            case "accentPrimary": cAccentPrimary = hex; break;
            case "accentCyan": cAccentCyan = hex; break;
            case "accentGreen": cAccentGreen = hex; break;
            case "accentOrange": cAccentOrange = hex; break;
            case "accentRed": cAccentRed = hex; break;
        }
    }

    function openForCreate() {
        editingOriginalName = "";
        const cur = (root.theme && root.theme.current) ? root.theme.current : {};
        themeName = "Custom Theme";
        cBgBase = _hexFromColor(cur.bgBase, "#1a1b26");
        cBgSurface = _hexFromColor(cur.bgSurface, "#24283b");
        cTextPrimary = _hexFromColor(cur.textPrimary, "#c0caf5");
        cAccentPrimary = _hexFromColor(cur.accentPrimary, "#7aa2f7");
        cAccentCyan = _hexFromColor(cur.accentCyan, "#7dcfff");
        cAccentGreen = _hexFromColor(cur.accentGreen, "#9ece6a");
        cAccentOrange = _hexFromColor(cur.accentOrange, "#ff9e64");
        cAccentRed = _hexFromColor(cur.accentRed, "#f7768e");
        activeRole = "accentPrimary";
        rolePicker.setHex(getRoleColor(activeRole));
        open();
    }

    function openForEdit(themeObj) {
        if (!themeObj) return;
        editingOriginalName = themeObj.name || "";
        themeName = themeObj.name || "Custom Theme";
        cBgBase = _hexFromColor(themeObj.bgBase, "#1a1b26");
        cBgSurface = _hexFromColor(themeObj.bgSurface, "#24283b");
        cTextPrimary = _hexFromColor(themeObj.textPrimary, "#c0caf5");
        cAccentPrimary = _hexFromColor(themeObj.accentPrimary, "#7aa2f7");
        cAccentCyan = _hexFromColor(themeObj.accentCyan, "#7dcfff");
        cAccentGreen = _hexFromColor(themeObj.accentGreen, "#9ece6a");
        cAccentOrange = _hexFromColor(themeObj.accentOrange, "#ff9e64");
        cAccentRed = _hexFromColor(themeObj.accentRed, "#f7768e");
        activeRole = "accentPrimary";
        rolePicker.setHex(getRoleColor(activeRole));
        open();
    }

    function buildThemePayload() {
        const bgHover = _mixHex(cBgSurface, cTextPrimary, 0.08);
        const bgSelected = _mixHex(cBgSurface, cAccentPrimary, 0.22);
        const bgBorder = _mixHex(cBgSurface, cTextPrimary, 0.16);
        const textSecondary = _mixHex(cTextPrimary, cBgBase, 0.28);
        const textMuted = _mixHex(cTextPrimary, cBgBase, 0.52);
        return {
            name: themeName.trim(),
            family: "Custom",
            bgBase: cBgBase,
            bgSurface: cBgSurface,
            bgHover: bgHover,
            bgSelected: bgSelected,
            bgBorder: bgBorder,
            textPrimary: cTextPrimary,
            textSecondary: textSecondary,
            textMuted: textMuted,
            accentPrimary: cAccentPrimary,
            accentCyan: cAccentCyan,
            accentGreen: cAccentGreen,
            accentOrange: cAccentOrange,
            accentRed: cAccentRed
        };
    }

    Text {
        text: themeModal.editingOriginalName !== "" ? "Edit Custom Theme" : "Create Custom Theme"
        font.family: Style.font
        font.pixelSize: Style.px(16)
        font.bold: Style.boldHeadings
        color: Style.theme.textPrimary
        Layout.fillWidth: true
    }

    // Theme Name Input
    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Text {
            text: "Name"
            font.family: Style.font
            font.pixelSize: Style.px(12)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Rectangle {
            Layout.fillWidth: true
            height: 32
            radius: 8
            color: Style.theme.bgBase
            border.width: 1
            border.color: nameField.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
            clip: true

            TextInput {
                id: nameField
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                verticalAlignment: TextInput.AlignVCenter
                font.family: Style.font
                font.pixelSize: Style.px(12)
                color: Style.theme.textPrimary
                selectByMouse: true
                text: themeModal.themeName
                onTextEdited: themeModal.themeName = text
            }
        }
    }

    // Live Mini Preview Strip
    Rectangle {
        Layout.fillWidth: true
        height: 54
        radius: 10
        color: themeModal.cBgBase
        border.width: 1
        border.color: themeModal._mixHex(themeModal.cBgSurface, themeModal.cTextPrimary, 0.16)

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 7
                color: themeModal.cBgSurface

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: themeModal.themeName.trim() || "Custom Theme"
                        font.family: Style.font
                        font.pixelSize: Style.px(12)
                        font.bold: true
                        color: themeModal.cTextPrimary
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Row {
                        spacing: 5
                        Repeater {
                            model: [
                                themeModal.cAccentPrimary,
                                themeModal.cAccentCyan,
                                themeModal.cAccentGreen,
                                themeModal.cAccentOrange,
                                themeModal.cAccentRed
                            ]
                            Rectangle {
                                required property string modelData
                                width: 12
                                height: 12
                                radius: 6
                                color: modelData
                            }
                        }
                    }
                }
            }
        }
    }

    // Color Role Chips
    Flow {
        Layout.fillWidth: true
        spacing: 6

        Repeater {
            model: themeModal.roleDefs

            delegate: Rectangle {
                id: roleChip
                required property var modelData
                readonly property bool selected: themeModal.activeRole === modelData.key
                readonly property string chipHex: themeModal.getRoleColor(modelData.key)

                height: 28
                width: roleRow.implicitWidth + 16
                radius: 8
                color: selected
                    ? Style.withAlpha(Style.theme.accentPrimary, 0.18)
                    : (chipMouse.containsMouse ? Style.withAlpha(Style.theme.textPrimary, 0.14) : Style.withAlpha(Style.theme.textPrimary, 0.08))

                Behavior on color { ColorAnimation { duration: 120 } }

                RowLayout {
                    id: roleRow
                    anchors.centerIn: parent
                    spacing: 6

                    Rectangle {
                        width: 10
                        height: 10
                        radius: 5
                        color: roleChip.chipHex
                        border.width: 1
                        border.color: Style.theme.bgBorder
                    }

                    Text {
                        text: roleChip.modelData.label
                        font.family: Style.font
                        font.pixelSize: Style.px(11)
                        font.bold: roleChip.selected
                        color: roleChip.selected ? Style.theme.accentPrimary : Style.theme.textPrimary
                    }
                }

                MouseArea {
                    id: chipMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        themeModal.activeRole = roleChip.modelData.key;
                        rolePicker.setHex(themeModal.getRoleColor(themeModal.activeRole));
                    }
                }
            }
        }
    }

    // Shared HSV + Hex Picker
    AppearanceColorPickerWidget {
        id: rolePicker
        onColorPicked: (hex) => themeModal.setRoleColor(themeModal.activeRole, hex)
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        spacing: 8

        Item { Layout.fillWidth: true }

        ActionButton {
            label: "Cancel"
            onClicked: themeModal.close()
        }

        ActionButton {
            label: "Save & Apply"
            primary: true
            btnEnabled: themeModal.themeName.trim() !== ""
            onClicked: {
                if (root.theme) {
                    root.theme.saveCustomTheme(themeModal.buildThemePayload(), themeModal.editingOriginalName);
                    Style.notify("Saved custom theme " + themeModal.themeName.trim());
                }
                themeModal.close();
            }
        }
    }
}
