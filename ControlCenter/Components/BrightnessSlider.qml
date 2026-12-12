import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."
import "../../ThemeSwitcher"
import "../../utils"

Rectangle {
    id: root

    property var theme: Theme
    property string font: (theme && theme.fontFamily) ? theme.fontFamily : "Lato Nerd Font"
    readonly property int currentBrightness: BrightnessService.percent
    readonly property bool hasBacklightDevice: BrightnessService.hasBacklight

    width: parent ? parent.width : 300
    height: brightnessCol.implicitHeight + 24
    implicitHeight: height
    implicitWidth: 300
    radius: 10
    color: Qt.rgba(root.theme.textPrimary.r, root.theme.textPrimary.g, root.theme.textPrimary.b, 0.05)
    border.color: root.theme.bgBorder
    border.width: 1

    function setBrightness(percent) {
        BrightnessService.setPercent(percent);
    }

    function refresh() {
        BrightnessService.refresh();
    }

    Component.onCompleted: {
        root.refresh();
    }

    Connections {
        target: (typeof controlCenter !== "undefined") ? controlCenter : null
        function onRefreshRequested() { root.refresh(); }
    }

    ColumnLayout {
        id: brightnessCol
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 12
        }
        spacing: 10

        Text {
            text: "Brightness"
            font.family: root.font
            font.pixelSize: 12
            font.bold: true
            color: root.theme.textPrimary
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            // Brightness Icon
            Rectangle {
                width: 28; height: 28; radius: 7
                color: Qt.rgba(root.theme.textPrimary.r, root.theme.textPrimary.g, root.theme.textPrimary.b, 0.06)

                Text {
                    anchors.centerIn: parent
                    text: "󰃠"
                    font.family: root.font
                    font.pixelSize: 15
                    color: root.theme.textPrimary
                }
            }

            // Brightness Slider
            Rectangle {
                id: sliderBg
                Layout.fillWidth: true
                height: 8
                radius: 4
                color: Qt.rgba(root.theme.textPrimary.r, root.theme.textPrimary.g, root.theme.textPrimary.b, 0.18)

                Rectangle {
                    id: sliderFill
                    height: parent.height
                    radius: 4
                    width: Math.min(parent.width, parent.width * (root.currentBrightness / 100.0))
                    color: root.theme.accentPrimary
                    Behavior on width {
                        enabled: !sliderMouse.pressed
                        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                    }
                }

                Rectangle {
                    width: 14; height: 14; radius: 7
                    y: (parent.height - height) / 2
                    x: Math.max(0, Math.min(sliderBg.width - width, sliderFill.width - (width / 2)))
                    color: root.theme.textPrimary
                }

                MouseArea {
                    id: sliderMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (mouse) => updateBrightness(mouse.x, width)
                    onPositionChanged: (mouse) => { if (pressed) updateBrightness(mouse.x, width) }

                    function updateBrightness(mouseX, totalWidth) {
                        const percent = Math.max(0, Math.min(100, Math.round((mouseX / totalWidth) * 100)));
                        root.currentBrightness = percent;
                        root.setBrightness(percent);
                    }
                }
            }

            // Percentage
            Text {
                text: root.currentBrightness + "%"
                font.family: root.font
                font.pixelSize: 11
                font.bold: true
                color: root.theme.textSecondary
                Layout.preferredWidth: 36
                horizontalAlignment: Text.AlignRight
                Layout.alignment: Qt.AlignVCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
