import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import ".."
import "../../utils/ColorUtils.js" as ColorUtils
import "../../ThemeSwitcher"

Item {
    id: root
    property var theme: Theme
    property string font: (theme && theme.fontFamily) ? theme.fontFamily : "Lato Nerd Font"
    property var moduleData: ({})
    property bool previewMode: false
    property real scaleFactor: 1.0

    readonly property real sFactor: scaleFactor
    readonly property string resolvedColor: ColorUtils.resolveThemeColor(
        (moduleData && moduleData.color) ? moduleData.color : "$accent",
        theme,
        theme ? theme.accentPrimary : "#7aa2f7"
    )
    readonly property string resolvedInner: ColorUtils.resolveThemeColor(LockscreenConfig.input_inner_color, theme, theme.bgSurface)
    readonly property string username: Quickshell.env("USER") || "User"
    readonly property real avatarSize: Math.max(40, Math.round(96 * sFactor))

    implicitWidth: Math.max(avatarSize + Math.round(16 * sFactor), userNameTxt.implicitWidth + Math.round(16 * sFactor))
    implicitHeight: col.implicitHeight + Math.round(8 * sFactor)

    ColumnLayout {
        id: col
        anchors.centerIn: parent
        spacing: Math.max(4, Math.round(10 * root.sFactor))

        // Circular Avatar Frame
        Item {
            Layout.alignment: Qt.AlignHCenter
            width: root.avatarSize
            height: root.avatarSize

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: root.resolvedInner
                border.width: Math.max(1.5, Math.round(3 * root.sFactor))
                border.color: root.resolvedColor

                Image {
                    id: faceImg
                    anchors.fill: parent
                    anchors.margins: Math.max(1, Math.round(2 * root.sFactor))
                    source: LockscreenConfig.faceIconPath !== "" ? ("file://" + LockscreenConfig.faceIconPath) : ""
                    fillMode: Image.PreserveAspectCrop
                    cache: false
                    smooth: true
                    visible: false
                }

                Item {
                    id: faceImgMask
                    anchors.fill: faceImg
                    layer.enabled: true
                    visible: false

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: "#ffffff"
                    }
                }

                MultiEffect {
                    anchors.fill: faceImg
                    visible: faceImg.status === Image.Ready
                    source: faceImg
                    maskEnabled: true
                    maskSource: faceImgMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0
                }

                Text {
                    anchors.centerIn: parent
                    visible: faceImg.status !== Image.Ready
                    text: "󰀉"
                    font.family: root.font
                    font.pixelSize: Math.max(16, Math.round(42 * root.sFactor))
                    color: root.resolvedColor
                }
            }
        }

        Text {
            id: userNameTxt
            Layout.alignment: Qt.AlignHCenter
            text: root.username
            color: root.theme.textPrimary
            font.family: root.font
            font.pixelSize: Math.max(10, Math.round(20 * root.sFactor))
            font.bold: true
        }
    }
}
