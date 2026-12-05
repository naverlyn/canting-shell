import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../../../Clipboard"
import "../Common"

ColumnLayout {
    required property var root
    Layout.fillWidth: true
    spacing: 16
    visible: root.currentSubTab === 1

    // History Capacity Card
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            spacing: 8
            Text {
                text: "History Capacity & Retention"
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textSecondary
                Layout.minimumWidth: implicitWidth
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: innerCol1.implicitHeight + 8 * 2
            radius: 12
            color: Style.theme.bgSurface
            border.color: Style.theme.bgBorder
            border.width: 1

            ColumnLayout {
                id: innerCol1
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 0
                SettingSliderRow {
                    title: "Max History Items"
                    value: ClipboardConfig.maxItems
                    minVal: 25
                    maxVal: 500
                    step: 25
                    unit: " items"
                    presets: [
                        { label: "50", val: 50 },
                        { label: "100 (Default)", val: 100 },
                        { label: "250", val: 250 },
                        { label: "500", val: 500 }
                    ]
                    onValueModified: (val) => ClipboardConfig.setMaxItems(val)
                }
            }
        }
    }

    // Window & Selection Behavior Card
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            spacing: 8
            Text {
                text: "Window & Copying Behavior"
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textSecondary
                Layout.minimumWidth: implicitWidth
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: innerCol2.implicitHeight + 8 * 2
            radius: 12
            color: Style.theme.bgSurface
            border.color: Style.theme.bgBorder
            border.width: 1

            ColumnLayout {
                id: innerCol2
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 0
                SettingToggleRow {
                    title: "Close Popup on Copy"
                    checked: ClipboardConfig.closeOnCopy
                    onToggled: (val) => ClipboardConfig.setCloseOnCopy(val)
                }

                RowDivider {}

                SettingToggleRow {
                    title: "Clear Search Query on Close"
                    checked: ClipboardConfig.clearSearchOnClose
                    onToggled: (val) => ClipboardConfig.setClearSearchOnClose(val)
                }
            }
        }
    }

    // Content Recognition & Badges Card
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            spacing: 8
            Text {
                text: "Content Detection & Visual Thumbnails"
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textSecondary
                Layout.minimumWidth: implicitWidth
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: innerCol3.implicitHeight + 8 * 2
            radius: 12
            color: Style.theme.bgSurface
            border.color: Style.theme.bgBorder
            border.width: 1

            ColumnLayout {
                id: innerCol3
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 0
                SettingToggleRow {
                    title: "Generate Image Preview Thumbnails"
                    checked: ClipboardConfig.generateThumbnails
                    onToggled: (val) => ClipboardConfig.setGenerateThumbnails(val)
                }

                RowDivider {}

                SettingToggleRow {
                    title: "Detect Hex Color Codes"
                    checked: ClipboardConfig.detectColors
                    onToggled: (val) => ClipboardConfig.setDetectColors(val)
                }

                RowDivider {}

                SettingToggleRow {
                    title: "Detect Web Links & URLs"
                    checked: ClipboardConfig.detectLinks
                    onToggled: (val) => ClipboardConfig.setDetectLinks(val)
                }

                RowDivider {}

                SettingToggleRow {
                    title: "Detect Code Snippets"
                    checked: ClipboardConfig.detectCode
                    onToggled: (val) => ClipboardConfig.setDetectCode(val)
                }
            }
        }
    }

    // Cache & Danger Actions Card
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            spacing: 8
            Text {
                text: "Actions & Cache Management"
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textSecondary
                Layout.minimumWidth: implicitWidth
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: innerCol4.implicitHeight + 8 * 2
            radius: 12
            color: Style.theme.bgSurface
            border.color: Style.theme.bgBorder
            border.width: 1

            ColumnLayout {
                id: innerCol4
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 0
                Item {
                    Layout.fillWidth: true
                    height: 52

                    Column {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: wipeBtn.left
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Text {
                            width: parent.width
                            text: "Wipe Clipboard History"
                            font.family: root.font
                            font.pixelSize: Style.px(13)
                            font.bold: true
                            color: root.theme.accentRed
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            text: "Permanently delete all stored clips in ~/.cache/cliphist/db and thumbnail cache"
                            font.family: root.font
                            font.pixelSize: Style.px(11)
                            color: root.theme.textMuted
                            elide: Text.ElideRight
                        }
                    }

                    ActionButton {
                        id: wipeBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        label: "Wipe History"
                        danger: true
                        btnHeight: 32
                        minWidth: 112
                        onClicked: root.wipeHistory()
                    }
                }

                RowDivider {}

                Item {
                    Layout.fillWidth: true
                    height: 52

                    Column {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: resetDefaultsBtn.left
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Text {
                            width: parent.width
                            text: "Reset All Clipboard Settings"
                            font.family: root.font
                            font.pixelSize: Style.px(13)
                            font.bold: true
                            color: root.theme.textPrimary
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            text: "Revert dimensions, category filters, and detection toggles to default values"
                            font.family: root.font
                            font.pixelSize: Style.px(11)
                            color: root.theme.textMuted
                            elide: Text.ElideRight
                        }
                    }

                    ActionButton {
                        id: resetDefaultsBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        label: "Reset Defaults"
                        btnHeight: 32
                        minWidth: 112
                        onClicked: {
                            ClipboardConfig.resetDefaults();
                            root.showToast("Clipboard preferences reset to defaults");
                        }
                    }
                }
            }
        }
    }
}
