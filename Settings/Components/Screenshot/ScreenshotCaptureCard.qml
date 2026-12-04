import QtQuick
import QtQuick.Layouts
import "../../../Screenshot"
import ".."
import "../Common"

ColumnLayout {
    id: captureSection
    required property var pageRoot
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4

        Text {
            text: "Screenshots"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Item { Layout.fillWidth: true }
    }

    SettingsCard {
        contentPadding: 0
        contentSpacing: 0

        // Save Directory
        Item {
            Layout.fillWidth: true
            implicitHeight: 50

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        text: "Save Folder"
                        font.family: Style.font
                        font.pixelSize: Style.px(13)
                        font.bold: Style.boldHeadings
                        color: Style.theme.textPrimary
                    }

                    Text {
                        text: "Directory where captured PNGs are stored"
                        font.family: Style.font
                        font.pixelSize: Style.px(11)
                        color: Style.theme.textSecondary
                    }
                }

                Item { Layout.fillWidth: true }

                RowLayout {
                    spacing: 8
                    Layout.minimumWidth: 380
                    Layout.preferredWidth: 380
                    Layout.maximumWidth: 380
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

                    Rectangle {
                        Layout.fillWidth: true
                        height: 32
                        radius: 8
                        color: Style.theme.bgBase
                        border.color: dirInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                        border.width: 1
                        Behavior on border.color { ColorAnimation { duration: 140 } }

                        TextInput {
                            id: dirInput
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            font.family: Style.monoFont
                            font.pixelSize: Style.px(11)
                            color: Style.theme.textPrimary
                            selectByMouse: true
                            clip: true
                            text: ScreenshotConfig.saveDirectory
                            onEditingFinished: {
                                const v = text.trim();
                                if (v !== "" && v !== ScreenshotConfig.saveDirectory) {
                                    ScreenshotConfig.saveDirectory = v;
                                    ScreenshotConfig.save();
                                    Style.notify("Screenshot folder updated");
                                }
                            }
                        }
                    }

                    ActionButton {
                        label: "Open"
                        btnHeight: 32
                        onClicked: pageRoot.openFolder(ScreenshotConfig.saveDirectory)
                    }
                }
            }
        }

        RowDivider {}

        // Filename Prefix
        Item {
            Layout.fillWidth: true
            implicitHeight: 50

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        text: "Filename Prefix"
                        font.family: Style.font
                        font.pixelSize: Style.px(13)
                        font.bold: Style.boldHeadings
                        color: Style.theme.textPrimary
                    }

                    Text {
                        text: ScreenshotConfig.filenamePrefix + "_04-Dec_19-00-00.png"
                        font.family: Style.monoFont
                        font.pixelSize: Style.px(10)
                        color: Style.theme.textMuted
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    Layout.preferredWidth: 380
                    implicitWidth: 380
                    height: 32
                    radius: 8
                    color: Style.theme.bgBase
                    border.color: prefixInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                    border.width: 1
                    Behavior on border.color { ColorAnimation { duration: 140 } }

                    TextInput {
                        id: prefixInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Style.monoFont
                        font.pixelSize: Style.px(12)
                        color: Style.theme.textPrimary
                        selectByMouse: true
                        clip: true
                        text: ScreenshotConfig.filenamePrefix
                        onEditingFinished: {
                            const v = text.trim().replace(/\//g, "");
                            if (v !== "" && v !== ScreenshotConfig.filenamePrefix) {
                                ScreenshotConfig.filenamePrefix = v;
                                ScreenshotConfig.save();
                                Style.notify("Filename prefix updated");
                            }
                        }
                    }
                }
            }
        }

        RowDivider {}

        // Default Capture Delay
        Item {
            Layout.fillWidth: true
            implicitHeight: 48

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                Text {
                    text: "Default Capture Delay"
                    font.family: Style.font
                    font.pixelSize: Style.px(13)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                    Layout.alignment: Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }

                AppDropdown {
                    theme: Style.theme
                    font: Style.font
                    Layout.preferredWidth: 380
                    implicitWidth: 380
                    menuWidth: 380
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                    options: [
                        { desktop: "0",  name: "Instant (0s)",    desc: "" },
                        { desktop: "3",  name: "3 Seconds",       desc: "" },
                        { desktop: "5",  name: "5 Seconds",       desc: "" },
                        { desktop: "10", name: "10 Seconds",      desc: "" }
                    ]
                    currentValue: String(ScreenshotConfig.defaultDelaySeconds)
                    onSelected: (val) => {
                        ScreenshotConfig.defaultDelaySeconds = Number(val);
                        ScreenshotConfig.save();
                    }
                }
            }
        }

        RowDivider {}

        // Preferred Annotator
        Item {
            Layout.fillWidth: true
            implicitHeight: 48

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                Text {
                    text: "Preferred Annotator"
                    font.family: Style.font
                    font.pixelSize: Style.px(13)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                    Layout.alignment: Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }

                AppDropdown {
                    theme: Style.theme
                    font: Style.font
                    Layout.preferredWidth: 380
                    implicitWidth: 380
                    menuWidth: 380
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                    options: [
                        { desktop: "swappy", name: "Swappy", desc: "" },
                        { desktop: "satty",  name: "Satty",  desc: "" }
                    ]
                    currentValue: ScreenshotConfig.annotator
                    onSelected: (val) => {
                        ScreenshotConfig.annotator = val;
                        ScreenshotConfig.save();
                    }
                }
            }
        }

        RowDivider {}

        SettingToggleRow {
            title: "Auto-Copy to Clipboard"
            subtitle: "Copy every captured screenshot directly to Wayland clipboard (wl-copy)"
            checked: ScreenshotConfig.copyToClipboard
            onToggled: (v) => { ScreenshotConfig.copyToClipboard = v; ScreenshotConfig.save(); }
        }

        RowDivider {}

        SettingToggleRow {
            title: "Open Annotator by Default"
            subtitle: "Enable annotation mode automatically when opening the Screenshot HUD"
            checked: ScreenshotConfig.autoAnnotate
            onToggled: (v) => { ScreenshotConfig.autoAnnotate = v; ScreenshotConfig.save(); }
        }

        RowDivider {}

        SettingToggleRow {
            title: "Play Shutter Sound"
            subtitle: "Play a subtle camera shutter cue on capture"
            checked: ScreenshotConfig.playShutterSound
            onToggled: (v) => { ScreenshotConfig.playShutterSound = v; ScreenshotConfig.save(); }
        }
    }
}
