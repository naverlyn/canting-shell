import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../Lockscreen"

RowLayout {
    id: root

    required property var theme
    required property string font
    required property string userName
    required property string uptimeText

    signal closeRequested()

    Layout.fillWidth: true
    spacing: 12

    Item {
        width: 38
        height: 38

        Rectangle {
            anchors.fill: parent
            radius: 19
            visible: LockscreenConfig.faceIconPath === "" || faceImg.status !== Image.Ready
            color: Qt.rgba(root.theme.accentPrimary.r, root.theme.accentPrimary.g, root.theme.accentPrimary.b, 0.16)
            border.width: 1
            border.color: Qt.rgba(root.theme.accentPrimary.r, root.theme.accentPrimary.g, root.theme.accentPrimary.b, 0.45)

            Text {
                anchors.centerIn: parent
                text: root.userName.charAt(0).toUpperCase()
                font.family: root.font
                font.pixelSize: 16
                font.bold: true
                color: root.theme.accentPrimary
            }
        }

        Item {
            anchors.fill: parent
            visible: LockscreenConfig.faceIconPath !== ""

            Image {
                id: faceImg
                anchors.fill: parent
                source: LockscreenConfig.faceIconPath !== "" ? ("file://" + LockscreenConfig.faceIconPath) : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 120
                sourceSize.height: 120
                smooth: true
                mipmap: true
                asynchronous: true
                layer.enabled: true
                layer.smooth: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: faceCircleMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0
                }
            }

            Item {
                id: faceCircleMask
                anchors.fill: parent
                layer.enabled: true
                layer.smooth: true
                layer.samples: 4
                visible: false

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "#ffffff"
                    antialiasing: true
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: 19
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(root.theme.accentPrimary.r, root.theme.accentPrimary.g, root.theme.accentPrimary.b, 0.45)
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Text {
            text: "Session & Power"
            font.family: root.font
            font.pixelSize: 16
            font.bold: true
            color: root.theme.textPrimary
        }

        Text {
            text: root.uptimeText !== ""
                ? (root.userName + "  •  up " + root.uptimeText)
                : root.userName
            font.family: root.font
            font.pixelSize: 12
            color: root.theme.textSecondary
            maximumLineCount: 1
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
    }

    Rectangle {
        width: 30
        height: 30
        radius: 15
        color: closeMouse.containsMouse ? root.theme.bgHover : root.theme.bgSurface
        border.width: 1
        border.color: root.theme.bgBorder
        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            anchors.centerIn: parent
            text: ""
            font.family: root.font
            font.pixelSize: 14
            color: root.theme.textSecondary
        }

        MouseArea {
            id: closeMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.closeRequested()
        }
    }
}
