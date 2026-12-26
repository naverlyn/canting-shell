pragma Singleton
import QtQuick
import "../../../ThemeSwitcher"
import "../../../utils/ColorUtils.js" as ColorUtils

// Shared look-and-feel for all Settings widgets in this folder.
QtObject {
    readonly property var theme: Theme
    // Emitted by Common widgets with announce:true or pages via Style.notify(); shown by SettingsApp's global ToastBanner.
    signal toast(string msg)
    signal toastStatus(string msg, bool warn)

    function notify(msg, warn) {
        toastStatus(String(msg || ""), Boolean(warn));
    }

    readonly property string font: (theme && theme.fontFamily) ? theme.fontFamily : "Lato Nerd Font"
    readonly property string monoFont: (theme && theme.monoFont) ? theme.monoFont : "JetBrainsMono Nerd Font"
    readonly property real fontScale: (theme && theme.fontScale !== undefined) ? theme.fontScale : 1.0
    readonly property real letterSpacing: (theme && theme.letterSpacing !== undefined) ? theme.letterSpacing : 0.0
    readonly property bool boldHeadings: (theme && theme.boldHeadings !== undefined) ? theme.boldHeadings : true
    readonly property int fontWeightEnum: (theme && theme.fontWeightEnum !== undefined) ? theme.fontWeightEnum : Font.Normal
    readonly property int fontHintingEnum: (theme && theme.fontHintingEnum !== undefined) ? theme.fontHintingEnum : Font.PreferDefaultHinting
    readonly property bool fontAntialiasing: (theme && theme.fontAntialiasing !== undefined) ? theme.fontAntialiasing : true
    readonly property int fontRenderTypeEnum: (theme && theme.fontRenderTypeEnum !== undefined) ? theme.fontRenderTypeEnum : Text.QtRendering

    // Standard layout & motion tokens
    readonly property int cardRadius: 12
    readonly property int controlRadius: 8
    readonly property int smallRadius: 6
    readonly property int sectionSpacing: 16
    readonly property int rowSpacing: 12
    readonly property int cardPadding: 14
    readonly property int animFast: 120
    readonly property int animNormal: 160
    readonly property int animSlow: 220

    function px(baseSize) {
        return Math.max(8, Math.round((Number(baseSize) || 12) * fontScale));
    }

    function withAlpha(col, alpha) {
        return ColorUtils.withAlpha(col, alpha);
    }

    function findSettingsBounds(item) {
        let p = item ? item.parent : null;
        while (p) {
            if (p.isSettingsWinCard === true) return p;
            p = p.parent;
        }
        return null;
    }

    function shouldFlipPopupUp(anchor, popupH, gap) {
        if (!anchor) return false;
        const bounds = findSettingsBounds(anchor);
        if (!bounds) return false;
        const g = (gap !== undefined) ? gap : 4;
        const pt = anchor.mapToItem(bounds, 0, 0);
        const h = Math.max(40, Number(popupH) || 200);
        const spaceBelow = Math.max(0, bounds.height - (pt.y + anchor.height + g) - 10);
        const spaceAbove = Math.max(0, pt.y - g - 10);
        return (spaceBelow < h) && (spaceAbove > spaceBelow);
    }
}
