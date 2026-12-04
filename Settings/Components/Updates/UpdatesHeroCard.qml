import QtQuick
import QtQuick.Layouts
import "../Common"

SettingsCard {
    id: heroCard
    required property var pageRoot
    contentPadding: 16
    contentSpacing: 0

    RowLayout {
        Layout.fillWidth: true
        spacing: 16

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: pageRoot.checking
                    ? "Checking for updates..."
                    : (!pageRoot.hasChecked
                        ? "Ready to check for updates"
                        : (pageRoot.totalCount === 0
                            ? "Your system is up to date"
                            : (pageRoot.totalCount + (pageRoot.totalCount === 1 ? " update available" : " updates available"))))
                font.family: Style.font
                font.pixelSize: Style.px(16)
                font.bold: Style.boldHeadings
                color: pageRoot.totalCount > 0 ? Style.theme.accentPrimary : Style.theme.textPrimary
            }

            Text {
                text: {
                    if (pageRoot.checking) return "Querying Arch repositories and AUR...";
                    if (!pageRoot.hasChecked) return "Click 'Check Now' to scan official Arch repos and AUR packages";
                    const breakdown = pageRoot.repoCount + " official  ·  " + pageRoot.aurCount + " AUR";
                    return breakdown + (pageRoot.lastChecked !== "" ? ("  ·  Checked at " + pageRoot.lastChecked) : "");
                }
                font.family: Style.font
                font.pixelSize: Style.px(11)
                color: Style.theme.textSecondary
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        Item { Layout.fillWidth: true }

        RowLayout {
            spacing: 8
            Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

            ActionButton {
                label: pageRoot.checking ? "Checking..." : "Check Now"
                btnHeight: 30
                btnEnabled: !pageRoot.checking
                onClicked: pageRoot.checkUpdates()
            }

            ActionButton {
                visible: pageRoot.totalCount > 0
                label: "Update in Terminal"
                btnHeight: 30
                primary: true
                onClicked: pageRoot.launchTerminalUpdate()
            }
        }
    }
}
