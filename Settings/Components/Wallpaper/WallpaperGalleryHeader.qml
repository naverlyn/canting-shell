import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../../wallpaper"
import "../.."
import "../Common"
import ".."

RowLayout {
    required property var root
    Layout.fillWidth: true
    Layout.leftMargin: 4
    Layout.rightMargin: 4
    spacing: 8

    Text {
        text: "Available Wallpapers"
        font.family: root.font
        font.pixelSize: Style.px(12)
        font.bold: true
        color: root.theme.textSecondary
        Layout.alignment: Qt.AlignVCenter
    }

    Rectangle {
        Layout.preferredHeight: 20
        Layout.preferredWidth: galleryCountText.implicitWidth + 14
        Layout.alignment: Qt.AlignVCenter
        radius: 10
        color: Qt.rgba(1, 1, 1, 0.06)

        Text {
            id: galleryCountText
            anchors.centerIn: parent
            text: (root.filteredWallpapers ? root.filteredWallpapers.length : 0) + " available"
            font.family: root.font
            font.pixelSize: Style.px(10)
            color: root.theme.textSecondary
        }
    }

    Item { Layout.fillWidth: true }

    // Search field
    SettingsSearchField {
        Layout.preferredWidth: 200
        Layout.preferredHeight: 28
        Layout.alignment: Qt.AlignVCenter
        fontSize: Style.px(11)
        fillColor: root.theme.bgSurface
        theme: root.theme
        font: root.font
        placeholderText: "Search wallpapers..."
        text: root.searchFilter
        onTextEdited: (val) => root.searchFilter = val
    }
}
