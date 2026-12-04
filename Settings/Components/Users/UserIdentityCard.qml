import QtQuick
import QtQuick.Layouts
import ".."
import "../Common"

ColumnLayout {
    id: idSection
    required property var pageRoot
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4

        Text {
            text: "Account & System Identity"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Item { Layout.fillWidth: true }
    }

    SettingsCard {
        contentPadding: 0
        contentSpacing: 0

        // Display Name
        Item {
            Layout.fillWidth: true
            implicitHeight: 50

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        text: "Display Name"
                        font.family: Style.font
                        font.pixelSize: Style.px(13)
                        font.bold: Style.boldHeadings
                        color: Style.theme.textPrimary
                    }

                    Text {
                        text: "Shown on Lock Screen and login managers"
                        font.family: Style.font
                        font.pixelSize: Style.px(11)
                        color: Style.theme.textSecondary
                    }
                }

                Item { Layout.fillWidth: true }

                RowLayout {
                    spacing: 8
                    Layout.minimumWidth: 380
                    Layout.preferredWidth: 380
                    Layout.maximumWidth: 380
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

                    Rectangle {
                        Layout.fillWidth: true
                        height: 32
                        radius: 8
                        color: Style.theme.bgBase
                        border.color: nameInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                        border.width: 1
                        Behavior on border.color { ColorAnimation { duration: 140 } }

                        TextInput {
                            id: nameInput
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            font.family: Style.font
                            font.pixelSize: Style.px(12)
                            color: Style.theme.textPrimary
                            selectByMouse: true
                            clip: true
                            text: pageRoot.fullName
                            onAccepted: pageRoot.setFullName(text)
                        }
                    }

                    ActionButton {
                        label: "Apply"
                        btnHeight: 32
                        btnEnabled: !pageRoot.busy && nameInput.text.trim() !== "" && nameInput.text.trim() !== pageRoot.fullName
                        onClicked: pageRoot.setFullName(nameInput.text)
                    }
                }
            }
        }

        RowDivider {}

        // Hostname
        Item {
            Layout.fillWidth: true
            implicitHeight: 50

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        text: "Device Hostname"
                        font.family: Style.font
                        font.pixelSize: Style.px(13)
                        font.bold: Style.boldHeadings
                        color: Style.theme.textPrimary
                    }

                    Text {
                        text: "Network name for this machine (hostnamectl)"
                        font.family: Style.font
                        font.pixelSize: Style.px(11)
                        color: Style.theme.textSecondary
                    }
                }

                Item { Layout.fillWidth: true }

                RowLayout {
                    spacing: 8
                    Layout.minimumWidth: 380
                    Layout.preferredWidth: 380
                    Layout.maximumWidth: 380
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

                    Rectangle {
                        Layout.fillWidth: true
                        height: 32
                        radius: 8
                        color: Style.theme.bgBase
                        border.color: hostInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                        border.width: 1
                        Behavior on border.color { ColorAnimation { duration: 140 } }

                        TextInput {
                            id: hostInput
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            font.family: Style.monoFont
                            font.pixelSize: Style.px(12)
                            color: Style.theme.textPrimary
                            selectByMouse: true
                            clip: true
                            text: pageRoot.hostname
                            onAccepted: pageRoot.setHostname(text)
                        }
                    }

                    ActionButton {
                        label: "Apply"
                        btnHeight: 32
                        btnEnabled: !pageRoot.busy && hostInput.text.trim() !== "" && hostInput.text.trim() !== pageRoot.hostname
                        onClicked: pageRoot.setHostname(hostInput.text)
                    }
                }
            }
        }

        RowDivider {}

        // Default Login Shell
        Item {
            Layout.fillWidth: true
            implicitHeight: 50

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        text: "Default Login Shell"
                        font.family: Style.font
                        font.pixelSize: Style.px(13)
                        font.bold: Style.boldHeadings
                        color: Style.theme.textPrimary
                    }

                    Text {
                        text: "Takes effect on next login or terminal session"
                        font.family: Style.font
                        font.pixelSize: Style.px(11)
                        color: Style.theme.textSecondary
                    }
                }

                Item { Layout.fillWidth: true }

                AppDropdown {
                    theme: Style.theme
                    font: Style.font
                    Layout.preferredWidth: 380
                    implicitWidth: 380
                    menuWidth: 380
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                    options: (pageRoot.availableShells || []).map(s => ({
                        desktop: s,
                        name: s.split("/").pop() + "  (" + s + ")",
                        desc: ""
                    }))
                    currentValue: pageRoot.shell
                    onSelected: (val) => {
                        if (val !== pageRoot.shell) pageRoot.setShell(val);
                    }
                }
            }
        }
    }
}
