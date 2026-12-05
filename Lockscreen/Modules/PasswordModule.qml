import QtQuick
import QtQuick.Layouts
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
    readonly property color resolvedOuter: ColorUtils.resolveColorToken(theme, LockscreenConfig.input_outer_color, theme.accentPrimary)
    readonly property color resolvedInner: ColorUtils.resolveColorToken(theme, LockscreenConfig.input_inner_color, theme.bgSurface)
    readonly property color resolvedFontCol: ColorUtils.resolveColorToken(theme, LockscreenConfig.input_font_color, theme.textPrimary)

    readonly property real inputW: Math.max(90, Math.round((LockscreenConfig.input_width || 250) * sFactor))
    readonly property real inputH: Math.max(22, Math.round((LockscreenConfig.input_height || 60) * sFactor))
    readonly property real borderW: Math.max(1, Math.round((LockscreenConfig.input_outline_thickness !== undefined ? LockscreenConfig.input_outline_thickness : 3) * sFactor))

    implicitWidth: inputW + Math.round(8 * sFactor)
    implicitHeight: inputH + Math.round(8 * sFactor)

    Rectangle {
        id: pwdBox
        anchors.centerIn: parent
        width: root.inputW
        height: root.inputH
        radius: Math.min(height / 2, Math.round(LockscreenConfig.input_radius * root.sFactor))
        clip: true
        color: Qt.rgba(root.resolvedInner.r, root.resolvedInner.g, root.resolvedInner.b, 0.82)
        border.width: root.borderW
        border.color: root.resolvedOuter

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Math.max(8, Math.round(Math.max(14 * root.sFactor, pwdBox.radius * 0.65)))
            anchors.rightMargin: Math.max(8, Math.round(Math.max(14 * root.sFactor, pwdBox.radius * 0.65)))
            spacing: Math.max(4, Math.round(8 * root.sFactor))

            Text {
                text: "󰌾"
                color: root.resolvedOuter
                font.family: root.font
                font.pixelSize: Math.max(8, Math.round(14 * root.sFactor))
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: LockscreenConfig.input_placeholder || "Input Password..."
                color: root.resolvedFontCol
                opacity: 0.72
                font.family: root.font
                font.pixelSize: Math.max(8, Math.round(14 * root.sFactor))
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
