import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"
import ".."

SettingsModal {
    required property var root
    id: editDrawer
    modalWidth: 720
    modalPadding: 20
    contentSpacing: 10
    modalOpen: root.editingItem !== null && root.editingUid !== -1

    readonly property bool isConfirmingUnbind: root.editingItem !== null && root.confirmingUnbindUid === root.editingItem.uid

    onClosed: {
        root.editingUid = -1;
        root.editingItem = null;
        root.isCapturingKey = false;
        root.confirmingUnbindUid = -1;
    }

    ColumnLayout {
        id: drawerCol
        Layout.fillWidth: true
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Edit Keybinding"
                font.family: root.font
                font.pixelSize: Style.px(15)
                font.bold: true
                color: root.theme.textPrimary
                Layout.fillWidth: true
            }

            Rectangle {
                id: editModeTrack
                readonly property int activeIdx: root.editLuaMode ? 1 : 0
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
                    x: 3 + editModeTrack.activeIdx * (width + 3)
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
                            id: editMBtn
                            required property var modelData
                            readonly property bool isSel: root.editLuaMode === modelData.lua
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 6
                            color: !isSel && editMHov.hovered ? root.theme.bgHover : "transparent"
                            Behavior on color { ColorAnimation { duration: 120 } }

                            HoverHandler { id: editMHov }

                            Text {
                                anchors.centerIn: parent
                                text: editMBtn.modelData.label
                                font.family: root.font
                                font.pixelSize: Style.px(10)
                                font.bold: editMBtn.isSel
                                color: editMBtn.isSel ? root.theme.accentPrimary : root.theme.textSecondary
                                Behavior on color { ColorAnimation { duration: 120 } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (editMBtn.modelData.lua && !root.editLuaMode) {
                                        root.editRawLua = root.buildLuaBindFromEdit();
                                        root.editLuaMode = true;
                                    } else if (!editMBtn.modelData.lua && root.editLuaMode) {
                                        root.editLuaMode = false;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        /* Raw Lua Script Editor */
        ColumnLayout {
            visible: root.editLuaMode
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 160
                radius: 8
                color: root.theme.bgBase
                border.color: editRawLuaArea.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: editRawLuaArea.activeFocus ? 2 : 1
                clip: true

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 6
                    clip: true

                    TextArea {
                        id: editRawLuaArea
                        text: root.editRawLua
                        font.family: Style.monoFont
                        font.pixelSize: Style.px(12)
                        color: root.theme.textPrimary
                        selectionColor: root.theme.bgSelected
                        selectedTextColor: root.theme.textPrimary
                        wrapMode: TextEdit.NoWrap
                        background: null
                        onTextChanged: if (text !== root.editRawLua) root.editRawLua = text
                    }
                }
            }

            Text {
                text: "Target: ~/.config/hypr/custom_keybinds.lua (replaces old bind live via hyprctl eval)"
                font.family: root.font
                font.pixelSize: Style.px(10)
                color: root.theme.textMuted
                Layout.fillWidth: true
            }
        }

        /* Visual Form Wrapper */
        ColumnLayout {
            visible: !root.editLuaMode
            Layout.fillWidth: true
            spacing: 10

        /* Row 0: Keybinding Name / Label */
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Name:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: editNameInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: editNameInput.activeFocus ? 2 : 1

                TextInput {
                    id: editNameInput
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.editName
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    onTextChanged: {
                        if (text !== root.editName) root.editName = text;
                    }

                    Text {
                        text: "Shortcut Name (e.g. Browser, Terminal, Screenshot)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textSecondary
                        visible: !editNameInput.text && !editNameInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        /* Row 0a: Action Dispatcher Selection */
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Action:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
                Layout.alignment: Qt.AlignVCenter
            }

            AppDropdown {
                theme: root.theme
                font: root.font
                Layout.fillWidth: true
                implicitHeight: 32
                menuWidth: width
                options: (root.editDispatcherOptions || []).map(o => ({
                    desktop: String(o.val),
                    name: String(o.name),
                    desc: ""
                }))
                currentValue: String(root.editDispatcher || "exec")
                onSelected: (val) => root.editDispatcher = val
            }

        }

        /* Row 0b: Custom Dispatcher Name (if custom selected) */
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            visible: root.editDispatcher === "custom"

            Text {
                text: "Dispatcher:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: customDispEditInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: customDispEditInput.activeFocus ? 2 : 1

                TextInput {
                    id: customDispEditInput
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.editCustomDisp
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    onTextChanged: {
                        if (text !== root.editCustomDisp) root.editCustomDisp = text;
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !customDispEditInput.text && !customDispEditInput.activeFocus
                        text: "Hyprland dispatcher name (e.g. splitratio, layoutmsg, movetoworkspace)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textSecondary
                    }
                }
            }
        }

        /* Row 0c: Command / Argument / Parameter Input */
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            visible: root.editDispatcher !== "killactive" && root.editDispatcher !== "togglefloating"

            Text {
                text: root.editDispatcher === "exec" ? "Command:" :
                      (root.editDispatcher === "workspace" ? "Workspace:" :
                      (root.editDispatcher === "fullscreen" ? "Mode:" :
                      (root.editDispatcher === "custom" ? "Argument:" : "Parameter:")))
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: cmdEditInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: cmdEditInput.activeFocus ? 2 : 1

                TextInput {
                    id: cmdEditInput
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.editArg
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    onTextChanged: {
                        if (text !== root.editArg) root.editArg = text;
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !cmdEditInput.text && !cmdEditInput.activeFocus
                        text: root.editDispatcher === "exec" ? "Application or command (e.g. kitty, thunar)" :
                              (root.editDispatcher === "workspace" ? "Workspace index or name (e.g. 1, 2, m+1)" :
                              (root.editDispatcher === "fullscreen" ? "0 (toggle fullscreen) or 1 (maximize)" : "Optional arguments"))
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textSecondary
                    }
                }
            }
        }

        /* Row 0d: Static Dispatcher Info */
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            visible: root.editDispatcher === "killactive" || root.editDispatcher === "togglefloating"

            Text {
                text: "Detail:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: root.editDispatcher === "killactive" ? "Closes the active window (no extra parameters needed)." : "Toggles window floating / tiling state (no extra parameters needed)."
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.italic: true
                color: root.theme.textSecondary
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }
        }

        /* Row 1: Modifiers Selection */
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Modifiers:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                implicitWidth: 280
                Layout.preferredWidth: 280
                height: 32
                radius: 7
                color: root.theme.bgBase
                border.color: root.theme.bgBorder
                border.width: 1
                Layout.alignment: Qt.AlignVCenter

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 3
                    spacing: 4

                    Repeater {
                        model: [
                            { label: "Super", id: "super" },
                            { label: "Ctrl",  id: "ctrl" },
                            { label: "Alt",   id: "alt" },
                            { label: "Shift", id: "shift" }
                        ]

                        delegate: Rectangle {
                            id: editModBtn
                            required property var modelData
                            readonly property bool isActive: {
                                if (modelData.id === "super") return root.editSuper;
                                if (modelData.id === "ctrl")  return root.editCtrl;
                                if (modelData.id === "alt")   return root.editAlt;
                                if (modelData.id === "shift") return root.editShift;
                                return false;
                            }

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 5
                            color: isActive ? root.theme.bgSelected : (editModHover.hovered ? root.theme.bgHover : "transparent")
                            border.color: isActive ? root.theme.accentPrimary : "transparent"
                            border.width: isActive ? 1 : 0

                            Behavior on color { ColorAnimation { duration: 140 } }
                            Behavior on border.color { ColorAnimation { duration: 140 } }

                            HoverHandler { id: editModHover }

                            Text {
                                anchors.centerIn: parent
                                text: editModBtn.modelData.label
                                font.family: root.font
                                font.pixelSize: Style.px(11)
                                font.bold: editModBtn.isActive
                                color: editModBtn.isActive ? root.theme.accentPrimary : root.theme.textPrimary
                                opacity: editModBtn.isActive || editModHover.hovered ? 1.0 : 0.75
                                Behavior on color { ColorAnimation { duration: 140 } }
                                Behavior on opacity { NumberAnimation { duration: 140 } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (editModBtn.modelData.id === "super") root.editSuper = !root.editSuper;
                                    else if (editModBtn.modelData.id === "ctrl")  root.editCtrl = !root.editCtrl;
                                    else if (editModBtn.modelData.id === "alt")   root.editAlt = !root.editAlt;
                                    else if (editModBtn.modelData.id === "shift") root.editShift = !root.editShift;
                                }
                            }
                        }
                    }
                }
            }
        }

        /* Row 2: Key Text Input + Record Key Button + Live Preview */
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Key:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                Layout.preferredWidth: 190
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: keyEditInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: keyEditInput.activeFocus ? 2 : 1

                TextInput {
                    id: keyEditInput
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.editKey
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    font.bold: true
                    color: root.theme.textPrimary
                    clip: true
                    onTextChanged: {
                        if (text !== root.editKey) root.editKey = text;
                    }
                }
            }

            /* Record Shortcut Button */
            ActionButton {
                label: root.isCapturingKey ? "Listening... (Esc cancels)" : "Record Key"
                primary: root.isCapturingKey
                onClicked: {
                    root.isCapturingKey = !root.isCapturingKey;
                    if (root.isCapturingKey) {
                        root.keyCaptureItemRef.forceActiveFocus();
                    }
                }
            }

            Item { Layout.fillWidth: true }

            /* Preview Pills */
            RowLayout {
                spacing: 4
                Layout.alignment: Qt.AlignVCenter

                Text {
                    text: "New:"
                    font.family: root.font
                    font.pixelSize: Style.px(11)
                    color: root.theme.textSecondary
                }

                Repeater {
                    model: root.getEditPreviewPills()
                    Rectangle {
                        required property var modelData
                        implicitWidth: prevPillText.implicitWidth + 12
                        height: 24
                        radius: 5
                        color: root.theme.bgSelected
                        border.color: root.theme.accentPrimary
                        border.width: 1

                        Text {
                            id: prevPillText
                            anchors.centerIn: parent
                            text: modelData
                            font.family: root.font
                            font.pixelSize: Style.px(10)
                            font.bold: true
                            color: root.theme.textPrimary
                        }
                    }
                }
            }
        }
        }

        /* Row 3: Action Buttons */
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: visible ? 32 : 0
            spacing: 8
            visible: !editDrawer.isConfirmingUnbind

            ActionButton {
                label: "Unbind"
                danger: true
                onClicked: if (root.editingItem) root.confirmingUnbindUid = root.editingItem.uid
            }

            Item { Layout.fillWidth: true }

            ActionButton {
                label: "Cancel"
                onClicked: {
                    root.editingUid = -1;
                    root.editingItem = null;
                    root.isCapturingKey = false;
                    root.confirmingUnbindUid = -1;
                }
            }

            ActionButton {
                label: "Save & Apply"
                primary: true
                btnEnabled: root.editLuaMode ? root.editRawLua.trim().length > 0 : root.editKey.trim().length > 0
                onClicked: root.applyEditedKeybind()
            }
        }

        /* Row 3b: Inline Confirmation Bar (When Unbind is clicked) */
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: visible ? 34 : 0
            height: 34
            radius: 7
            color: Qt.rgba(0.9, 0.2, 0.2, 0.1)
            border.color: Qt.rgba(0.9, 0.2, 0.2, 0.35)
            border.width: 1
            visible: editDrawer.isConfirmingUnbind

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 10

                Text {
                    text: "Are you sure you want to remove this keybind?"
                    font.family: root.font
                    font.pixelSize: Style.px(11)
                    font.bold: true
                    color: root.theme.accentRed
                    Layout.alignment: Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }

                ActionButton {
                    label: "Cancel"
                    btnHeight: 28
                    onClicked: root.confirmingUnbindUid = -1
                }

                ActionButton {
                    label: "Yes, Unbind"
                    danger: true
                    btnHeight: 28
                    onClicked: {
                        const target = root.editingItem;
                        root.confirmingUnbindUid = -1;
                        if (target) root.deleteKeybind(target);
                    }
                }
            }
        }
    }
}
