import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import "../Common"

Rectangle {
    required property var root
    id: envModal
    anchors.fill: parent
    color: Qt.rgba(0, 0, 0, 0.65)
    visible: root.envModalOpen
    opacity: visible ? 1.0 : 0.0
    Behavior on opacity { NumberAnimation { duration: 160 } }

    onVisibleChanged: {
        if (visible) {
            keyField.text = root.envKeyInput;
            valField.text = root.envValueInput;
            keyField.forceActiveFocus();
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.envModalOpen = false
    }

    Rectangle {
        width: 460
        height: modalCol.implicitHeight + 36
        radius: 12
        color: (root.theme && root.theme.bgSurface) ? root.theme.bgSurface : "#1e1e2e"
        border.color: root.theme.bgBorder
        border.width: 1
        anchors.centerIn: parent

        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: modalCol
            anchors.fill: parent
            anchors.margins: 18
            spacing: 14

            // Header
            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: root.editingEnvOldKey ? "Edit Environment Variable" : "Add Environment Variable"
                        font.family: root.font
                        font.pixelSize: Style.px(16)
                        font.bold: true
                        color: (root.theme && root.theme.textPrimary) ? root.theme.textPrimary : "#ffffff"
                    }

                    Text {
                        text: "Saved in local envs = { ... } inside ~/.config/hypr/Configs/AutoStart.lua"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: (root.theme && root.theme.textSecondary) ? root.theme.textSecondary : "#a0a0a0"
                    }
                }

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14
                    color: closeEnvHover.hovered ? root.theme.bgHover : "transparent"

                    HoverHandler { id: closeEnvHover }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.envModalOpen = false
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        font.family: root.font
                        font.pixelSize: Style.px(12)
                        color: (root.theme && root.theme.textSecondary) ? root.theme.textSecondary : "#a0a0a0"
                    }
                }
            }

            // Key Input
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "Variable Name"
                    font.family: root.font
                    font.pixelSize: Style.px(11)
                    font.bold: true
                    color: (root.theme && root.theme.textSecondary) ? root.theme.textSecondary : "#a0a0a0"
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    radius: 6
                    color: root.theme.bgBase
                    border.color: keyField.activeFocus
                        ? ((root.theme && root.theme.accentPrimary) ? root.theme.accentPrimary : "#7aa2f7")
                        : root.theme.bgBorder
                    border.width: 1

                    TextInput {
                        id: keyField
                        anchors.fill: parent
                        anchors.margins: 8
                        font.family: "JetBrains Mono, monospace"
                        font.pixelSize: Style.px(12)
                        color: (root.theme && root.theme.textPrimary) ? root.theme.textPrimary : "#ffffff"
                        clip: true
                        selectByMouse: true
                        onTextChanged: root.envKeyInput = text

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !parent.text && !parent.activeFocus
                            text: "e.g. XCURSOR_SIZE"
                            font.family: "JetBrains Mono, monospace"
                            font.pixelSize: Style.px(12)
                            color: (root.theme && root.theme.textMuted) ? root.theme.textMuted : "#606060"
                        }
                    }
                }
            }

            // Value Input
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "Value"
                    font.family: root.font
                    font.pixelSize: Style.px(11)
                    font.bold: true
                    color: (root.theme && root.theme.textSecondary) ? root.theme.textSecondary : "#a0a0a0"
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    radius: 6
                    color: root.theme.bgBase
                    border.color: valField.activeFocus
                        ? ((root.theme && root.theme.accentPrimary) ? root.theme.accentPrimary : "#7aa2f7")
                        : root.theme.bgBorder
                    border.width: 1

                    TextInput {
                        id: valField
                        anchors.fill: parent
                        anchors.margins: 8
                        font.family: "JetBrains Mono, monospace"
                        font.pixelSize: Style.px(12)
                        color: (root.theme && root.theme.textPrimary) ? root.theme.textPrimary : "#ffffff"
                        clip: true
                        selectByMouse: true
                        onTextChanged: root.envValueInput = text

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !parent.text && !parent.activeFocus
                            text: "e.g. 24"
                            font.family: "JetBrains Mono, monospace"
                            font.pixelSize: Style.px(12)
                            color: (root.theme && root.theme.textMuted) ? root.theme.textMuted : "#606060"
                        }
                    }
                }
            }

            // Dialog Buttons
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignRight
                spacing: 8

                ActionButton {
                    label: "Cancel"
                    btnHeight: 32
                    onClicked: root.envModalOpen = false
                }

                ActionButton {
                    label: "Save Variable"
                    iconText: "󰄬"
                    btnHeight: 32
                    btnEnabled: root.envKeyInput.trim().length > 0
                    onClicked: root.saveEnvVar(root.envKeyInput, root.envValueInput, root.editingEnvOldKey)
                }
            }
        }
    }
}
