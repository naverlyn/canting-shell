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
    id: masterSwitchCard
    Layout.fillWidth: true
    height: 68
    radius: 12
    color: switchCardMouse.containsMouse ? root.theme.bgHover : root.theme.bgSurface
    border.color: switchCardMouse.containsMouse ? Qt.rgba(root.theme.accentPrimary.r, root.theme.accentPrimary.g, root.theme.accentPrimary.b, 0.4) : root.theme.bgBorder
    border.width: 1

    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on border.color { ColorAnimation { duration: 120 } }

    MouseArea {
        id: switchCardMouse
        anchors.fill: parent
        z: 10
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.setAnimationsEnabled(!root.animationsEnabled)
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 18
        spacing: 14

        ColumnLayout {
            spacing: 2
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter

            RowLayout {
                spacing: 8
                Text {
                    text: "Enable Compositor Animations"
                    font.family: root.font
                    font.pixelSize: Style.px(13)
                    font.bold: true
                    color: root.theme.textPrimary
                }
            }

            Text {
                text: "Global Master Switch: controls whether Hyprland plays animations for windows, workspaces, and fades globally"
                font.family: root.font
                font.pixelSize: Style.px(11)
                color: root.theme.textSecondary
            }
        }

        // Modern Toggle Switch
        SwitchToggle {
            width: 48
            height: 26
            implicitWidth: 48
            implicitHeight: 26
            checked: root.animationsEnabled
            interactive: false
        }
    }
}
