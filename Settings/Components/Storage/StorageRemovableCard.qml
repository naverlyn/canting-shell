import QtQuick
import QtQuick.Layouts
import Quickshell
import "../Common"

ColumnLayout {
    id: removableSection
    required property var pageRoot
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4

        Text {
            text: "Removable & USB Drives"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Item { Layout.fillWidth: true }

        Text {
            text: pageRoot.removable.length === 0
                ? "None connected"
                : (pageRoot.removable.length + (pageRoot.removable.length === 1 ? " device" : " devices"))
            font.family: Style.font
            font.pixelSize: Style.px(11)
            color: Style.theme.textMuted
        }
    }

    SettingsCard {
        contentPadding: 0
        contentSpacing: 0

        Repeater {
            model: pageRoot.removable
            delegate: ColumnLayout {
                id: rmItem
                required property var modelData
                required property int index
                Layout.fillWidth: true
                spacing: 0

                RowDivider { visible: rmItem.index > 0 }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 56

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: rmItem.modelData.name + (rmItem.modelData.model !== "" ? (" — " + rmItem.modelData.model) : "")
                                font.family: Style.font
                                font.pixelSize: Style.px(13)
                                font.bold: Style.boldHeadings
                                color: Style.theme.textPrimary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: rmItem.modelData.device + "  ·  " + rmItem.modelData.sizeText + "  ·  " + rmItem.modelData.fstype
                                    + (rmItem.modelData.mounted ? ("  ·  " + rmItem.modelData.mountpoint) : "  ·  Not mounted")
                                font.family: Style.monoFont
                                font.pixelSize: Style.px(10)
                                color: Style.theme.textMuted
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Item { Layout.fillWidth: true }

                        ActionButton {
                            visible: rmItem.modelData.mounted
                            label: "Open"
                            btnHeight: 28
                            onClicked: Quickshell.execDetached(["xdg-open", rmItem.modelData.mountpoint])
                        }

                        ActionButton {
                            visible: !rmItem.modelData.mounted
                            label: "Mount"
                            btnHeight: 28
                            primary: true
                            btnEnabled: !pageRoot.busy
                            onClicked: pageRoot.runDiskAction("mount", rmItem.modelData.device)
                        }

                        ActionButton {
                            visible: rmItem.modelData.mounted
                            label: "Eject"
                            btnHeight: 28
                            danger: true
                            btnEnabled: !pageRoot.busy
                            onClicked: pageRoot.runDiskAction("eject", rmItem.modelData.device)
                        }
                    }
                }
            }
        }

        Item {
            visible: pageRoot.removable.length === 0
            Layout.fillWidth: true
            height: 54
            Text {
                anchors.centerIn: parent
                text: "No removable USB drives detected."
                font.family: Style.font
                font.pixelSize: Style.px(12)
                color: Style.theme.textMuted
            }
        }
    }
}
