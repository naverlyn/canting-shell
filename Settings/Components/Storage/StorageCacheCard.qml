import QtQuick
import QtQuick.Layouts
import "../Common"

ColumnLayout {
    id: cacheSection
    required property var pageRoot
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4

        Text {
            text: "User Cache & Cleanup"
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
            model: pageRoot.caches
            delegate: ColumnLayout {
                id: cacheItem
                required property var modelData
                required property int index
                Layout.fillWidth: true
                spacing: 0

                RowDivider { visible: cacheItem.index > 0 }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 54

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: cacheItem.modelData.title
                                font.family: Style.font
                                font.pixelSize: Style.px(13)
                                font.bold: Style.boldHeadings
                                color: Style.theme.textPrimary
                            }

                            Text {
                                text: cacheItem.modelData.desc
                                font.family: Style.font
                                font.pixelSize: Style.px(11)
                                color: Style.theme.textSecondary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: cacheItem.modelData.sizeText
                            font.family: Style.font
                            font.pixelSize: Style.px(12)
                            font.bold: true
                            color: cacheItem.modelData.sizeBytes > 0 ? Style.theme.textPrimary : Style.theme.textMuted
                            Layout.alignment: Qt.AlignVCenter
                        }

                        ActionButton {
                            label: cacheItem.modelData.id === "trash" ? "Empty" : "Clean"
                            btnHeight: 28
                            minWidth: 72
                            danger: cacheItem.modelData.id === "trash"
                            btnEnabled: !pageRoot.busy && cacheItem.modelData.sizeBytes > 0
                            onClicked: pageRoot.cleanCache(cacheItem.modelData.id, cacheItem.modelData.title)
                        }
                    }
                }
            }
        }
    }
}
