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
            text: "Network Interfaces"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Item { Layout.fillWidth: true }

        Text {
            text: pageRoot.interfaces.length + (pageRoot.interfaces.length === 1 ? " interface" : " interfaces")
            font.family: Style.font
            font.pixelSize: Style.px(11)
            color: Style.theme.textMuted
        }
    }

    SettingsCard {
        contentPadding: 0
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
                    implicitHeight: ifaceItem.modelData.connected ? 68 : 50

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: (ifaceItem.modelData.connection !== "" ? ifaceItem.modelData.connection : ifaceItem.modelData.device)
                                    + "  (" + ifaceItem.modelData.device + ")"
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
                                        + (ifaceItem.modelData.gateway !== "" ? ("  ·  GW: " + ifaceItem.modelData.gateway) : "")
                                        + (ifaceItem.modelData.dns !== "" ? ("  ·  DNS: " + ifaceItem.modelData.dns) : ""))
                                    : (ifaceItem.modelData.type.toUpperCase() + "  ·  " + ifaceItem.modelData.state)
                                font.family: Style.monoFont
                                font.pixelSize: Style.px(10)
                                color: Style.theme.textMuted
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                visible: ifaceItem.modelData.connected && ifaceItem.modelData.mac !== ""
                                text: "MAC: " + ifaceItem.modelData.mac
                                font.family: Style.monoFont
                                font.pixelSize: Style.px(10)
                                color: Style.theme.textMuted
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Item { Layout.fillWidth: true }

                        ActionButton {
                            visible: ifaceItem.modelData.connected && ifaceItem.modelData.ip !== ""
                            label: "Copy IP"
                            btnHeight: 28
                            onClicked: {
                                Quickshell.execDetached(["wl-copy", ifaceItem.modelData.ip]);
                                Style.notify("Copied " + ifaceItem.modelData.ip);
                            }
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
                text: pageRoot.loading ? "Inspecting network interfaces..." : "No network interfaces found."
                font.family: Style.font
                font.pixelSize: Style.px(12)
                color: Style.theme.textMuted
            }
        }
    }
}
