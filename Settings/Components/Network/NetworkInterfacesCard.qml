import QtQuick
import QtQuick.Layouts
import Quickshell
import "../Common"

ColumnLayout {
    id: ifacesSection
    required property var pageRoot
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4

        Text {
            text: "Ethernet"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Item { Layout.fillWidth: true }
    }

    SettingsCard {
        padding: 0
        contentSpacing: 0

        Repeater {
            model: pageRoot.interfaces
            delegate: ColumnLayout {
                id: ifaceItem
                required property var modelData
                required property int index
                Layout.fillWidth: true
                spacing: 0

                RowDivider { visible: ifaceItem.index > 0 }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: ifaceItem.modelData.connected ? 68 : 56

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: (ifaceItem.modelData.connection !== "" && ifaceItem.modelData.connection !== ifaceItem.modelData.device)
                                    ? (ifaceItem.modelData.connection + "  (" + ifaceItem.modelData.device + ")")
                                    : ifaceItem.modelData.device
                                font.family: Style.font
                                font.pixelSize: Style.px(13)
                                font.bold: Style.boldHeadings
                                color: ifaceItem.modelData.connected ? Style.theme.textPrimary : Style.theme.textSecondary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: ifaceItem.modelData.connected
                                    ? ("IP: " + (ifaceItem.modelData.ip || "—")
                                        + (ifaceItem.modelData.speed !== "" ? ("  ·  " + ifaceItem.modelData.speed) : "")
                                        + (ifaceItem.modelData.gateway !== "" ? ("  ·  GW: " + ifaceItem.modelData.gateway) : "")
                                        + (ifaceItem.modelData.dns !== "" ? ("  ·  DNS: " + ifaceItem.modelData.dns) : ""))
                                    : ((ifaceItem.modelData.state === "unmanaged"
                                            ? "Disabled"
                                            : (ifaceItem.modelData.state === "unavailable" ? "Cable unplugged" : ifaceItem.modelData.state))
                                        + (ifaceItem.modelData.ipv4_method === "manual" ? "  ·  Static IPv4" : "  ·  DHCP")
                                        + (ifaceItem.modelData.ipv4_dns !== "" ? ("  ·  DNS: " + ifaceItem.modelData.ipv4_dns) : ""))
                                font.family: Style.font
                                font.pixelSize: Style.px(10)
                                color: Style.theme.textMuted
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                visible: ifaceItem.modelData.mac !== ""
                                text: "MAC: " + ifaceItem.modelData.mac
                                font.family: Style.font
                                font.pixelSize: Style.px(10)
                                color: Style.theme.textMuted
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        MiniIconButton {
                            visible: ifaceItem.modelData.connected && ifaceItem.modelData.ip !== ""
                            iconText: "󰆏"
                            onClicked: {
                                Quickshell.execDetached(["wl-copy", ifaceItem.modelData.ip]);
                                Style.notify("Copied " + ifaceItem.modelData.ip);
                            }
                        }

                        MiniIconButton {
                            iconText: "󰒓"
                            btnEnabled: !pageRoot.busy
                            onClicked: pageRoot.openEthernetModal(ifaceItem.modelData)
                        }
                    }
                }
            }
        }

        Item {
            visible: pageRoot.interfaces.length === 0
            Layout.fillWidth: true
            height: 54
            Text {
                anchors.centerIn: parent
                text: pageRoot.loading ? "Inspecting Ethernet adapters..." : "No Ethernet adapters found."
                font.family: Style.font
                font.pixelSize: Style.px(12)
                color: Style.theme.textMuted
            }
        }
    }
}
