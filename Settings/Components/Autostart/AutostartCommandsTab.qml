import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../Common"

ColumnLayout {
    required property var root
    Layout.fillWidth: true
    spacing: 8
    visible: root.currentSubTab === 0

    // Section Header Row (matching FontBrowserCard)
    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 8

        Text {
            text: "Startup Commands"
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
            text: root.filteredCommands.length + " matching commands"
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

            // Search input
            Rectangle {
                Layout.fillWidth: true
                height: 34
                radius: 8
                color: Style.theme.bgBase
                border.color: cmdSearchInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                border.width: cmdSearchInput.activeFocus ? 1.5 : 1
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
                        color: cmdSearchInput.activeFocus ? Style.theme.accentPrimary : Style.theme.textMuted
                    }

                    TextInput {
                        id: cmdSearchInput
                        Layout.fillWidth: true
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Style.font
                        font.pixelSize: Style.px(12)
                        color: Style.theme.textPrimary
                        clip: true
                        selectByMouse: true
                        text: root.cmdSearchQuery
                        onTextChanged: root.cmdSearchQuery = text

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            visible: !parent.text && !parent.activeFocus
                            text: "Filter startup commands, apps, or daemons..."
                            font.family: Style.font
                            font.pixelSize: Style.px(12)
                            color: Style.theme.textMuted
                        }
                    }

                    Rectangle {
                        width: 18
                        height: 18
                        radius: 9
                        color: clearCmdSearchHover.hovered ? Style.theme.bgHover : "transparent"
                        visible: cmdSearchInput.text.length > 0

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            font.family: Style.font
                            font.pixelSize: Style.px(11)
                            color: Style.theme.textSecondary
                        }

                        HoverHandler { id: clearCmdSearchHover }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: cmdSearchInput.text = ""
                        }
                    }
                }
            }

            // Add Installed App Button
            ActionButton {
                label: "Add App"
                iconText: "󰵆"
                btnHeight: 34
                onClicked: {
                    root.addAppQuery = "";
                    root.addAppModalOpen = true;
                }
            }

            // Add Custom Command Button
            ActionButton {
                label: "Add Command"
                iconText: "󰐕"
                btnHeight: 34
                onClicked: root.openAddCmdModal()
            }
        }

        // Inset Commands List Well (bgBase -> bgSurface rows)
        Rectangle {
            Layout.fillWidth: true
            height: Math.max(420, root.height - 210)
            radius: 10
            color: Style.theme.bgBase
            border.color: Style.theme.bgBorder
            border.width: 1
            clip: true

            ListView {
                id: cmdsListView
                anchors.fill: parent
                anchors.margins: 6
                model: root.filteredCommands
                spacing: 4
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: ScrollBar {
                    id: cmdsScrollBar
                    policy: ScrollBar.AsNeeded
                    visible: size < 1.0
                    contentItem: Rectangle {
                        implicitWidth: 4
                        radius: 2
                        color: Style.theme.bgBorder
                    }
                }

                delegate: Rectangle {
                    id: cmdItemRow
                    required property var modelData

                    width: cmdsListView.width - (cmdsScrollBar.visible ? 8 : 0)
                    height: 48
                    radius: 8
                    color: cmdHover.hovered ? Style.theme.bgHover : Style.theme.bgSurface
                    border.color: cmdHover.hovered ? Style.theme.bgBorder : "transparent"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 130 } }
                    Behavior on border.color { ColorAnimation { duration: 130 } }
                    HoverHandler { id: cmdHover }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 10
                        spacing: 10

                        // Command Details
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: cmdItemRow.modelData.name
                                font.family: Style.font
                                font.pixelSize: Style.px(12)
                                font.bold: Style.boldHeadings
                                color: cmdItemRow.modelData.enabled ? Style.theme.textPrimary : Style.theme.textMuted
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: cmdItemRow.modelData.cmd
                                font.family: Style.monoFont
                                font.pixelSize: Style.px(10)
                                color: Style.theme.textSecondary
                                elide: Text.ElideRight
                            }
                        }

                        // Right Controls (Edit & Delete using Common/MiniIconButton)
                        RowLayout {
                            spacing: 6
                            Layout.alignment: Qt.AlignVCenter

                            MiniIconButton {
                                iconText: "󰏫"
                                onClicked: root.openEditCmdModal(cmdItemRow.modelData)
                            }

                            MiniIconButton {
                                iconText: "󰆴"
                                dangerHover: true
                                onClicked: root.deleteCustomCommand(cmdItemRow.modelData.id, cmdItemRow.modelData.name)
                            }
                        }
                    }
                }
            }
        }
    }
}
