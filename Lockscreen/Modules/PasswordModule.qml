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
    readonly property string resolvedOuter: ColorUtils.resolveThemeColor(LockscreenConfig.input_outer_color, theme, theme.accentPrimary)
    readonly property string resolvedInner: ColorUtils.resolveThemeColor(LockscreenConfig.input_inner_color, theme, theme.bgSurface)
    readonly property string resolvedFontCol: ColorUtils.resolveThemeColor(LockscreenConfig.input_font_color, theme, theme.textPrimary)

    readonly property real inputW: Math.max(90, Math.round((LockscreenConfig.input_width || 250) * sFactor))
    readonly property real inputH: Math.max(22, Math.round((LockscreenConfig.input_height || 60) * sFactor))
    readonly property real borderW: Math.max(1, Math.round((LockscreenConfig.input_outline_thickness !== undefined ? LockscreenConfig.input_outline_thickness : 3) * sFactor))

    implicitWidth: inputW + Math.round(8 * sFactor)
    implicitHeight: inputH + Math.round(8 * sFactor)

    Rectangle {
        anchors.centerIn: parent
        width: root.inputW
        height: root.inputH
        radius: height / 2
        color: root.resolvedInner
        border.width: root.borderW
        border.color: root.resolvedOuter

        Text {
            anchors.centerIn: parent
            text: LockscreenConfig.input_placeholder || "Input Password..."
            color: root.resolvedFontCol
            opacity: 0.72
            font.family: root.font
            font.pixelSize: Math.max(8, Math.round(15 * root.sFactor))
            elide: Text.ElideRight
        }
    }
}
