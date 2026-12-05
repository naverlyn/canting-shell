import QtQuick
import QtQuick.Layouts
import Quickshell
import "../Common"

ColumnLayout {
    id: vpnSection
    required property var pageRoot
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4

        Text {
            text: "VPN & Tailscale"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Item { Layout.fillWidth: true }

        MiniIconButton {
            iconText: "󰐕"
            btnEnabled: !pageRoot.busy
            onClicked: pageRoot.openImportModal()
        }
    }

    SettingsCard {
        padding: 0
        contentSpacing: 0

        // Tailscale row (when installed)
        Item {
            visible: Boolean(pageRoot.tailscale && pageRoot.tailscale.installed)
            Layout.fillWidth: true
            implicitHeight: 56

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Tailscale"
                        font.family: Style.font
                        font.pixelSize: Style.px(13)
                        font.bold: Style.boldHeadings
                        color: Style.theme.textPrimary
                    }

                    Text {
                        text: pageRoot.tailscale.running
                            ? ((pageRoot.tailscale.ip || "Connected")
                                + (pageRoot.tailscale.peers > 0 ? ("  ·  " + pageRoot.tailscale.peers + " online peers") : ""))
                            : ("Status: " + (pageRoot.tailscale.state || "Stopped"))
                        font.family: Style.font
                        font.pixelSize: Style.px(10)
                        color: Style.theme.textSecondary
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                Item { Layout.fillWidth: true }

                MiniIconButton {
                    visible: pageRoot.tailscale.running && pageRoot.tailscale.ip !== ""
                    iconText: "󰆏"
                    onClicked: {
                        Quickshell.execDetached(["wl-copy", pageRoot.tailscale.ip]);
                        Style.notify("Copied Tailscale IP " + pageRoot.tailscale.ip);
                    }
                }

                SwitchToggle {
                    checked: Boolean(pageRoot.tailscale.running)
                    autoToggle: false
                    enabled: !pageRoot.busy
                    onToggled: (nextState) => pageRoot.toggleTailscale(nextState ? "up" : "down")
                }
            }
        }

        Repeater {
            model: pageRoot.vpns
            delegate: ColumnLayout {
                id: vpnItem
                required property var modelData
                required property int index
                Layout.fillWidth: true
                spacing: 0

                RowDivider { visible: vpnItem.index > 0 || Boolean(pageRoot.tailscale && pageRoot.tailscale.installed) }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 56

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: vpnItem.modelData.name
                                font.family: Style.font
                                font.pixelSize: Style.px(13)
                                font.bold: Style.boldHeadings
                                color: Style.theme.textPrimary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: vpnItem.modelData.type + (vpnItem.modelData.active ? "  ·  Connected" : "  ·  Disconnected")
                                font.family: Style.font
                                font.pixelSize: Style.px(10)
                                color: vpnItem.modelData.active ? Style.theme.accentGreen : Style.theme.textSecondary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        MiniIconButton {
                            iconText: "󰆴"
                            dangerHover: true
                            btnEnabled: !pageRoot.busy
                            onClicked: pageRoot.deleteVpn(vpnItem.modelData.uuid)
                        }

                        SwitchToggle {
                            checked: Boolean(vpnItem.modelData.active)
                            autoToggle: false
                            enabled: !pageRoot.busy
                            onToggled: (nextState) => pageRoot.toggleVpn(vpnItem.modelData.uuid, nextState ? "up" : "down")
                        }
                    }
                }
            }
        }

        Item {
            visible: (!pageRoot.tailscale || !pageRoot.tailscale.installed) && pageRoot.vpns.length === 0
            Layout.fillWidth: true
            height: 54
            Text {
                anchors.centerIn: parent
                text: "No VPN or WireGuard profiles configured in NetworkManager."
                font.family: Style.font
                font.pixelSize: Style.px(12)
                color: Style.theme.textMuted
            }
        }
    }
}
