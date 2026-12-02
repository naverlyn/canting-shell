import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../Common"

ColumnLayout {
    required property var root
    Layout.fillWidth: true
    spacing: 8
    visible: root.currentSubTab === 1

    // Section Header Row (matching FontBrowserCard)
    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 8

        Text {
            text: "Environment Variables"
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

        Text {
            text: root.filteredEnvs.length + " matching variables"
            font.family: Style.font
            font.pixelSize: Style.px(11)
            font.letterSpacing: Style.letterSpacing
            font.hintingPreference: Style.fontHintingEnum
            antialiasing: Style.fontAntialiasing
            renderType: Style.fontRenderTypeEnum
            color: Style.theme.textMuted
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignRight
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        }
    }

    // Outer Surface Card (matching FontBrowserCard)
    SettingsCard {
        padding: 12
        contentSpacing: 12

        // Top Toolbar
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            // Search Bar
            Rectangle {
                Layout.fillWidth: true
                height: 34
                radius: 8
                color: Style.theme.bgBase
                border.color: envSearchInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                border.width: envSearchInput.activeFocus ? 1.5 : 1
                Behavior on border.color { ColorAnimation { duration: 140 } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: "󰍉"
                        font.family: Style.font
                        font.pixelSize: Style.px(13)
                        color: envSearchInput.activeFocus ? Style.theme.accentPrimary : Style.theme.textMuted
                    }

                    TextInput {
                        id: envSearchInput
                        Layout.fillWidth: true
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Style.font
                        font.pixelSize: Style.px(12)
                        color: Style.theme.textPrimary
                        clip: true
                        selectByMouse: true
                        text: root.envSearchQuery
                        onTextChanged: root.envSearchQuery = text

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            visible: !parent.text && !parent.activeFocus
                            text: "Filter environment variables..."
                            font.family: Style.font
                            font.pixelSize: Style.px(12)
                            color: Style.theme.textMuted
                        }
                    }

                    Rectangle {
                        width: 18
                        height: 18
                        radius: 9
                        color: clearEnvSearchHover.hovered ? Style.theme.bgHover : "transparent"
                        visible: envSearchInput.text.length > 0

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            font.family: Style.font
                            font.pixelSize: Style.px(11)
                            color: Style.theme.textSecondary
                        }

                        HoverHandler { id: clearEnvSearchHover }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: envSearchInput.text = ""
                        }
                    }
                }
            }

            // Add Variable Button
            ActionButton {
                label: "Add Variable"
                iconText: "󰐕"
                btnHeight: 34
                onClicked: root.openAddEnvModal()
            }
        }

        // Inset Environment Variables List Well (bgBase -> bgSurface rows)
        Rectangle {
            Layout.fillWidth: true
            height: Math.max(420, root.height - 210)
            radius: 10
            color: Style.theme.bgBase
            border.color: Style.theme.bgBorder
            border.width: 1
            clip: true

            ListView {
                id: envListView
                anchors.fill: parent
                anchors.margins: 6
                model: root.filteredEnvs
                spacing: 4
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: ScrollBar {
                    id: envScrollBar
                    policy: ScrollBar.AsNeeded
                    visible: size < 1.0
                    contentItem: Rectangle {
                        implicitWidth: 4
                        radius: 2
                        color: Style.theme.bgBorder
                    }
                }

                delegate: Rectangle {
                    id: envRow
                    required property var modelData

                    width: envListView.width - (envScrollBar.visible ? 8 : 0)
                    height: 36
                    radius: 8
                    color: envHover.hovered ? Style.theme.bgHover : Style.theme.bgSurface
                    border.color: envHover.hovered ? Style.theme.bgBorder : "transparent"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 130 } }
                    Behavior on border.color { ColorAnimation { duration: 130 } }
                    HoverHandler { id: envHover }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 10
                        spacing: 8

                        Text {
                            Layout.preferredWidth: 290
                            text: envRow.modelData.key
                            font.family: Style.monoFont
                            font.pixelSize: Style.px(12)
                            font.bold: true
                            color: Style.theme.accentCyan
                            elide: Text.ElideRight
                        }

                        Text {
                            text: "="
                            font.family: Style.monoFont
                            font.pixelSize: Style.px(12)
                            color: Style.theme.textMuted
                        }

                        Text {
                            Layout.fillWidth: true
                            text: envRow.modelData.value
                            font.family: Style.monoFont
                            font.pixelSize: Style.px(12)
                            color: Style.theme.textPrimary
                            elide: Text.ElideRight
                        }

                        // Edit & Delete Buttons (Common/MiniIconButton)
                        MiniIconButton {
                            iconText: "󰏫"
                            onClicked: root.openEditEnvModal(envRow.modelData.key, envRow.modelData.value)
                        }

                        MiniIconButton {
                            iconText: "󰆴"
                            dangerHover: true
                            onClicked: root.deleteEnvVar(envRow.modelData.key)
                        }
                    }
                }
            }
        }
    }
}
