import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import "../../../bar"
import "../../../MonitorManager"
import "../.."
import "../Common"
import ".."

Item {
    required property var root
    id: rowSelf
    visible: root.hasMultipleMonitors
    Layout.fillWidth: true
    height: 40

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 12

        ColumnLayout {
            spacing: 2
            Layout.alignment: Qt.AlignVCenter

            Text {
                text: "Display Assignment"
                font.family: root.font
                font.pixelSize: Style.px(13)
                font.bold: true
                color: root.theme.textPrimary
            }
        }

        Item { Layout.fillWidth: true }

        AppDropdown {
            theme: root.theme
            font: root.font
            Layout.preferredWidth: 380
            implicitWidth: 380
            menuWidth: 380
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            options: {
                const opts = [{ desktop: "all", name: "All Displays", desc: "" }];
                const screens = root.activeScreensList || [];
                for (let i = 0; i < screens.length; i++) {
                    const s = screens[i];
                    if (!s || !s.name) continue;
                    const label = i === 0 ? (s.name + " (Primary)") : s.name;
                    opts.push({ desktop: s.name, name: label, desc: "" });
                }
                return opts;
            }
            currentValue: {
                const cur = root.generalTab.curDisplayTarget;
                if (cur === "primary" || cur === "secondary") {
                    return root.getMonitorNameForTarget(cur) || cur;
                }
                return cur;
            }
            onSelected: (val) => BarConfig.setGlobalDisplayTarget(val)
        }
    }
}
