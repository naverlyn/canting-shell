import QtQuick
import QtQuick.Layouts
import "../../Settings/Components/Common"
import "../../Settings/Components"

ColumnLayout {
    id: root

    required property var theme
    required property string font
    property bool customizingShortcuts: false
    property bool showIpcLegend: true

    readonly property var shortcutItems: [
        { keys: "SUPER + D", label: "App Launcher" },
        { keys: "SUPER + I", label: "Settings" },
        { keys: "SUPER + H", label: "Keybinds Cheat Sheet" },
        { keys: "SUPER + V", label: "Clipboard History" },
        { keys: "SUPER + L", label: "Lock Screen" },
        { keys: "ALT + Tab", label: "Window Switcher" }
    ]

    spacing: 12

    ColumnLayout {
        visible: !root.customizingShortcuts
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 12

        Text {
            text: "Essential Shortcuts"
            font.family: root.font
            font.pixelSize: 14
            font.bold: true
            color: root.theme.textPrimary
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            rowSpacing: 8
            columnSpacing: 10

            Repeater {
                model: root.shortcutItems
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    height: 34
                    radius: 8
                    color: root.theme.bgSurface
                    border.color: root.theme.bgBorder
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10

                        Text {
                            text: modelData.label
                            font.family: root.font
                            font.pixelSize: 12
                            color: root.theme.textPrimary
                            Layout.fillWidth: true
                        }

                        Text {
                            text: modelData.keys
                            font.family: root.font
                            font.pixelSize: 11
                            font.bold: true
                            color: root.theme.accentPrimary
                        }
                    }
                }
            }
        }

        ActionButton {
            Layout.fillWidth: true
            iconText: "󰌌"
            label: "Customize shortcuts"
            btnHeight: 36
            onClicked: root.customizingShortcuts = true
        }

        Item { Layout.fillHeight: true }
    }

    // Inline KeyboardSettings + IPC Calls Legend view
    ColumnLayout {
        visible: root.customizingShortcuts
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Item { Layout.fillWidth: true }

            ActionButton {
                iconText: "󰅴"
                label: "IPC Calls Legend"
                primary: root.showIpcLegend
                btnHeight: 28
                onClicked: root.showIpcLegend = !root.showIpcLegend
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: root.showIpcLegend ? 12 : 0
            Behavior on spacing { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

            Loader {
                active: root.customizingShortcuts
                Layout.fillWidth: true
                Layout.fillHeight: true
                sourceComponent: Component {
                    KeyboardSettings {
                        theme: root.theme
                        font: root.font
                    }
                }
            }

            SetupIpcLegendPanel {
                theme: root.theme
                font: root.font
                shown: root.showIpcLegend
            }
        }
    }
}
