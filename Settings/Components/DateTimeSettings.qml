import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "./Common"
import "./DateTime"

Item {
    id: root

    property var theme
    property string font: Style.font

    property string timezone: ""
    property string utcOffset: ""
    property bool ntpEnabled: true
    property bool ntpSynced: false
    property bool localRtc: false
    property bool canNtp: true
    property var allTimezones: []
    property bool timezonesLoaded: false
    property string pendingToast: ""

    readonly property string scriptPath: Qt.resolvedUrl("../scripts/manage_datetime.py").toString().replace(/^file:\/\//, "")

    Process {
        id: statusProc
        command: ["python3", root.scriptPath, "status"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text.trim() || "{}");
                    if (data.timezone !== undefined) root.timezone = data.timezone;
                    if (data.utc_offset !== undefined) root.utcOffset = data.utc_offset;
                    if (data.ntp_enabled !== undefined) root.ntpEnabled = Boolean(data.ntp_enabled);
                    if (data.ntp_synced !== undefined) root.ntpSynced = Boolean(data.ntp_synced);
                    if (data.local_rtc !== undefined) root.localRtc = Boolean(data.local_rtc);
                    if (data.can_ntp !== undefined) root.canNtp = Boolean(data.can_ntp);
                } catch (e) {
                    console.warn("DateTimeSettings: failed to parse status:", e);
                }
            }
        }
    }

    Process {
        id: tzListProc
        command: ["python3", root.scriptPath, "timezones"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text.trim() || "{}");
                    if (data.success && Array.isArray(data.timezones)) {
                        root.allTimezones = data.timezones;
                        root.timezonesLoaded = true;
                    }
                } catch (e) {
                    console.warn("DateTimeSettings: failed to parse timezones:", e);
                }
            }
        }
    }

    Process {
        id: actionProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const res = JSON.parse(text.trim() || "{}");
                    if (res.success) {
                        Style.notify(root.pendingToast || res.message || "Updated");
                    } else {
                        Style.notify(res.error || "Date & Time update failed", true);
                    }
                } catch (e) {
                    if (root.pendingToast) Style.notify(root.pendingToast);
                }
                root.pendingToast = "";
                root.refreshStatus();
            }
        }
    }

    function refreshStatus() {
        if (!statusProc.running) statusProc.running = true;
    }

    function ensureTimezonesLoaded() {
        if (!root.timezonesLoaded && !tzListProc.running) {
            tzListProc.running = true;
        }
    }

    function runAction(args, toastMsg) {
        if (actionProc.running) return;
        root.pendingToast = toastMsg || "";
        actionProc.command = ["python3", root.scriptPath].concat(args);
        actionProc.running = true;
    }

    function setNtp(enabled) {
        runAction(["set_ntp", enabled ? "true" : "false"], enabled ? "Automatic time sync enabled" : "Automatic time sync disabled");
    }

    function setLocalRtc(enabled) {
        runAction(["set_local_rtc", enabled ? "true" : "false"], enabled ? "Hardware clock set to Local Time" : "Hardware clock set to UTC");
    }

    function setTimezone(tz) {
        runAction(["set_timezone", tz], "Timezone set to " + tz);
    }

    function setManualTime(dtStr) {
        runAction(["set_time", dtStr], "System time updated");
    }

    Component.onCompleted: root.refreshStatus()

    SettingsScrollPage {
        showScrollBar: false
        contentSpacing: 16

        // Page Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Date & Time"
                font.family: Style.font
                font.pixelSize: Style.px(20)
                font.bold: Style.boldHeadings
                color: Style.theme.textPrimary
            }

            Item { Layout.fillWidth: true }

            ActionButton {
                label: "Refresh"
                btnHeight: 32
                onClicked: {
                    root.refreshStatus();
                    Style.notify("Date & time status refreshed");
                }
            }
        }

        // 1. Live Clock & Active Timezone Hero
        DateTimeHeroCard {
            pageRoot: root
        }

        // 2. System Synchronization
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "System Synchronization"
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
                    title: "Automatic Date & Time (NTP)"
                    desc: "Synchronize system clock automatically over the network"
                    rowEnabled: root.canNtp
                    checked: root.ntpEnabled
                    onToggled: (val) => root.setNtp(val)
                }

                RowDivider {}

                SettingToggleRow {
                    title: "Hardware Clock in Local Time"
                    desc: "Keep motherboard RTC in local time instead of UTC (recommended for Windows dual-boot)"
                    checked: root.localRtc
                    onToggled: (val) => root.setLocalRtc(val)
                }
            }
        }

        // 3. Time Zone Selector
        DateTimeTimezoneCard {
            pageRoot: root
        }

        // 4. Manual Time (when NTP off) + Shell Clock Display
        DateTimeClockDisplayCard {
            pageRoot: root
        }
    }
}
