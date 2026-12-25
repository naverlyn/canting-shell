import QtQuick
import QtQuick.Layouts
import "../../../bar"
import "../.."
import "../Common"
import ".."

ColumnLayout {
    id: self
    required property var root
    Layout.fillWidth: true
    spacing: 8

    readonly property var curPinnedApps: {
        void BarConfig.panelsRevision;
        return Array.isArray(BarConfig.pinnedApps) ? BarConfig.pinnedApps : [];
    }

    readonly property var islandAppsFallback: {
        const cur = BarConfig.currentBar;
        if (cur && Array.isArray(cur.islandAppShortcuts) && cur.islandAppShortcuts.length > 0) {
            return cur.islandAppShortcuts;
        }
        return Array.isArray(BarConfig.islandAppShortcuts) ? BarConfig.islandAppShortcuts : [];
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 8

        Text {
            text: "Pinned Apps Options"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            font.letterSpacing: Style.letterSpacing
            font.hintingPreference: Style.fontHintingEnum
            antialiasing: Style.fontAntialiasing
            renderType: Style.fontRenderTypeEnum
            color: Style.theme.textSecondary
            Layout.minimumWidth: implicitWidth
            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
        }

        Item { Layout.fillWidth: true }

        ActionButton {
            visible: self.curPinnedApps.length === 0 && self.islandAppsFallback.length > 0
            label: "Import from Dynamic Island"
            btnHeight: 24
            onClicked: BarConfig.setPinnedApps(self.islandAppsFallback)
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: innerCol.implicitHeight + 24
        radius: 12
        color: Style.theme.bgSurface
        border.color: Style.theme.bgBorder
        border.width: 1

        ColumnLayout {
            id: innerCol
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 12
            }
            spacing: 8

            Text {
                text: "Left-click a pinned app on the bar to launch a new instance; right-click to focus an already running window."
                font.family: self.root.font
                font.pixelSize: Style.px(10)
                color: self.root.theme.textMuted
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            IslandAppShortcutsSection {
                rootRef: self.root
                curAppShortcuts: self.curPinnedApps
                onSaveShortcuts: function(list) { BarConfig.setPinnedApps(list); }
            }
        }
    }
}
