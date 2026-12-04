import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../Screenshot"
import "./Common"
import "./Screenshot"

Item {
    id: root
    property var theme: Style.theme
    property string font: Style.font

    function openFolder(dirPath) {
        const expanded = dirPath.replace(/^~/, Quickshell.env("HOME") || "");
        Quickshell.execDetached(["sh", "-c", "mkdir -p \"$1\" && xdg-open \"$1\"", "sh", expanded]);
    }

    SettingsScrollPage {
        contentSpacing: 16
        showScrollBar: false

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: "Screenshots & Recording"
                    font.family: Style.font
                    font.pixelSize: Style.px(20)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                }

                Text {
                    text: "Capture folders, naming, clipboard behavior, annotator, and screen recording"
                    font.family: Style.font
                    font.pixelSize: Style.px(12)
                    color: Style.theme.textSecondary
                }
            }

            Item { Layout.fillWidth: true }

            ActionButton {
                label: "Open HUD"
                btnHeight: 30
                primary: true
                onClicked: Quickshell.execDetached(["qs", "ipc", "call", "screenshot", "toggle"])
            }

            ActionButton {
                label: "Reset"
                btnHeight: 30
                onClicked: {
                    ScreenshotConfig.resetDefaults();
                    Style.notify("Screenshot settings reset to defaults");
                }
            }
        }

        ScreenshotCaptureCard { pageRoot: root }
        ScreenshotRecordingCard { pageRoot: root }
    }
}
