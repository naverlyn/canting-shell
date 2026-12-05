import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"
import ".."

Rectangle {
    required property var root
    id: listContainer
    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.minimumHeight: 180
    radius: 10
    color: root.theme.bgSurface
    border.color: root.theme.bgBorder
    border.width: 1
    clip: true

    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on border.color { ColorAnimation { duration: 150 } }

    HoverHandler {
        id: listHover
        onHoveredChanged: {
            if (!hovered) {
                previewResetTimer.restart();
            }
        }
    }

    Timer {
        id: previewResetTimer
        interval: 150
        repeat: false
        onTriggered: {
            if (!listHover.hovered) {
                root.theme.previewIndex = -1;
            }
        }
    }

    Connections {
        target: root
        function onSelectedFamilyChanged() {
            themeList.contentY = 0;
            listSwitchAnim.restart();
        }
    }

    ParallelAnimation {
        id: listSwitchAnim
        NumberAnimation { target: themeList; property: "opacity"; from: 0.25; to: 1.0; duration: 160; easing.type: Easing.OutCubic }
        NumberAnimation { target: listSlideTransform; property: "y"; from: 8; to: 0; duration: 180; easing.type: Easing.OutCubic }
    }

    ListView {
        id: themeList
        anchors.fill: parent
        anchors.margins: 4
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        spacing: 2
        model: root.filteredThemes
        transform: Translate { id: listSlideTransform; y: 0 }

        ScrollBar.vertical: ScrollBar {
            active: true
            policy: ScrollBar.AsNeeded
            contentItem: Rectangle {
                implicitWidth: 4
                radius: 2
                color: root.theme.bgBorder
            }
        }

        delegate: Rectangle {
            id: delegateRoot
            required property var modelData
            required property int index

            width: ListView.view.width - 6
            height: 40
            radius: 8

            readonly property bool isSelected: modelData.data.family === "Wallpaper"
                ? (root.theme.wallpaperMode && (
                    (root.theme.activeWallpaperKey !== "" && root.theme.activeWallpaperKey === (modelData.data.display || modelData.data.key))
                    || (root.theme.activeWallpaperKey === "" && root.theme.wallpaperTheme && root.theme.wallpaperTheme.name === modelData.data.name)
                  ))
                : (!root.theme.wallpaperMode && root.theme.currentIndex === modelData.originalIndex)
            readonly property bool isPreviewing: root.theme.previewIndex === modelData.originalIndex

            color: isPreviewing
                   ? root.theme.bgHover
                   : (isSelected
                      ? root.theme.bgSelected
                      : (hoverArea.containsMouse ? root.theme.bgHover : "transparent"))

            Behavior on color { ColorAnimation { duration: 80 } }

            // Indicator bar on left edge
            Rectangle {
                width: 3
                height: 20
                radius: 2
                color: root.theme.accentPrimary
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                visible: isSelected || isPreviewing
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 8
                z: 1

                // Theme name
                Text {
                    text: delegateRoot.modelData.data.name
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    font.bold: isSelected || isPreviewing
                    color: (isSelected || isPreviewing) ? root.theme.textPrimary : root.theme.textSecondary
                    Layout.alignment: Qt.AlignVCenter
                    elide: Text.ElideRight
                    Layout.maximumWidth: 220
                }

                // Family tag
                Rectangle {
                    height: 16
                    radius: 4
                    implicitWidth: famTag.implicitWidth + 8
                    color: root.theme.bgBase
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        id: famTag
                        anchors.centerIn: parent
                        text: delegateRoot.modelData.data.family
                        font.family: root.font
                        font.pixelSize: Style.px(9)
                        color: root.theme.textMuted
                    }
                }

                Item { Layout.fillWidth: true }

                // Edit & Delete for Custom Themes
                MiniIconButton {
                    visible: delegateRoot.modelData.data.family === "Custom"
                    z: 2
                    iconText: "󰏫"
                    onClicked: {
                        previewResetTimer.stop();
                        root.theme.previewIndex = -1;
                        root.openEditThemeModal(delegateRoot.modelData.data);
                    }
                }

                MiniIconButton {
                    visible: delegateRoot.modelData.data.family === "Custom"
                    z: 2
                    iconText: "󰆴"
                    dangerHover: true
                    onClicked: {
                        previewResetTimer.stop();
                        root.theme.previewIndex = -1;
                        root.theme.deleteCustomTheme(delegateRoot.modelData.data.name);
                        Style.notify("Deleted custom theme " + delegateRoot.modelData.data.name);
                    }
                }

                // Color swatches preview
                Row {
                    spacing: 5
                    Layout.alignment: Qt.AlignVCenter

                    Repeater {
                        model: [
                            delegateRoot.modelData.data.bgBase,
                            delegateRoot.modelData.data.accentPrimary,
                            delegateRoot.modelData.data.accentGreen,
                            delegateRoot.modelData.data.accentOrange,
                            delegateRoot.modelData.data.accentRed
                        ]

                        Rectangle {
                            required property var modelData
                            width: 12
                            height: 12
                            radius: 6
                            color: modelData
                            border.color: root.theme.bgBorder
                            border.width: 1
                        }
                    }
                }

                // Fixed-width checkmark slot so swatches always align
                Item {
                    width: 22
                    height: 22
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        anchors.centerIn: parent
                        text: "󰄬"
                        font.family: root.font
                        font.pixelSize: Style.px(13)
                        font.bold: true
                        color: root.theme.accentGreen
                        visible: isSelected
                    }
                }
            }

            MouseArea {
                id: hoverArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onEntered: {
                    previewResetTimer.stop();
                    root.theme.previewIndex = delegateRoot.modelData.originalIndex;
                }
                onClicked: {
                    previewResetTimer.stop();
                    root.theme.previewIndex = -1;
                    root.theme.setTheme(delegateRoot.modelData.originalIndex);
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: "No themes found matching \"" + root.searchText + "\""
            font.family: root.font
            font.pixelSize: Style.px(12)
            color: root.theme.textMuted
            visible: themeList.count === 0
        }
    }
}
