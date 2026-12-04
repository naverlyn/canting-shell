import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../Common"

SettingsCard {
    id: heroCard
    required property var pageRoot
    padding: 16
    contentSpacing: 0

    RowLayout {
        Layout.fillWidth: true
        spacing: 16

        // Circular Avatar Preview (true circular MultiEffect mask)
        Item {
            width: 68
            height: 68

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: Style.theme.bgSelected
                border.color: Style.theme.accentPrimary
                border.width: 1.5
            }

            Image {
                id: rawAvatarImg
                anchors.fill: parent
                anchors.margins: 2
                visible: false
                source: pageRoot.avatarPath !== "" ? ("file://" + pageRoot.avatarPath + "?t=" + pageRoot.avatarMtime) : ""
                fillMode: Image.PreserveAspectCrop
                cache: false
                smooth: true
            }

            Item {
                id: avatarCircleMask
                anchors.fill: rawAvatarImg
                layer.enabled: true
                visible: false

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "#ffffff"
                }
            }

            MultiEffect {
                anchors.fill: rawAvatarImg
                visible: pageRoot.avatarPath !== "" && rawAvatarImg.status === Image.Ready
                source: rawAvatarImg
                maskEnabled: true
                maskSource: avatarCircleMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Text {
                anchors.centerIn: parent
                visible: pageRoot.avatarPath === "" || rawAvatarImg.status !== Image.Ready
                text: (pageRoot.username || "U").charAt(0).toUpperCase()
                font.family: Style.font
                font.pixelSize: Style.px(24)
                font.bold: true
                color: Style.theme.accentPrimary
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            Text {
                text: pageRoot.fullName || pageRoot.username || "User"
                font.family: Style.font
                font.pixelSize: Style.px(16)
                font.bold: Style.boldHeadings
                color: Style.theme.textPrimary
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text: "@" + pageRoot.username + "  ·  " + pageRoot.hostname
                font.family: Style.font
                font.pixelSize: Style.px(11)
                color: Style.theme.textSecondary
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                visible: pageRoot.groups.length > 0
                text: "Groups: " + pageRoot.groups.join(", ")
                font.family: Style.font
                font.pixelSize: Style.px(10)
                color: Style.theme.textMuted
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        Item { Layout.fillWidth: true }

        RowLayout {
            spacing: 8
            Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

            ActionButton {
                label: "Change Avatar"
                btnHeight: 30
                primary: true
                btnEnabled: !pageRoot.busy
                onClicked: pageRoot.openAvatarPicker()
            }

            ActionButton {
                visible: pageRoot.avatarPath !== ""
                label: "Remove"
                btnHeight: 30
                danger: true
                btnEnabled: !pageRoot.busy
                onClicked: pageRoot.removeAvatar()
            }
        }
    }
}
