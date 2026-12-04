import QtQuick
import QtQuick.Layouts
import "../../../Screenshot"
import ".."
import "../Common"

ColumnLayout {
    id: recSection
    required property var pageRoot
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4

        Text {
            text: "Screen Recording"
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

        // Recording Folder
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
                        text: "Recordings Folder"
                        font.family: Style.font
                        font.pixelSize: Style.px(13)
                        font.bold: Style.boldHeadings
                        color: Style.theme.textPrimary
                    }

                    Text {
                        text: "Destination directory for captured videos"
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
                        border.color: recDirInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                        border.width: 1
                        Behavior on border.color { ColorAnimation { duration: 140 } }

                        TextInput {
                            id: recDirInput
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            font.family: Style.monoFont
                            font.pixelSize: Style.px(11)
                            color: Style.theme.textPrimary
                            selectByMouse: true
                            clip: true
                            text: ScreenshotConfig.recordingDirectory
                            onEditingFinished: {
                                const v = text.trim();
                                if (v !== "" && v !== ScreenshotConfig.recordingDirectory) {
                                    ScreenshotConfig.recordingDirectory = v;
                                    ScreenshotConfig.save();
                                    Style.notify("Recordings folder updated");
                                }
                            }
                        }
                    }

                    ActionButton {
                        label: "Open"
                        btnHeight: 32
                        onClicked: pageRoot.openFolder(ScreenshotConfig.recordingDirectory)
                    }
                }
            }
        }

        RowDivider {}

        // Recorder Backend
        Item {
            Layout.fillWidth: true
            implicitHeight: 48

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                Text {
                    text: "Recorder Backend"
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
                        { desktop: "wf-recorder",  name: "wf-recorder",  desc: "" },
                        { desktop: "wl-screenrec", name: "wl-screenrec (GPU)", desc: "" }
                    ]
                    currentValue: ScreenshotConfig.recorderTool
                    onSelected: (val) => {
                        ScreenshotConfig.recorderTool = val;
                        ScreenshotConfig.save();
                    }
                }
            }
        }

        RowDivider {}

        // Frame Rate
        Item {
            Layout.fillWidth: true
            implicitHeight: 48

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                Text {
                    text: "Target Frame Rate"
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
                        { desktop: "30", name: "30 FPS", desc: "" },
                        { desktop: "60", name: "60 FPS", desc: "" }
                    ]
                    currentValue: String(ScreenshotConfig.recordingFps)
                    onSelected: (val) => {
                        ScreenshotConfig.recordingFps = Number(val);
                        ScreenshotConfig.save();
                    }
                }
            }
        }

        RowDivider {}

        SettingToggleRow {
            title: "Capture System Audio"
            subtitle: "Record desktop audio track alongside video"
            checked: ScreenshotConfig.recordingAudio
            onToggled: (v) => { ScreenshotConfig.recordingAudio = v; ScreenshotConfig.save(); }
        }
    }
}
