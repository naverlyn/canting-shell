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
    id: self
    modalWidth: 700
    modalPadding: 20
    contentSpacing: 10
    modalOpen: root.isAddingKeybind

    onClosed: {
        root.isAddingKeybind = false;
        root.isCapturingAddKey = false;
    }

    ColumnLayout {
        id: addCol
        Layout.fillWidth: true
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Create New Keybinding"
                font.family: root.font
                font.pixelSize: Style.px(15)
                font.bold: true
                color: root.theme.textPrimary
                Layout.fillWidth: true
            }

            Rectangle {
                id: addModeTrack
                readonly property int activeIdx: root.addLuaMode ? 1 : 0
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
                    x: 3 + addModeTrack.activeIdx * (width + 3)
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
                            id: addMBtn
                            required property var modelData
                            readonly property bool isSel: root.addLuaMode === modelData.lua
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 6
                            color: !isSel && addMHov.hovered ? root.theme.bgHover : "transparent"
                            Behavior on color { ColorAnimation { duration: 120 } }

                            HoverHandler { id: addMHov }

                            Text {
                                anchors.centerIn: parent
                                text: addMBtn.modelData.label
                                font.family: root.font
                                font.pixelSize: Style.px(10)
                                font.bold: addMBtn.isSel
                                color: addMBtn.isSel ? root.theme.accentPrimary : root.theme.textSecondary
                                Behavior on color { ColorAnimation { duration: 120 } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (addMBtn.modelData.lua && !root.addLuaMode) {
                                        if (root.addRawLua.trim() === "") root.addRawLua = root.buildLuaBindFromAdd();
                                        root.addLuaMode = true;
                                    } else if (!addMBtn.modelData.lua && root.addLuaMode) {
                                        root.addLuaMode = false;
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
            visible: root.addLuaMode
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 160
                radius: 8
                color: root.theme.bgBase
                border.color: addRawLuaArea.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: addRawLuaArea.activeFocus ? 2 : 1
                clip: true

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 6
                    clip: true

                    TextArea {
                        id: addRawLuaArea
                        text: root.addRawLua
                        font.family: Style.monoFont
                        font.pixelSize: Style.px(12)
                        color: root.theme.textPrimary
                        selectionColor: root.theme.bgSelected
                        selectedTextColor: root.theme.textPrimary
                        wrapMode: TextEdit.NoWrap
                        background: null
                        onTextChanged: if (text !== root.addRawLua) root.addRawLua = text
                    }
                }
            }

            Text {
                text: "Target: ~/.config/hypr/custom_keybinds.lua (applies live via hyprctl eval)"
                font.family: root.font
                font.pixelSize: Style.px(10)
                color: root.theme.textMuted
                Layout.fillWidth: true
            }
        }

        /* Visual Form Wrapper */
        ColumnLayout {
            visible: !root.addLuaMode
            Layout.fillWidth: true
            spacing: 10

            /* Form Row 1: Name / Description */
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
                    radius: 6
                    color: root.theme.bgSurface
                    border.color: addNameInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                    border.width: addNameInput.activeFocus ? 2 : 1

                    TextInput {
                        id: addNameInput
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: root.font
                        font.pixelSize: Style.px(12)
                        color: root.theme.textPrimary
                        clip: true
                        onTextChanged: root.addName = text

                        Text {
                            text: "Shortcut Name (e.g. Browser, Terminal, Screenshot)"
                            font.family: root.font
                            font.pixelSize: Style.px(11)
                            color: root.theme.textSecondary
                            visible: !addNameInput.text && !addNameInput.activeFocus
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            /* Form Row 2: Dispatcher & Command */
            KeyboardActionField {
                root: self.root
            }

            /* Form Row 2b: Custom Dispatcher Name (if custom selected) */
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                visible: root.addDispatcher === "custom"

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
                    radius: 6
                    color: root.theme.bgSurface
                    border.color: addCustomDispInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                    border.width: addCustomDispInput.activeFocus ? 2 : 1

                    TextInput {
                        id: addCustomDispInput
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: root.font
                        font.pixelSize: Style.px(12)
                        color: root.theme.textPrimary
                        clip: true
                        onTextChanged: root.addCustomDisp = text

                        Text {
                            text: "Hyprland dispatcher name (e.g. splitratio, movetoworkspace, pin)"
                            font.family: root.font
                            font.pixelSize: Style.px(11)
                            color: root.theme.textSecondary
                            visible: !addCustomDispInput.text && !addCustomDispInput.activeFocus
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            /* Form Row 2c: Command / Argument */
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                visible: root.addDispatcher !== "killactive" && root.addDispatcher !== "togglefloating"

                Text {
                    text: root.addDispatcher === "workspace" ? "Workspace:" :
                          (root.addDispatcher === "fullscreen" ? "Mode:" :
                          (root.addDispatcher === "custom" ? "Argument:" : "Command:"))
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
                    radius: 6
                    color: root.theme.bgSurface
                    border.color: addArgInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                    border.width: addArgInput.activeFocus ? 2 : 1

                    TextInput {
                        id: addArgInput
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: root.font
                        font.pixelSize: Style.px(12)
                        color: root.theme.textPrimary
                        clip: true
                        onTextChanged: root.addArg = text

                        Text {
                            text: root.addDispatcher === "workspace" ? "Workspace number or name (e.g. 1, 2, m+1)" :
                                  (root.addDispatcher === "fullscreen" ? "0 (toggle fullscreen) or 1 (maximize)" :
                                  (root.addDispatcher === "custom" ? "Optional argument (e.g. 1, +0.1, or l)" : "Command to run (e.g. firefox, kitty, grim -g ...)"))
                            font.family: root.font
                            font.pixelSize: Style.px(11)
                            color: root.theme.textSecondary
                            visible: !addArgInput.text && !addArgInput.activeFocus
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            /* Form Row 2d: Static Dispatcher Info */
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                visible: root.addDispatcher === "killactive" || root.addDispatcher === "togglefloating"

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
                    text: root.addDispatcher === "killactive" ? "Closes the active window (no extra parameters needed)." : "Toggles window floating / tiling state (no extra parameters needed)."
                    font.family: root.font
                    font.pixelSize: Style.px(11)
                    font.italic: true
                    color: root.theme.textSecondary
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                }
            }

            /* Form Row 3: Modifiers Selection */
            KeyboardModifiersField {
                root: self.root
            }

            /* Form Row 4: Key Input + Record Button + Live Preview */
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
                    width: 190
                    height: 32
                    radius: 7
                    color: root.theme.bgSurface
                    border.color: addKeyInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                    border.width: addKeyInput.activeFocus ? 2 : 1

                    TextInput {
                        id: addKeyInput
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        text: root.addKey
                        font.family: root.font
                        font.pixelSize: Style.px(12)
                        font.bold: true
                        color: root.theme.textPrimary
                        clip: true
                        onTextChanged: {
                            if (text !== root.addKey) root.addKey = text;
                        }
                    }
                }

                // Record Key Button
                ActionButton {
                    label: root.isCapturingAddKey ? "Listening... Press keys (Esc cancels)" : "Record Key"
                    primary: root.isCapturingAddKey
                    onClicked: {
                        root.isCapturingAddKey = !root.isCapturingAddKey;
                        if (root.isCapturingAddKey) {
                            root.keyCaptureItemRef.forceActiveFocus();
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                // Preview Pills
                RowLayout {
                    spacing: 4
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        text: "Preview:"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textSecondary
                    }

                    Repeater {
                        model: root.getAddPreviewPills()
                        Rectangle {
                            required property var modelData
                            implicitWidth: addPrevPillText.implicitWidth + 12
                            height: 24
                            radius: 5
                            color: root.theme.bgSelected
                            border.color: root.theme.accentPrimary
                            border.width: 1

                            Text {
                                id: addPrevPillText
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

            /* Form Row 5: Action Buttons & Target Notice */
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Item { Layout.fillWidth: true }

                ActionButton {
                    label: "Cancel"
                    onClicked: {
                        root.isAddingKeybind = false;
                        root.isCapturingAddKey = false;
                        root.addLuaMode = false;
                    }
                }

                ActionButton {
                    label: "Add Keybind"
                    primary: true
                    btnEnabled: root.addLuaMode ? root.addRawLua.trim().length > 0 : root.addKey.trim().length > 0
                    onClicked: root.saveNewKeybind()
                }
            }
        }
}
