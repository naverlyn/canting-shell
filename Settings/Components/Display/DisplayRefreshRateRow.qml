import QtQuick
import QtQuick.Layouts
import ".."
import "../Common"

Item {
    required property var root
    Layout.fillWidth: true
    implicitHeight: 44
    opacity: (root.selectedMonitor && root.selectedMonitor.disabled) ? 0.45 : 1.0
    enabled: !(root.selectedMonitor && root.selectedMonitor.disabled)

    RowLayout {
        id: rateRowLayout
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 12

        ColumnLayout {
            spacing: 2
            Layout.alignment: Qt.AlignVCenter

            Text {
                text: "Refresh Rate"
                font.family: root.font
                font.pixelSize: Style.px(13)
                font.bold: true
                color: root.theme.textPrimary
            }
        }

        Item { Layout.fillWidth: true }

        AppDropdown {
            visible: root.availableRatesForCurrentRes.length > 0
            theme: root.theme
            font: root.font
            Layout.preferredWidth: 380
            implicitWidth: 380
            menuWidth: 380
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            placeholder: "Select refresh rate..."
            options: (root.availableRatesForCurrentRes || []).map(r => ({
                desktop: r.mode,
                name: r.label,
                desc: ""
            }))
            currentValue: {
                if (!root.selectedMonitor) return "";
                const rates = root.availableRatesForCurrentRes || [];
                for (let i = 0; i < rates.length; i++) {
                    if (root.selectedMonitor.selectedMode === rates[i].mode) {
                        return rates[i].mode;
                    }
                }
                const curRate = parseFloat(root.currentRateString);
                let bestMode = root.selectedMonitor.selectedMode || "";
                let bestDiff = 0.05;
                for (let i = 0; i < rates.length; i++) {
                    const diff = Math.abs(curRate - rates[i].rateNum);
                    if (diff < bestDiff) {
                        bestDiff = diff;
                        bestMode = rates[i].mode;
                    }
                }
                return bestMode;
            }
            onSelected: (val) => root.selectMode(val)
        }
    }
}
