import QtQuick
import QtQuick.Layouts
import Quickshell
import "../Common"

ColumnLayout {
    id: drivesSection
    required property var pageRoot
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4

        Text {
            text: "Mounted Drives"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Item { Layout.fillWidth: true }

        Text {
            text: pageRoot.mounts.length + (pageRoot.mounts.length === 1 ? " volume" : " volumes")
            font.family: Style.font
            font.pixelSize: Style.px(11)
            color: Style.theme.textMuted
        }
    }

    SettingsCard {
        contentPadding: 0
        contentSpacing: 0

        Repeater {
            model: pageRoot.mounts
            delegate: ColumnLayout {
                id: mountItem
                required property var modelData
                required property int index
                Layout.fillWidth: true
                spacing: 0

                RowDivider { visible: mountItem.index > 0 }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 74

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        anchors.topMargin: 12
                        anchors.bottomMargin: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: mountItem.modelData.name
                                    font.family: Style.font
                                    font.pixelSize: Style.px(13)
                                    font.bold: Style.boldHeadings
                                    color: Style.theme.textPrimary
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: mountItem.modelData.device + "  ·  " + mountItem.modelData.fstype
                                        + (mountItem.modelData.mountpoint !== mountItem.modelData.name
                                            ? ("  ·  " + mountItem.modelData.mountpoint) : "")
                                    font.family: Style.monoFont
                                    font.pixelSize: Style.px(10)
                                    color: Style.theme.textMuted
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            Item { Layout.fillWidth: true }

                            ColumnLayout {
                                spacing: 1
                                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                                Text {
                                    text: mountItem.modelData.usedText + " / " + mountItem.modelData.sizeText
                                    font.family: Style.monoFont
                                    font.pixelSize: Style.px(11)
                                    font.bold: true
                                    color: Style.theme.textPrimary
                                    Layout.alignment: Qt.AlignRight
                                }

                                Text {
                                    text: mountItem.modelData.availText + " free (" + mountItem.modelData.usePercent + "%)"
                                    font.family: Style.font
                                    font.pixelSize: Style.px(10)
                                    color: Style.theme.textMuted
                                    Layout.alignment: Qt.AlignRight
                                }
                            }

                            ActionButton {
                                label: "Open"
                                btnHeight: 28
                                onClicked: Quickshell.execDetached(["xdg-open", mountItem.modelData.mountpoint])
                            }
                        }

                        // Usage progress bar
                        Rectangle {
                            Layout.fillWidth: true
                            height: 6
                            radius: 3
                            color: Style.theme.bgSelected
                            clip: true

                            Rectangle {
                                height: parent.height
                                radius: 3
                                width: Math.max(4, parent.width * (mountItem.modelData.usePercent / 100.0))
                                color: mountItem.modelData.usePercent >= 92
                                    ? Style.theme.accentRed
                                    : (mountItem.modelData.usePercent >= 80 ? Style.theme.accentOrange : Style.theme.accentPrimary)
                                Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                        }
                    }
                }
            }
        }

        Item {
            visible: pageRoot.mounts.length === 0
            Layout.fillWidth: true
            height: 64
            Text {
                anchors.centerIn: parent
                text: pageRoot.loading ? "Scanning storage devices..." : "No mounted volumes found."
                font.family: Style.font
                font.pixelSize: Style.px(12)
                color: Style.theme.textMuted
            }
        }
    }
}
