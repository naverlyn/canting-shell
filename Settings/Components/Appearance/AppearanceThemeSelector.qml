import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"
import ".."

ColumnLayout {
    required property var root
    id: self
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: 8

    // Header row
    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: "Theme Selector"
            font.family: root.font
            font.pixelSize: Style.px(13)
            font.bold: true
            color: root.theme.textPrimary
            Layout.alignment: Qt.AlignVCenter
        }

        Item { Layout.fillWidth: true }

        Text {
            text: root.filteredThemes.length + " themes"
            font.family: root.font
            font.pixelSize: Style.px(11)
            color: root.theme.textMuted
            Layout.alignment: Qt.AlignVCenter
        }
    }

    // Controls row: Category pills on left, search pill on right
    AppearanceCategoryPills {
        root: self.root
    }

    // Scrollable Theme List with smooth container-level hover exit
    AppearanceThemeList {
        root: self.root
    }
}
