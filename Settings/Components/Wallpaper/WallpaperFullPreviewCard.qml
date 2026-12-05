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

Rectangle {
    id: previewCardRoot
    required property var root
    anchors.fill: parent
    color: Qt.rgba(0, 0, 0, 0.88)
    visible: root.previewPath !== ""
    z: 99

    MouseArea {
        anchors.fill: parent
        onClicked: root.previewPath = ""
    }

    // Preview Content Container
    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width * 0.88
        height: parent.height * 0.88
        spacing: 12

        // Preview Image
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 12
            color: "transparent"
            clip: true

            Image {
                anchors.fill: parent
                source: root.previewPath !== "" ? ("file://" + root.previewPath) : ""
                sourceSize.width: 1920
                sourceSize.height: 1080
                cache: false
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }
        }

        // Bottom Bar Container
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10

            // Row 1: Filename / Path & Wallpaper Type Selector
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: root.extractFilename(root.previewPath)
                        font.family: root.font
                        font.pixelSize: Style.px(14)
                        font.bold: true
                        color: root.theme.textPrimary
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        text: root.previewPath
                        font.family: root.font
                        font.pixelSize: Style.px(10)
                        color: Qt.rgba(1, 1, 1, 0.6)
                        elide: Text.ElideMiddle
                        Layout.fillWidth: true
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                ActionButton {
                    label: "Close"
                    onClicked: root.previewPath = ""
                }

                Item { Layout.fillWidth: true }

                ActionButton {
                    label: WallpaperService.hasMultipleMonitors
                        ? "Set Primary (" + WallpaperService.displayAName + ")"
                        : "Set Wallpaper"
                    primary: !WallpaperService.hasMultipleMonitors
                    onClicked: {
                        WallpaperService.setWallpaper(root.previewPath, WallpaperService.hasMultipleMonitors ? "primary" : "all", WallpaperService.resizeMode);
                        root.previewPath = "";
                    }
                }

                ActionButton {
                    visible: WallpaperService.hasMultipleMonitors
                    label: "Set Secondary (" + WallpaperService.displayBName + ")"
                    onClicked: {
                        WallpaperService.setWallpaper(root.previewPath, "secondary", WallpaperService.resizeMode);
                        root.previewPath = "";
                    }
                }

                ActionButton {
                    visible: WallpaperService.hasMultipleMonitors
                    label: "Apply to All Displays"
                    primary: true
                    onClicked: {
                        WallpaperService.setWallpaper(root.previewPath, "all", WallpaperService.resizeMode);
                        root.previewPath = "";
                    }
                }
            }
        }
    }
}
