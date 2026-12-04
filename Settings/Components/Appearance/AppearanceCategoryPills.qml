import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"
import ".."

RowLayout {
    required property var root
    Layout.fillWidth: true
    spacing: 8

    // Family category pills
    Row {
        spacing: 5
        Layout.alignment: Qt.AlignVCenter

        Repeater {
            model: root.families

            Rectangle {
                required property var modelData
                height: 24
                implicitWidth: pillText.implicitWidth + 14
                radius: 12
                color: root.selectedFamily === modelData ? root.theme.bgSelected : root.theme.bgSurface
                border.color: root.selectedFamily === modelData ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: 1

                Behavior on color { ColorAnimation { duration: 120 } }
                Behavior on border.color { ColorAnimation { duration: 120 } }

                Text {
                    id: pillText
                    anchors.centerIn: parent
                    text: modelData
                    font.family: root.font
                    font.pixelSize: Style.px(10)
                    font.bold: root.selectedFamily === modelData
                    color: root.selectedFamily === modelData ? root.theme.accentPrimary : root.theme.textSecondary
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.selectedFamily = modelData
                }
            }
        }

        // Wallpaper palette mode pill
        Rectangle {
            visible: root.theme.wallpaperFeatureEnabled
            height: 24
            implicitWidth: wpPillText.implicitWidth + 14
            radius: 12
            color: root.theme.wallpaperMode ? root.theme.bgSelected : root.theme.bgSurface
            border.color: root.theme.wallpaperMode ? root.theme.accentPrimary : root.theme.bgBorder
            border.width: 1

            Behavior on color { ColorAnimation { duration: 120 } }
            Behavior on border.color { ColorAnimation { duration: 120 } }

            Text {
                id: wpPillText
                anchors.centerIn: parent
                text: "Wallpaper"
                font.family: root.font
                font.pixelSize: Style.px(10)
                font.bold: root.theme.wallpaperMode
                color: root.theme.wallpaperMode ? root.theme.accentPrimary : root.theme.textSecondary
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.theme.previewIndex = -1;
                    root.theme.setWallpaperMode();
                }
            }
        }
    }

    Item { Layout.fillWidth: true }

    // Search input
    SettingsSearchField {
        Layout.preferredWidth: 190
        implicitHeight: 28
        fontSize: Style.px(11)
        fillColor: root.theme.bgSurface
        theme: root.theme
        font: root.font
        placeholderText: "Search themes..."
        text: root.searchText
        onTextEdited: (val) => root.searchText = val
    }
}
