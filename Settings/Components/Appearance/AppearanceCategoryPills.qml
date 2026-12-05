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

    // Sliding segmented family category pills
    Rectangle {
        id: pillTrack
        readonly property var allCategories: (root.theme && root.theme.wallpaperFeatureEnabled)
            ? root.families.concat(["Wallpaper"])
            : root.families
        readonly property int activeIdx: Math.max(0, allCategories.indexOf(root.selectedFamily))
        readonly property Item activeItem: pillRepeater.itemAt(activeIdx)

        height: 28
        implicitWidth: pillRow.implicitWidth + 6
        radius: 8
        color: root.theme.bgBase
        border.color: root.theme.bgBorder
        border.width: 1
        Layout.alignment: Qt.AlignVCenter

        Behavior on color { ColorAnimation { duration: 140 } }
        Behavior on border.color { ColorAnimation { duration: 140 } }

        // Sliding active highlight pill
        Rectangle {
            id: activePillThumb
            y: 3
            height: parent.height - 6
            x: pillTrack.activeItem ? (pillRow.x + pillTrack.activeItem.x) : 3
            width: pillTrack.activeItem ? pillTrack.activeItem.width : 0
            visible: width > 0
            radius: 6
            color: root.theme.bgSelected
            border.color: root.theme.accentPrimary
            border.width: 1

            Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 140 } }
            Behavior on border.color { ColorAnimation { duration: 140 } }
        }

        Row {
            id: pillRow
            x: 3
            y: 3
            height: parent.height - 6
            spacing: 2

            Repeater {
                id: pillRepeater
                model: pillTrack.allCategories

                Rectangle {
                    id: catPill
                    required property var modelData
                    required property int index
                    readonly property bool isSel: root.selectedFamily === modelData

                    height: parent.height
                    implicitWidth: pillText.implicitWidth + 14
                    radius: 6
                    color: !isSel && pillHover.hovered ? root.theme.bgHover : "transparent"

                    Behavior on color { ColorAnimation { duration: 120 } }

                    HoverHandler { id: pillHover }

                    Text {
                        id: pillText
                        anchors.centerIn: parent
                        text: catPill.modelData
                        font.family: root.font
                        font.pixelSize: Style.px(10)
                        font.bold: catPill.isSel
                        color: catPill.isSel ? root.theme.accentPrimary : root.theme.textSecondary

                        Behavior on color { ColorAnimation { duration: 120 } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.theme.previewIndex = -1;
                            root.selectedFamily = catPill.modelData;
                            if (catPill.modelData === "Wallpaper") {
                                const keys = root.theme.wallpaperThemes ? Object.keys(root.theme.wallpaperThemes) : [];
                                if (keys.length <= 1) {
                                    root.theme.setWallpaperMode();
                                }
                            }
                        }
                    }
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
