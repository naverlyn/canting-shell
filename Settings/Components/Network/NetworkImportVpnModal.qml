import QtQuick
import QtQuick.Layouts
import "../Common"

SettingsModal {
    id: importModal
    modalWidth: 460
    cardBorderColor: Style.theme.bgBorder

    property string vpnType: "auto"
    property string filePath: ""
    property string profileName: ""

    signal browseRequested()
    signal importConfirmed(string vpnType, string filePath, string profileName)

    function openFresh() {
        vpnType = "auto";
        filePath = "";
        profileName = "";
        open();
    }

    function setSelectedFile(path) {
        filePath = path || "";
        if (profileName.trim() === "" && filePath !== "") {
            const base = filePath.split("/").pop() || "";
            profileName = base.replace(/\.(conf|ovpn)$/i, "");
        }
    }

    Text {
        text: "Import VPN"
        font.family: Style.font
        font.pixelSize: Style.px(16)
        font.bold: Style.boldHeadings
        color: Style.theme.textPrimary
        Layout.fillWidth: true
    }

    Text {
        text: "Add a WireGuard (.conf) or OpenVPN (.ovpn) file."
        font.family: Style.font
        font.pixelSize: Style.px(11)
        color: Style.theme.textSecondary
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }

    // Protocol selector
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "Protocol"
            font.family: Style.font
            font.pixelSize: Style.px(12)
            font.bold: Style.boldHeadings
            color: Style.theme.textPrimary
        }

        Rectangle {
            Layout.fillWidth: true
            height: 36
            radius: 9
            color: Style.theme.bgBase
            border.width: 1
            border.color: Style.theme.bgBorder
            clip: true

            Rectangle {
                y: 3
                height: parent.height - 6
                width: (parent.width - 6) / 3
                x: 3 + (importModal.vpnType === "wireguard" ? width : (importModal.vpnType === "openvpn" ? width * 2 : 0))
                radius: 7
                color: Style.withAlpha(Style.theme.accentPrimary, 0.18)
                border.width: 1
                border.color: Style.theme.accentPrimary

                Behavior on x { NumberAnimation { duration: Style.animNormal; easing.type: Easing.OutCubic } }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 3
                spacing: 0

                Repeater {
                    model: [
                        { id: "auto", label: "Auto" },
                        { id: "wireguard", label: "WireGuard (.conf)" },
                        { id: "openvpn", label: "OpenVPN (.ovpn)" }
                    ]

                    delegate: Item {
                        required property var modelData
                        readonly property bool selected: importModal.vpnType === modelData.id
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            font.family: Style.font
                            font.pixelSize: Style.px(11)
                            font.bold: selected
                            color: selected ? Style.theme.accentPrimary : (protoMouse.containsMouse ? Style.theme.textPrimary : Style.theme.textSecondary)

                            Behavior on color { ColorAnimation { duration: Style.animFast } }
                        }

                        MouseArea {
                            id: protoMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: importModal.vpnType = modelData.id
                        }
                    }
                }
            }
        }
    }

    // Config file path + Browse
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "Configuration File"
            font.family: Style.font
            font.pixelSize: Style.px(12)
            font.bold: Style.boldHeadings
            color: Style.theme.textPrimary
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                height: 34
                radius: 8
                color: Style.theme.bgBase
                border.width: 1
                border.color: pathInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                clip: true

                TextInput {
                    id: pathInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: Style.font
                    font.pixelSize: Style.px(12)
                    color: Style.theme.textPrimary
                    selectByMouse: true
                    text: importModal.filePath
                    onTextEdited: importModal.filePath = text

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "/path/to/profile.conf or .ovpn"
                        font.family: Style.font
                        font.pixelSize: Style.px(11)
                        color: Style.theme.textMuted
                        visible: pathInput.text === "" && !pathInput.activeFocus
                    }
                }
            }

            ActionButton {
                label: "Browse"
                btnHeight: 32
                onClicked: importModal.browseRequested()
            }
        }
    }

    // Optional profile name
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "Profile Name (Optional)"
            font.family: Style.font
            font.pixelSize: Style.px(12)
            font.bold: Style.boldHeadings
            color: Style.theme.textPrimary
        }

        Rectangle {
            Layout.fillWidth: true
            height: 34
            radius: 8
            color: Style.theme.bgBase
            border.width: 1
            border.color: nameInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
            clip: true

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
                text: importModal.profileName
                onTextEdited: importModal.profileName = text

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    text: "Defaults to filename"
                    font.family: Style.font
                    font.pixelSize: Style.px(11)
                    color: Style.theme.textMuted
                    visible: nameInput.text === "" && !nameInput.activeFocus
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        spacing: 10

        Item { Layout.fillWidth: true }

        ActionButton {
            label: "Cancel"
            btnHeight: 32
            onClicked: importModal.close()
        }

        ActionButton {
            label: "Import"
            primary: true
            btnHeight: 32
            btnEnabled: importModal.filePath.trim() !== ""
            onClicked: {
                importModal.importConfirmed(importModal.vpnType, importModal.filePath.trim(), importModal.profileName.trim());
                importModal.close();
            }
        }
    }
}
