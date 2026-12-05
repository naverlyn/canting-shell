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
    readonly property bool showAvatar: (moduleData && moduleData.showAvatar !== undefined) ? Boolean(moduleData.showAvatar) : true
    readonly property bool showUsername: (moduleData && moduleData.showUsername !== undefined) ? Boolean(moduleData.showUsername) : true
    readonly property string usernamePos: (moduleData && moduleData.usernamePosition) ? String(moduleData.usernamePosition) : "below"
    readonly property bool isHorizontal: usernamePos === "left" || usernamePos === "right"
    readonly property bool showCard: (moduleData && moduleData.showCard !== undefined) ? Boolean(moduleData.showCard) : false

    readonly property color resolvedColor: ColorUtils.resolveColorToken(
        theme,
        (moduleData && moduleData.color) ? moduleData.color : "$accent",
        theme ? theme.accentPrimary : "#7aa2f7"
    )
    readonly property color resolvedInner: ColorUtils.resolveColorToken(theme, LockscreenConfig.input_inner_color, theme.bgSurface)
    readonly property string username: Quickshell.env("USER") || "User"

    readonly property real baseAvatarSize: (moduleData && moduleData.avatarSize !== undefined) ? Number(moduleData.avatarSize) : 96
    readonly property real avatarSize: Math.max(24, Math.round(baseAvatarSize * sFactor))
    readonly property real baseFontSize: (moduleData && moduleData.fontSize !== undefined && Number(moduleData.fontSize) > 0) ? Number(moduleData.fontSize) : 20
    readonly property real textPixelSize: Math.max(9, Math.round(baseFontSize * sFactor))
    readonly property real padX: showCard ? Math.max(8, Math.round(16 * sFactor)) : Math.round(8 * sFactor)
    readonly property real padY: showCard ? Math.max(6, Math.round(12 * sFactor)) : Math.round(6 * sFactor)

    implicitWidth: Math.max(24, contentGrid.implicitWidth + padX * 2)
    implicitHeight: Math.max(24, contentGrid.implicitHeight + padY * 2)

    Rectangle {
        anchors.fill: parent
        visible: root.showCard
        radius: Math.max(6, Math.round(14 * root.sFactor))
        color: Qt.rgba(root.theme.bgSurface.r, root.theme.bgSurface.g, root.theme.bgSurface.b, 0.78)
        border.color: root.theme.bgBorder
        border.width: 1
    }

    GridLayout {
        id: contentGrid
        anchors.centerIn: parent
        columns: root.isHorizontal ? 2 : 1
        rowSpacing: Math.max(4, Math.round(10 * root.sFactor))
        columnSpacing: Math.max(6, Math.round(12 * root.sFactor))

        // Username BEFORE avatar (when "above" or "left")
        Text {
            visible: root.showUsername && (root.usernamePos === "above" || root.usernamePos === "left")
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            text: root.username
            color: root.theme.textPrimary
            font.family: root.font
            font.pixelSize: root.textPixelSize
            font.bold: true
        }

        // Circular Avatar Frame
        Item {
            visible: root.showAvatar
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            Layout.preferredWidth: root.avatarSize
            Layout.preferredHeight: root.avatarSize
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
                    font.pixelSize: Math.max(14, Math.round(root.avatarSize * 0.44))
                    color: root.resolvedColor
                }
            }
        }

        // Username AFTER avatar (when "below" or "right")
        Text {
            visible: root.showUsername && (root.usernamePos === "below" || root.usernamePos === "right")
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            text: root.username
            color: root.theme.textPrimary
            font.family: root.font
            font.pixelSize: root.textPixelSize
            font.bold: true
        }
    }
}
