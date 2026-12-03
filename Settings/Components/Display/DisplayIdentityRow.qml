import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../../../MonitorManager"
import "../../../MonitorManager/Components"
import "../.."
import "../Common"
import ".."

Item {
    required property var root
    Layout.fillWidth: true
    height: 54

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 12

        ColumnLayout {
            spacing: 2
            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: true

            Text {
                text: root.selectedMonitor ? root.selectedMonitor.name : ""
                font.family: root.font
                font.pixelSize: Style.px(13)
                font.bold: true
                color: root.theme.textPrimary
            }

            Text {
                text: {
                    if (!root.selectedMonitor) return "";
                    const desc = root.selectedMonitor.description || "Connected Display Output";
                    const lw = Math.round(MonitorUtils.logicalW(root.selectedMonitor));
                    const lh = Math.round(MonitorUtils.logicalH(root.selectedMonitor));
                    return desc + "  ·  Logical " + lw + " × " + lh;
                }
                font.family: root.font
                font.pixelSize: Style.px(11)
                color: root.theme.textSecondary
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        /* Enable/Disable Switch (shown when >1 monitor or when monitor is disabled) */
        SwitchToggle {
            visible: root.editState.length > 1 || (root.selectedMonitor && root.selectedMonitor.disabled)
            checked: root.selectedMonitor ? !root.selectedMonitor.disabled : true
            autoToggle: false
            onToggled: root.toggleSelectedMonitorEnabled()
        }
    }
}
