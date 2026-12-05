import QtQuick
import QtQuick.Layouts
import "../../../bar"
import "../Common"

// Shell clock display preferences (synced with BarConfig) + manual date/time setter when NTP is off.
ColumnLayout {
    id: clockSection
    required property var pageRoot

    property string manualDateTime: Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss")

    Layout.fillWidth: true
    spacing: 16

    // Manual Date & Time Card (only shown when Automatic Time Sync is disabled)
    AnimatedSection {
        expanded: !clockSection.pageRoot.ntpEnabled

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8

        Text {
            text: "Manual Date & Time"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
            Layout.leftMargin: 4
        }

        SettingsCard {
            padding: 12
            contentSpacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    radius: 8
                    color: Style.theme.bgBase
                    border.color: dtInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                    border.width: dtInput.activeFocus ? 1.5 : 1

                    TextInput {
                        id: dtInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Style.monoFont
                        font.pixelSize: Style.px(12)
                        color: Style.theme.textPrimary
                        clip: true
                        selectByMouse: true
                        text: clockSection.manualDateTime
                        onTextChanged: clockSection.manualDateTime = text
                    }
                }

                ActionButton {
                    label: "Use Current"
                    btnHeight: 32
                    onClicked: {
                        clockSection.manualDateTime = Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss");
                    }
                }

                ActionButton {
                    label: "Apply Time"
                    btnHeight: 32
                    btnEnabled: clockSection.manualDateTime.trim().length > 0
                    onClicked: clockSection.pageRoot.setManualTime(clockSection.manualDateTime.trim())
                }
            }

            Text {
                text: "Format: YYYY-MM-DD HH:MM:SS (e.g. 2026-12-03 08:30:00)"
                font.family: Style.font
                font.pixelSize: Style.px(11)
                color: Style.theme.textMuted
            }
        }
        }
    }

    // Shell Clock Format Card (wired to BarConfig)
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: "Shell Clock Display"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
            Layout.leftMargin: 4
        }

        SettingsCard {
            horizontalPadding: 4
            verticalPadding: 6
            contentSpacing: 0

            SettingToggleRow {
                title: "24-Hour Clock Format"
                desc: "Use 24-hour time (14:30) instead of 12-hour AM/PM (02:30 PM)"
                checked: BarConfig.use24Hour
                onToggled: (val) => {
                    BarConfig.use24Hour = val;
                    BarConfig.saveConfig();
                }
            }

            RowDivider {}

            SettingToggleRow {
                title: "Show Seconds"
                desc: "Display seconds in the bar clock (HH:MM:SS)"
                checked: BarConfig.showSeconds
                onToggled: (val) => {
                    BarConfig.showSeconds = val;
                    BarConfig.saveConfig();
                }
            }

            RowDivider {}

            SettingToggleRow {
                title: "Show Date"
                desc: "Display the current day and month next to the clock"
                checked: BarConfig.showDate
                onToggled: (val) => {
                    BarConfig.showDate = val;
                    BarConfig.saveConfig();
                }
            }

            RowDivider {}

            SettingToggleRow {
                title: "Show Year"
                desc: "Include the four-digit year in the bar date label"
                rowEnabled: BarConfig.showDate
                checked: BarConfig.showYear
                onToggled: (val) => {
                    BarConfig.showYear = val;
                    BarConfig.saveConfig();
                }
            }
        }
    }
}
