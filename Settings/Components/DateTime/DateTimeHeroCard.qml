import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../bar"
import "../Common"

// Live clock & timezone hero card for Date & Time settings.
SettingsCard {
    id: heroCard
    required property var pageRoot

    padding: 16
    contentSpacing: 6

    SystemClock {
        id: liveClock
        precision: SystemClock.Seconds
    }

    readonly property var nowDate: (liveClock && liveClock.date) ? liveClock.date : new Date()

    RowLayout {
        Layout.fillWidth: true
        spacing: 16

        ColumnLayout {
            spacing: 4

            Text {
                text: Qt.formatDateTime(heroCard.nowDate, BarConfig.use24Hour ? "HH:mm:ss" : "hh:mm:ss AP")
                font.family: Style.monoFont
                font.pixelSize: Style.px(32)
                font.bold: Style.boldHeadings
                color: Style.theme.textPrimary
            }

            Text {
                text: Qt.formatDateTime(heroCard.nowDate, "dddd, MMMM d, yyyy")
                font.family: Style.font
                font.pixelSize: Style.px(13)
                color: Style.theme.textSecondary
            }
        }

        Item { Layout.fillWidth: true }

        ColumnLayout {
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            spacing: 4

            Text {
                Layout.alignment: Qt.AlignRight
                text: heroCard.pageRoot.timezone || "Detecting..."
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                color: Style.theme.accentPrimary
            }

            Text {
                Layout.alignment: Qt.AlignRight
                text: {
                    const offset = heroCard.pageRoot.utcOffset || "";
                    const sync = heroCard.pageRoot.ntpEnabled
                        ? (heroCard.pageRoot.ntpSynced ? "NTP Synced" : "NTP Enabled")
                        : "Manual Clock";
                    return offset ? (offset + " · " + sync) : sync;
                }
                font.family: Style.font
                font.pixelSize: Style.px(11)
                color: Style.theme.textMuted
            }
        }
    }
}
