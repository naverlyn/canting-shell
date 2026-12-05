import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"
import ".."

SettingsModal {
    id: ruleFormDrawer
    required property var root
    modalWidth: 680
    modalPadding: 20
    contentSpacing: 10
    modalOpen: root.isAddingRule || root.editingRuleName !== ""

    onClosed: {
        root.isAddingRule = false;
        root.editingRuleName = "";
    }

    ColumnLayout {
        id: ruleFormCol
        Layout.fillWidth: true
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: root.editingRuleName !== "" ? ("Edit Lua Rule: " + root.editingRuleName) : "Create New Lua Window / Layer Rule"
                font.family: root.font
                font.pixelSize: Style.px(15)
                font.bold: true
                color: root.theme.textPrimary
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            /* Form / Lua Script Mode Switcher */
            Rectangle {
                id: editorModeTrack
                readonly property int activeIdx: root.formLuaMode ? 1 : 0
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
                    x: 3 + editorModeTrack.activeIdx * (width + 3)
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
                            id: edModeBtn
                            required property var modelData
                            readonly property bool isSel: root.formLuaMode === modelData.lua
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 6
                            color: !isSel && edModeHov.hovered ? root.theme.bgHover : "transparent"
                            Behavior on color { ColorAnimation { duration: 120 } }

                            HoverHandler { id: edModeHov }

                            Text {
                                anchors.centerIn: parent
                                text: edModeBtn.modelData.label
                                font.family: root.font
                                font.pixelSize: Style.px(10)
                                font.bold: edModeBtn.isSel
                                color: edModeBtn.isSel ? root.theme.accentPrimary : root.theme.textSecondary
                                Behavior on color { ColorAnimation { duration: 120 } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (edModeBtn.modelData.lua && !root.formLuaMode) {
                                        if (root.editingRuleName === "" || root.formRawLua.trim() === "") {
                                            root.formRawLua = root.buildLuaFromForm();
                                        }
                                        root.formLuaMode = true;
                                    } else if (!edModeBtn.modelData.lua && root.formLuaMode) {
                                        root.formLuaMode = false;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        /* Raw Lua Script Editor Mode */
        ColumnLayout {
            visible: root.formLuaMode
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 220
                radius: 8
                color: root.theme.bgBase
                border.color: rawLuaArea.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: rawLuaArea.activeFocus ? 2 : 1
                clip: true

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 6
                    clip: true

                    TextArea {
                        id: rawLuaArea
                        text: root.formRawLua
                        font.family: Style.monoFont
                        font.pixelSize: Style.px(12)
                        color: root.theme.textPrimary
                        selectionColor: root.theme.bgSelected
                        selectedTextColor: root.theme.textPrimary
                        wrapMode: TextEdit.NoWrap
                        background: null
                        onTextChanged: if (text !== root.formRawLua) root.formRawLua = text
                    }
                }
            }

            Text {
                text: "Target: ~/.config/hypr/Configs/WindowWorkspaces.lua (reloads Hyprland on save)"
                font.family: root.font
                font.pixelSize: Style.px(10)
                color: root.theme.textMuted
                Layout.fillWidth: true
            }
        }

        /* Visual Form Mode Wrapper */
        ColumnLayout {
            visible: !root.formLuaMode
            Layout.fillWidth: true
            spacing: 10

        /* Row 1: Rule Type & Rule Name */
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Type:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
            }

            /* Segmented Rule Type Track with Sliding Selection Pill */
            Rectangle {
                id: ruleTypeSegmentTrack
                implicitWidth: 240
                height: 32
                radius: 7
                color: root.theme.bgBase
                border.color: root.theme.bgBorder
                border.width: 1

                readonly property int activeIdx: root.formRuleType === "layer_rule" ? 1 : 0
                readonly property real cellWidth: (width - 6 - 3) / 2

                Rectangle {
                    y: 3
                    height: parent.height - 6
                    width: ruleTypeSegmentTrack.cellWidth
                    x: 3 + ruleTypeSegmentTrack.activeIdx * (ruleTypeSegmentTrack.cellWidth + 3)
                    radius: 5
                    color: root.theme.bgSelected
                    border.color: root.theme.accentPrimary
                    border.width: 1

                    Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 3
                    spacing: 3

                    Repeater {
                        model: [
                            { id: "window_rule", label: "hl.window_rule" },
                            { id: "layer_rule",  label: "hl.layer_rule" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            readonly property bool isSel: ruleTypeSegmentTrack.activeIdx === index
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 5
                            color: !isSel && rtHover.hovered ? root.theme.bgHover : "transparent"
                            Behavior on color { ColorAnimation { duration: 140 } }

                            HoverHandler { id: rtHover }

                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                font.family: root.font
                                font.pixelSize: Style.px(11)
                                font.bold: isSel
                                color: isSel ? root.theme.accentPrimary : root.theme.textPrimary
                                opacity: isSel || rtHover.hovered ? 1.0 : 0.75
                                Behavior on color { ColorAnimation { duration: 140 } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.formRuleType = modelData.id
                            }
                        }
                    }
                }
            }

            Text {
                text: "Name:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
            }

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formNameInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formNameInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formNameInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formRuleName
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formRuleName) root.formRuleName = text

                    Text {
                        text: "Unique rule identifier (e.g. my-custom-float)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formNameInput.text && !formNameInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        /* Row 2: Match Class / Namespace */
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Match:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
            }

            Rectangle {
                visible: root.formRuleType === "window_rule"
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formClassInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formClassInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formClassInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formMatchClass
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formMatchClass) root.formMatchClass = text

                    Text {
                        text: "class regex (e.g. ^([Ff]irefox|org.mozilla.firefox)$)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formClassInput.text && !formClassInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Rectangle {
                visible: root.formRuleType === "layer_rule"
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formNsInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formNsInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formNsInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formMatchNamespace
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formMatchNamespace) root.formMatchNamespace = text

                    Text {
                        text: "layer namespace (e.g. rofi, notifications, quickshell:overview)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formNsInput.text && !formNsInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        /* Row 2b: Title & Tag Match Criteria (for Window Rules) */
        RowLayout {
            visible: root.formRuleType === "window_rule"
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Filter:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
            }

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formTitleInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formTitleInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formTitleInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formMatchTitle
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formMatchTitle) root.formMatchTitle = text

                    Text {
                        text: "title regex (optional, e.g. ^(Picture-in-Picture|Save File)$)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formTitleInput.text && !formTitleInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 200
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formTagMatchInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formTagMatchInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formTagMatchInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formMatchTag
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formMatchTag) root.formMatchTag = text

                    Text {
                        text: "match tag (e.g. browser*)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formTagMatchInput.text && !formTagMatchInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        /* Row 3: Window Rule Effects (Boolean pills + Parameters) */
        RowLayout {
            visible: root.formRuleType === "window_rule"
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "Flags:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
            }

            /* Unified Track for Boolean Flags */
            Rectangle {
                implicitWidth: flagRow.implicitWidth + 6
                height: 32
                radius: 7
                color: root.theme.bgBase
                border.color: root.theme.bgBorder
                border.width: 1

                RowLayout {
                    id: flagRow
                    anchors.fill: parent
                    anchors.margins: 3
                    spacing: 3

                    Repeater {
                        model: [
                            { key: "float",    label: "Float" },
                            { key: "center",   label: "Center" },
                            { key: "pin",      label: "Pin" },
                            { key: "no_blur",  label: "No Blur" },
                            { key: "no_anim",  label: "No Anim" },
                            { key: "no_focus", label: "No Focus" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isOn: {
                                if (modelData.key === "float") return root.formEffectFloat;
                                if (modelData.key === "center") return root.formEffectCenter;
                                if (modelData.key === "pin") return root.formEffectPin;
                                if (modelData.key === "no_blur") return root.formEffectNoBlur;
                                if (modelData.key === "no_anim") return root.formEffectNoAnim;
                                if (modelData.key === "no_focus") return root.formEffectNoFocus;
                                return false;
                            }
                            implicitWidth: flagTxt.implicitWidth + 18
                            Layout.fillHeight: true
                            radius: 5
                            color: isOn ? root.theme.bgSelected : (flagHover.hovered ? root.theme.bgHover : "transparent")
                            border.color: isOn ? root.theme.accentPrimary : "transparent"
                            border.width: 1
                            scale: flagMouse.pressed ? 0.96 : 1.0

                            Behavior on color { ColorAnimation { duration: 150 } }
                            Behavior on border.color { ColorAnimation { duration: 150 } }
                            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutQuad } }

                            HoverHandler { id: flagHover }

                            Text {
                                id: flagTxt
                                anchors.centerIn: parent
                                text: modelData.label
                                font.family: root.font
                                font.pixelSize: Style.px(11)
                                font.bold: isOn
                                color: isOn ? root.theme.accentPrimary : root.theme.textPrimary
                                opacity: isOn || flagHover.hovered ? 1.0 : 0.75
                                Behavior on color { ColorAnimation { duration: 140 } }
                                Behavior on opacity { NumberAnimation { duration: 140 } }
                            }

                            MouseArea {
                                id: flagMouse
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.key === "float") root.formEffectFloat = !root.formEffectFloat;
                                    else if (modelData.key === "center") root.formEffectCenter = !root.formEffectCenter;
                                    else if (modelData.key === "pin") root.formEffectPin = !root.formEffectPin;
                                    else if (modelData.key === "no_blur") root.formEffectNoBlur = !root.formEffectNoBlur;
                                    else if (modelData.key === "no_anim") root.formEffectNoAnim = !root.formEffectNoAnim;
                                    else if (modelData.key === "no_focus") root.formEffectNoFocus = !root.formEffectNoFocus;
                                }
                            }
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }
        }

        /* Row 4: Window Rule Value Effects (Opacity, Size, Move, Workspace, Tag) */
        RowLayout {
            visible: root.formRuleType === "window_rule"
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "Values:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
            }

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formOpInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formOpInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formOpInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formEffectOpacity
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formEffectOpacity) root.formEffectOpacity = text

                    Text {
                        text: "opacity (e.g. 0.9 0.8)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formOpInput.text && !formOpInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formSizeInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formSizeInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formSizeInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formEffectSize
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formEffectSize) root.formEffectSize = text

                    Text {
                        text: "size (e.g. (monitor_w*0.7) (monitor_h*0.7))"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formSizeInput.text && !formSizeInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 120
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formWsInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formWsInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formWsInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formEffectWorkspace
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formEffectWorkspace) root.formEffectWorkspace = text

                    Text {
                        text: "workspace (e.g. 2)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formWsInput.text && !formWsInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 135
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formAssignTagInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formAssignTagInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formAssignTagInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formEffectTag
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formEffectTag) root.formEffectTag = text

                    Text {
                        text: "assign tag (+browser)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formAssignTagInput.text && !formAssignTagInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        /* Row 4a-2: Window Move / Position */
        RowLayout {
            visible: root.formRuleType === "window_rule"
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Move:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
            }

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formMoveInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formMoveInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formMoveInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formEffectMove
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formEffectMove) root.formEffectMove = text

                    Text {
                        text: "move (e.g. (monitor_w-window_w-12) (monitor_h-window_h-48))"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formMoveInput.text && !formMoveInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        /* Row 4b: Layer Rule Effects */
        RowLayout {
            visible: root.formRuleType === "layer_rule"
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Layer:"
                font.family: root.font
                font.pixelSize: Style.px(11)
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 70
            }

            Rectangle {
                implicitWidth: 116
                height: 32
                radius: 7
                color: root.theme.bgBase
                border.color: root.theme.bgBorder
                border.width: 1

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3
                    radius: 5
                    color: root.formLayerBlur ? root.theme.bgSelected : (layerBlurHover.hovered ? root.theme.bgHover : "transparent")
                    border.color: root.formLayerBlur ? root.theme.accentPrimary : "transparent"
                    border.width: 1
                    scale: layerBlurMouse.pressed ? 0.96 : 1.0

                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }
                    Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutQuad } }

                    HoverHandler { id: layerBlurHover }

                    Text {
                        anchors.centerIn: parent
                        text: "Blur Layer"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        font.bold: root.formLayerBlur
                        color: root.formLayerBlur ? root.theme.accentPrimary : root.theme.textPrimary
                        opacity: root.formLayerBlur || layerBlurHover.hovered ? 1.0 : 0.75
                        Behavior on color { ColorAnimation { duration: 140 } }
                    }

                    MouseArea {
                        id: layerBlurMouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.formLayerBlur = !root.formLayerBlur
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 180
                height: 32
                radius: 7
                color: root.theme.bgSurface
                border.color: formIgnoreAlphaInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: formIgnoreAlphaInput.activeFocus ? 2 : 1
                clip: true

                TextInput {
                    id: formIgnoreAlphaInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.formLayerIgnoreAlpha
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    color: root.theme.textPrimary
                    clip: true
                    selectByMouse: true
                    onTextChanged: if (text !== root.formLayerIgnoreAlpha) root.formLayerIgnoreAlpha = text

                    Text {
                        text: "ignore_alpha (e.g. 0.5)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textMuted
                        visible: !formIgnoreAlphaInput.text && !formIgnoreAlphaInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Item { Layout.fillWidth: true }
        }

        /* Preserved extra Lua fields notice (when editing rules with custom match/effect keys) */
        Rectangle {
            readonly property string preservedSummary: {
                const parts = [];
                const em = root.formExtraMatch || {};
                const ee = root.formExtraEffects || {};
                const mk = Object.keys(em);
                for (let i = 0; i < mk.length; i++) parts.push("match." + mk[i] + " = " + em[mk[i]]);
                const ek = Object.keys(ee);
                for (let i = 0; i < ek.length; i++) parts.push(ek[i] + " = " + ee[ek[i]]);
                return parts.join(", ");
            }
            visible: preservedSummary !== ""
            Layout.fillWidth: true
            implicitHeight: preservedTxt.implicitHeight + 12
            radius: 7
            color: root.theme.bgBase
            border.color: root.theme.bgBorder
            border.width: 1

            Text {
                id: preservedTxt
                anchors {
                    left: parent.left
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    leftMargin: 10
                    rightMargin: 10
                }
                text: "Preserved Lua fields: " + parent.preservedSummary
                font.family: Style.monoFont
                font.pixelSize: Style.px(10)
                color: root.theme.textMuted
                wrapMode: Text.Wrap
            }
        }
        }

        /* Row 5: Cancel / Delete / Save Buttons */
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            ActionButton {
                visible: root.editingRuleName !== ""
                label: "Delete Rule"
                danger: true
                btnHeight: 32
                onClicked: root.deleteWindowRule(root.editingRuleName)
            }

            Item { Layout.fillWidth: true }

            ActionButton {
                label: "Cancel"
                btnHeight: 32
                onClicked: {
                    root.isAddingRule = false;
                    root.editingRuleName = "";
                }
            }

            ActionButton {
                label: root.editingRuleName !== "" ? "Save Rule Changes" : "Add Lua Rule"
                primary: true
                btnHeight: 32
                btnEnabled: root.formLuaMode ? root.formRawLua.trim().length > 0 : root.formRuleName.trim().length > 0
                onClicked: root.saveRuleForm()
            }
        }
    }
}
