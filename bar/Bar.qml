import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Widgets
import QtQuick.Controls
import Quickshell.Services.SystemTray
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.Notifications
import QtQuick.Effects
import "../ControlCenter"
import "./Components"
import "./DynamicIsland"
import "./Widgets"
import "../utils"
import "../utils/ColorUtils.js" as ColorUtils
import "../ThemeSwitcher"

Scope {
  id: root
  property var theme: Theme
  property string font: (root.theme && root.theme.fontFamily) ? root.theme.fontFamily : "Lato Nerd Font"
  property bool barVisible: true
  property var activePopupData: null

  function withAlpha(col, alpha) {
    return ColorUtils.withAlpha(col, alpha);
  }

  function resolveThemeSpec(spec, fallbackColor) {
    return ColorUtils.resolveThemeSpec(root.theme, spec, fallbackColor);
  }

  function _barMatchesScreen(b, screenIdx) {
    if (!b || b.enabled === false) return null;
    const isPrim = BarConfig.isPrimaryScreenIndex(screenIdx);
    const scr = (Quickshell.screens && Quickshell.screens.length > screenIdx) ? Quickshell.screens[screenIdx] : null;
    const scrName = (scr && scr.name) ? String(scr.name) : ("screen_" + screenIdx);
    const bTarget = b.displayTarget || (b.allMonitors ? "all" : "primary");
    if (bTarget === "primary" && !isPrim) return null;
    if (bTarget === "secondary" && isPrim) return null;
    if (bTarget !== "all" && bTarget !== "primary" && bTarget !== "secondary" && bTarget !== scrName) return null;
    const effectivePos = (!isPrim && bTarget === "all" && b.secondaryPosition) ? b.secondaryPosition : (b.position || "top");
    const effectiveFloating = (!isPrim && bTarget === "all" && b.secondaryFloating !== undefined) ? Boolean(b.secondaryFloating) : Boolean(b.floating);
    const effectiveDashed = (!isPrim && bTarget === "all" && b.secondaryDashed !== undefined) ? Boolean(b.secondaryDashed) : Boolean(b.dashed);
    const effectiveDI = ((!isPrim && bTarget === "all" && b.secondaryDynamicIsland !== undefined) ? Boolean(b.secondaryDynamicIsland) : Boolean(b.dynamicIsland)) && effectivePos === "top";
    return { pos: effectivePos, floating: effectiveFloating || effectiveDashed || effectiveDI, height: b.barHeight || 32 };
  }

  function hasBarOnScreen(screenIdx) {
    const list = BarConfig.bars || [];
    let anyEnabled = false;
    for (let i = 0; i < list.length; i++) {
      const b = list[i];
      if (!b || b.enabled === false) continue;
      anyEnabled = true;
      if (_barMatchesScreen(b, screenIdx) !== null) return true;
    }
    return !anyEnabled;
  }

  function isFloatingBarActive(pos, currentBarId, screenIdx) {
    const list = BarConfig.bars || [];
    for (let i = 0; i < list.length; i++) {
      const b = list[i];
      if (!b || b.enabled === false) continue;
      const bid = (b.id !== undefined && b.id !== null) ? String(b.id) : ("bar_" + (i + 1));
      if (currentBarId && bid === currentBarId) continue;
      if (screenIdx !== undefined) {
        const info = _barMatchesScreen(b, screenIdx);
        if (info && info.pos === pos && info.floating) return true;
        continue;
      }
      if ((b.position || "top") === pos && (Boolean(b.floating) || Boolean(b.dashed) || (Boolean(b.dynamicIsland) && (b.position || "top") === "top"))) return true;
    }
    return false;
  }

  function isDockedBarActive(pos, currentBarId, screenIdx) {
    const list = BarConfig.bars || [];
    for (let i = 0; i < list.length; i++) {
      const b = list[i];
      if (!b || b.enabled === false) continue;
      const bid = (b.id !== undefined && b.id !== null) ? String(b.id) : ("bar_" + (i + 1));
      if (currentBarId && bid === currentBarId) continue;
      if (screenIdx !== undefined) {
        const info = _barMatchesScreen(b, screenIdx);
        if (info && info.pos === pos && !info.floating) {
          return true;
        }
        continue;
      }
      if ((b.position || "top") === pos && !Boolean(b.floating) && !Boolean(b.dashed) && !(Boolean(b.dynamicIsland) && (b.position || "top") === "top")) {
        return true;
      }
    }
    return false;
  }

  function getDockedBarThickness(pos, currentBarId, screenIdx) {
    const list = BarConfig.bars || [];
    for (let i = 0; i < list.length; i++) {
      const b = list[i];
      if (!b || b.enabled === false) continue;
      const bid = (b.id !== undefined && b.id !== null) ? String(b.id) : ("bar_" + (i + 1));
      if (currentBarId && bid === currentBarId) continue;
      if (screenIdx !== undefined) {
        const info = _barMatchesScreen(b, screenIdx);
        if (info && info.pos === pos && !info.floating) {
          return info.height;
        }
        continue;
      }
      const p = b.position || "top";
      if (p === pos && !Boolean(b.floating) && !Boolean(b.dashed) && !(Boolean(b.dynamicIsland) && p === "top")) {
        return b.barHeight || 32;
      }
    }
    return 0;
  }

  // MPRIS active player
  property var activePlayer: {
    const players = Mpris.players.values;
    if (!players || players.length === 0) return null;
    for (const p of players) {
      if (p.playbackState === MprisPlaybackState.Playing) return p;
    }
    return players[0];
  }

  IpcHandler {
    target: "bar"
    function toggle() { root.barVisible = !root.barVisible; }
  }

  PwObjectTracker {
    objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource].filter(Boolean)
  }

  // Brightness state (shared singleton)
  readonly property real brightnessValue: BrightnessService.value
  readonly property real brightnessMax: BrightnessService.maxBrightness

  Variants {
    model: BarConfig.barIds

    Scope {
      id: barInstanceScope
      required property string modelData
      readonly property string currentBarId: String(modelData || "")
      readonly property var currentBarData: {
        void BarConfig.panelsRevision;
        const bList = BarConfig.bars || [];
        for (let i = 0; i < bList.length; i++) {
          if (bList[i] && String(bList[i].id) === barInstanceScope.currentBarId) {
            return bList[i];
          }
        }
        return (bList.length > 0 && bList[0]) ? bList[0] : {};
      }
      readonly property var barCfg: currentBarData
      readonly property string barPos: barCfg.position || "top"
      readonly property bool isVert: barPos === "left" || barPos === "right"
      readonly property int barThickness: barCfg.barHeight || 32
      readonly property bool isFloating: Boolean(barCfg.floating)
      readonly property bool isDashed: Boolean(barCfg.dashed)
      readonly property bool isDynamicIsland: Boolean(barCfg.dynamicIsland) && barPos === "top"
      readonly property real barAlpha: (barCfg.barOpacity !== undefined && barCfg.barOpacity !== null) ? Number(barCfg.barOpacity) : BarConfig.barOpacity
      readonly property int pillRadius: (barCfg.pillRadius !== undefined) ? Number(barCfg.pillRadius) : BarConfig.pillRadius
      readonly property int barRadius: (barCfg.barRadius !== undefined) ? Number(barCfg.barRadius) : BarConfig.barRadius
      readonly property int barMargin: (barCfg.barMargin !== undefined) ? Math.max(0, Number(barCfg.barMargin)) : Math.max(0, BarConfig.barMargin)
      readonly property real pillOpacity: (barCfg.pillOpacity !== undefined) ? Number(barCfg.pillOpacity) : BarConfig.pillOpacity
      readonly property bool hidePill: (barCfg.hidePill !== undefined) ? Boolean(barCfg.hidePill) : BarConfig.hidePill
      readonly property bool scaleWidgets: (barCfg.scaleWidgets !== undefined) ? Boolean(barCfg.scaleWidgets) : BarConfig.scaleWidgets
      readonly property var barPanels: barCfg.panels || []
      readonly property bool hasInnerCorners: (barCfg.innerCorners !== undefined ? Boolean(barCfg.innerCorners) : Boolean(BarConfig.innerCorners)) && !barInstanceScope.isFloating
      readonly property bool fluidCards: (barCfg.fluidCards !== undefined) ? Boolean(barCfg.fluidCards) : Boolean(BarConfig.fluidCards)
      readonly property int innerCornerRadius: 16
      readonly property string activeStyle: (barCfg.activeStyle !== undefined) ? String(barCfg.activeStyle) : (BarConfig.activeStyle || "pill")
      readonly property string barColorSpec: (barCfg.barColor !== undefined) ? String(barCfg.barColor) : (BarConfig.barColor || "")
      readonly property color resolvedBarColor: {
        const c = root.resolveThemeSpec(barColorSpec, root.theme.bgBase);
        return c ? c : root.theme.bgBase;
      }

      readonly property string displayTarget: (barCfg.displayTarget !== undefined && String(barCfg.displayTarget).trim() !== "") ? String(barCfg.displayTarget).trim() : (Boolean(barCfg.allMonitors) ? "all" : "primary")
      readonly property string secondaryMode: (barCfg.secondaryMode !== undefined && String(barCfg.secondaryMode).trim() !== "") ? String(barCfg.secondaryMode).trim() : (barCfg.blankOnSecondary ? "blank" : "custom")
      readonly property bool blankOnSecondary: (barCfg.blankOnSecondary !== undefined) ? Boolean(barCfg.blankOnSecondary) : (secondaryMode === "blank")
      readonly property var secondaryPanels: (barCfg.secondaryPanels && barCfg.secondaryPanels.length > 0) ? barCfg.secondaryPanels : BarConfig.defaultSecondaryPanels

      // Cached O(1) widget -> color spec map for this bar (recomputed only when removedWidgets or barCfg changes)
      readonly property var widgetColorSpecsMap: {
        const bId = (barCfg && barCfg.id) ? String(barCfg.id) : "bar_1";
        const prefix = "@color:" + bId + ":";
        const map = {};
        if (barCfg && barCfg.widgetColors) {
          const keys = Object.keys(barCfg.widgetColors);
          for (let k = 0; k < keys.length; k++) {
            const v = barCfg.widgetColors[keys[k]];
            if (v) map[keys[k]] = String(v).trim();
          }
        }
        const rem = BarConfig.removedWidgets || [];
        for (let i = 0; i < rem.length; i++) {
          const item = String(rem[i]);
          if (item.indexOf(prefix) === 0) {
            const rest = item.substring(prefix.length);
            const eq = rest.indexOf("=");
            if (eq > 0) {
              map[rest.substring(0, eq)] = rest.substring(eq + 1).trim();
            }
          }
        }
        return map;
      }



      Variants {
        model: (Quickshell.screens || []).filter(s => s && s.name && s.name !== "")

        Loader {
          id: barWindowLoader
          required property var modelData
          readonly property var screenModel: modelData
          property bool isReloading: false
          readonly property string trackedBarPos: barInstanceScope.barPos + "|" + String(barInstanceScope.barCfg.secondaryPosition || "")

          onTrackedBarPosChanged: {
            if (!active) return;
            isReloading = true;
            Qt.callLater(() => { isReloading = false; });
          }

          active: !isReloading
          sourceComponent: Component {
        PanelWindow {
          id: barWindow
          readonly property var modelData: barWindowLoader.screenModel
          screen: modelData

          readonly property int screenIndex: {
            const screens = Quickshell.screens || [];
            if (!modelData) return 0;
            for (let i = 0; i < screens.length; i++) {
              if (screens[i] === modelData || (screens[i] && screens[i].name && modelData.name && screens[i].name === modelData.name)) return i;
            }
            return 0;
          }
          readonly property bool isPrimaryScreen: BarConfig.isPrimaryScreenIndex(screenIndex)
          readonly property bool isSecondaryScreen: !isPrimaryScreen
          readonly property string screenName: (modelData && modelData.name) ? String(modelData.name) : ("Display " + (screenIndex + 1))

          readonly property bool hasDockedTop: root.isDockedBarActive("top", barInstanceScope.currentBarId, screenIndex)
          readonly property bool hasDockedBottom: root.isDockedBarActive("bottom", barInstanceScope.currentBarId, screenIndex)
          readonly property bool hasDockedLeft: root.isDockedBarActive("left", barInstanceScope.currentBarId, screenIndex)
          readonly property bool hasDockedRight: root.isDockedBarActive("right", barInstanceScope.currentBarId, screenIndex)

          readonly property int dockedTopH: root.getDockedBarThickness("top", barInstanceScope.currentBarId, screenIndex)
          readonly property int dockedBottomH: root.getDockedBarThickness("bottom", barInstanceScope.currentBarId, screenIndex)
          readonly property int dockedLeftW: root.getDockedBarThickness("left", barInstanceScope.currentBarId, screenIndex)
          readonly property int dockedRightW: root.getDockedBarThickness("right", barInstanceScope.currentBarId, screenIndex)

          readonly property bool hasFloatingTop: root.isFloatingBarActive("top", undefined, screenIndex)
          readonly property bool hasFloatingBottom: root.isFloatingBarActive("bottom", undefined, screenIndex)
          readonly property bool hasFloatingLeft: root.isFloatingBarActive("left", undefined, screenIndex)
          readonly property bool hasFloatingRight: root.isFloatingBarActive("right", undefined, screenIndex)
          readonly property bool hasAnyDockedScreenBar: barWindow.hasDockedTop || barWindow.hasDockedBottom || barWindow.hasDockedLeft || barWindow.hasDockedRight
          readonly property bool hasAnyFloatingScreenBar: barWindow.hasFloatingTop || barWindow.hasFloatingBottom || barWindow.hasFloatingLeft || barWindow.hasFloatingRight
          readonly property bool ignoreOtherExclusionForDocked: !barWindow.windowIsFloating && barWindow.hasAnyFloatingScreenBar
          readonly property bool effectiveScreenBorder: Boolean(BarConfig.screenBorder)

          readonly property int effectiveDockedLeft: barWindow.hasDockedLeft
            ? barWindow.dockedLeftW
            : ((barWindow.effectiveScreenBorder && !barWindow.hasFloatingLeft) ? BarConfig.screenBorderThickness : 0)
          readonly property int effectiveDockedRight: barWindow.hasDockedRight
            ? barWindow.dockedRightW
            : ((barWindow.effectiveScreenBorder && !barWindow.hasFloatingRight) ? BarConfig.screenBorderThickness : 0)
          readonly property int effectiveDockedTop: barWindow.hasDockedTop
            ? barWindow.dockedTopH
            : ((barWindow.effectiveScreenBorder && !barWindow.hasFloatingTop) ? BarConfig.screenBorderThickness : 0)
          readonly property int effectiveDockedBottom: barWindow.hasDockedBottom
            ? barWindow.dockedBottomH
            : ((barWindow.effectiveScreenBorder && !barWindow.hasFloatingBottom) ? BarConfig.screenBorderThickness : 0)

          readonly property int horizontalShrink: (barWindow.screen && barWindow.width > 0 && barWindow.width < barWindow.screen.width)
            ? Math.max(0, barWindow.screen.width - barWindow.width)
            : 0
          readonly property int verticalShrink: (barWindow.screen && barWindow.height > 0 && barWindow.height < barWindow.screen.height)
            ? Math.max(0, barWindow.screen.height - barWindow.height)
            : 0

          readonly property string target: barInstanceScope.displayTarget
          readonly property string secMode: barInstanceScope.secondaryMode
          readonly property bool blankSec: barInstanceScope.blankOnSecondary

          readonly property bool isScreenTargeted: {
            if (target === "all") {
              if (isPrimaryScreen) return true;
              return secMode !== "none";
            }
            if (target === "primary") return isPrimaryScreen;
            if (target === "secondary") return (Quickshell.screens && Quickshell.screens.length > 1) ? isSecondaryScreen : isPrimaryScreen;
            if (target === screenName || target === ("screen_" + screenIndex)) return true;
            return false;
          }

          readonly property bool isBlankBar: isSecondaryScreen && (target === "all") && (secMode === "blank" || blankSec)
          readonly property var effectivePanels: {
            void BarConfig.panelsRevision;
            if (isSecondaryScreen && target === "all") {
              if (secMode === "custom") {
                return (barInstanceScope.secondaryPanels && barInstanceScope.secondaryPanels.length > 0)
                  ? barInstanceScope.secondaryPanels
                  : BarConfig.defaultSecondaryPanels;
              } else if (secMode === "blank" || blankSec) {
                return [];
              }
              return barInstanceScope.barPanels || [];
            }
            return barInstanceScope.barPanels || [];
          }

          readonly property string windowBarPos: (isSecondaryScreen && target === "all" && barInstanceScope.barCfg.secondaryPosition)
            ? barInstanceScope.barCfg.secondaryPosition
            : barInstanceScope.barPos
          readonly property bool windowIsVert: windowBarPos === "left" || windowBarPos === "right"
          readonly property bool windowIsDynamicIsland: ((isSecondaryScreen && target === "all" && barInstanceScope.barCfg.secondaryDynamicIsland !== undefined)
            ? Boolean(barInstanceScope.barCfg.secondaryDynamicIsland)
            : barInstanceScope.isDynamicIsland) && windowBarPos === "top"
          readonly property bool windowIsDashed: ((isSecondaryScreen && target === "all" && barInstanceScope.barCfg.secondaryDashed !== undefined)
            ? Boolean(barInstanceScope.barCfg.secondaryDashed)
            : barInstanceScope.isDashed) || windowIsDynamicIsland
          readonly property bool windowIsFloating: ((isSecondaryScreen && target === "all" && barInstanceScope.barCfg.secondaryFloating !== undefined)
            ? Boolean(barInstanceScope.barCfg.secondaryFloating)
            : barInstanceScope.isFloating) || windowIsDashed
          readonly property string islandPosition: (barInstanceScope.barCfg && barInstanceScope.barCfg.islandPosition)
            ? String(barInstanceScope.barCfg.islandPosition)
            : BarConfig.islandPosition
          readonly property int islandPanelIndex: {
            if (!windowIsDynamicIsland) return -1;
            const n = effectivePanels ? effectivePanels.length : 0;
            if (n <= 0) return -1;
            if (islandPosition === "left") return 0;
            if (islandPosition === "right") return n - 1;
            return n >= 3 ? Math.floor(n / 2) : -1;
          }
          readonly property real dynamicIslandCompactWidth: (dynamicIslandLoader && dynamicIslandLoader.item) ? dynamicIslandLoader.item.compactWidthOut : 140
          readonly property bool barDropShadowEnabled: (barInstanceScope.barCfg && barInstanceScope.barCfg.barDropShadow !== undefined)
            ? Boolean(barInstanceScope.barCfg.barDropShadow)
            : Boolean(windowIsDynamicIsland)
          readonly property string barDropShadowTarget: (barInstanceScope.barCfg && barInstanceScope.barCfg.barDropShadowTarget)
            ? String(barInstanceScope.barCfg.barDropShadowTarget)
            : BarConfig.barDropShadowTarget
          readonly property int barDropShadowBlur: (barInstanceScope.barCfg && barInstanceScope.barCfg.barDropShadowBlur !== undefined)
            ? Math.max(4, Math.min(36, Number(barInstanceScope.barCfg.barDropShadowBlur)))
            : BarConfig.barDropShadowBlur
          readonly property real barDropShadowOpacity: (barInstanceScope.barCfg && barInstanceScope.barCfg.barDropShadowOpacity !== undefined)
            ? Math.max(0.05, Math.min(0.85, Number(barInstanceScope.barCfg.barDropShadowOpacity)))
            : BarConfig.barDropShadowOpacity
          readonly property int barDropShadowOffsetY: (barInstanceScope.barCfg && barInstanceScope.barCfg.barDropShadowOffsetY !== undefined)
            ? Math.max(0, Math.min(16, Number(barInstanceScope.barCfg.barDropShadowOffsetY)))
            : BarConfig.barDropShadowOffsetY
          readonly property string barDropShadowColorMode: (barInstanceScope.barCfg && barInstanceScope.barCfg.barDropShadowColorMode)
            ? String(barInstanceScope.barCfg.barDropShadowColorMode)
            : BarConfig.barDropShadowColorMode
          readonly property bool sideBarShadowActive: barDropShadowEnabled && windowIsFloating && (!windowIsDynamicIsland || barDropShadowTarget === "all")
          readonly property color resolvedBarShadowColor: {
            const base = (barDropShadowColorMode === "accent") ? root.theme.accentPrimary : Qt.rgba(0, 0, 0, 1);
            return Qt.rgba(base.r, base.g, base.b, barDropShadowOpacity);
          }
          readonly property int shadowPadBottom: (!windowIsVert && windowBarPos === "top" && sideBarShadowActive)
            ? (barDropShadowBlur + barDropShadowOffsetY + 10)
            : 0
          readonly property int visualBarThickness: barInstanceScope.barThickness
          readonly property string windowBarColorSpec: (isSecondaryScreen && target === "all" && barInstanceScope.barCfg.secondaryBarColor !== undefined)
            ? String(barInstanceScope.barCfg.secondaryBarColor)
            : barInstanceScope.barColorSpec
          readonly property color windowResolvedBarColor: {
            const c = root.resolveThemeSpec(windowBarColorSpec, root.theme.bgBase);
            return c ? c : root.theme.bgBase;
          }
          readonly property bool isDockedBar: !barWindow.windowIsFloating && !barWindow.windowIsDashed && !barWindow.windowIsDynamicIsland
          readonly property real frameOpacity: (BarConfig.screenFrameOpacity !== undefined && BarConfig.screenFrameOpacity !== null) ? Number(BarConfig.screenFrameOpacity) : 1.0
          readonly property real effectiveBarAlpha: isDockedBar ? Math.min(barInstanceScope.barAlpha, frameOpacity) : barInstanceScope.barAlpha
          readonly property color effectiveBarColor: Qt.rgba(barWindow.windowResolvedBarColor.r, barWindow.windowResolvedBarColor.g, barWindow.windowResolvedBarColor.b, effectiveBarAlpha)

          visible: root.barVisible && Boolean(barInstanceScope.barCfg.enabled) && isScreenTargeted

          anchors {
            top: barWindow.windowBarPos === "top" || barWindow.windowIsVert
            bottom: barWindow.windowBarPos === "bottom" || barWindow.windowIsVert
            left: barWindow.windowBarPos === "left" || !barWindow.windowIsVert
            right: barWindow.windowBarPos === "right" || !barWindow.windowIsVert
          }

          readonly property int edgeGap: barInstanceScope.barMargin
          readonly property int floatSideClearance: barWindow.effectiveScreenBorder ? Math.max(12, Number(BarConfig.screenBorderThickness || 4) + edgeGap) : 12
          readonly property int floatBorderEdgeClearance: barWindow.effectiveScreenBorder ? (Number(BarConfig.screenBorderThickness || 4) + edgeGap) : edgeGap
          readonly property bool innerCornersActive: Boolean(BarConfig.innerCorners)
          readonly property int floatTopClearance: barWindow.windowIsVert
            ? ((barWindow.hasDockedTop ? barWindow.dockedTopH : 0) + ((barWindow.hasDockedTop && barWindow.innerCornersActive) ? (barInstanceScope.innerCornerRadius + 6) : 12))
            : (barWindow.windowBarPos === "top"
              ? (barWindow.hasDockedTop ? (barWindow.dockedTopH + edgeGap) : barWindow.floatBorderEdgeClearance)
              : 0)
          readonly property int floatBottomClearance: barWindow.windowIsVert
            ? ((barWindow.hasDockedBottom ? barWindow.dockedBottomH : 0) + ((barWindow.hasDockedBottom && barWindow.innerCornersActive) ? (barInstanceScope.innerCornerRadius + 6) : 12))
            : (barWindow.windowBarPos === "bottom"
              ? (barWindow.hasDockedBottom ? (barWindow.dockedBottomH + edgeGap) : barWindow.floatBorderEdgeClearance)
              : 0)
          readonly property int floatLeftClearance: !barWindow.windowIsVert
            ? ((barWindow.hasDockedLeft ? barWindow.dockedLeftW : 0) + Math.max(barWindow.floatSideClearance, (barWindow.hasDockedLeft && barWindow.innerCornersActive) ? (barInstanceScope.innerCornerRadius + 6) : 12))
            : (barWindow.windowBarPos === "left"
              ? (barWindow.hasDockedLeft ? (barWindow.dockedLeftW + edgeGap) : barWindow.floatBorderEdgeClearance)
              : 0)
          readonly property int floatRightClearance: !barWindow.windowIsVert
            ? ((barWindow.hasDockedRight ? barWindow.dockedRightW : 0) + Math.max(barWindow.floatSideClearance, (barWindow.hasDockedRight && barWindow.innerCornersActive) ? (barInstanceScope.innerCornerRadius + 6) : 12))
            : (barWindow.windowBarPos === "right"
              ? (barWindow.hasDockedRight ? (barWindow.dockedRightW + edgeGap) : barWindow.floatBorderEdgeClearance)
              : 0)

          margins {
            top: barWindow.windowIsFloating ? barWindow.floatTopClearance : 0
            bottom: barWindow.windowIsFloating ? barWindow.floatBottomClearance : 0
            left: barWindow.windowIsFloating ? barWindow.floatLeftClearance : 0
            right: barWindow.windowIsFloating ? barWindow.floatRightClearance : 0
          }

          exclusionMode: barWindow.ignoreOtherExclusionForDocked ? ExclusionMode.Ignore : ExclusionMode.Normal
          exclusiveZone: barWindow.ignoreOtherExclusionForDocked ? -1 : barInstanceScope.barThickness

          // When a floating bar is present, a docked bar uses ExclusionMode.Ignore so it
          // stays docked to the physical monitor edge without being pushed/cut out by the floating bar.
          // This invisible reserve window preserves the docked bar's exclusiveZone for tiled windows.
          Loader {
            active: barWindow.visible && barWindow.ignoreOtherExclusionForDocked
            sourceComponent: Component {
              PanelWindow {
                screen: barWindow.screen
                visible: true
                color: "transparent"
                mask: Region {}
                exclusionMode: ExclusionMode.Normal
                anchors {
                  top: barWindow.windowBarPos === "top" || barWindow.windowIsVert
                  bottom: barWindow.windowBarPos === "bottom" || barWindow.windowIsVert
                  left: barWindow.windowBarPos === "left" || !barWindow.windowIsVert
                  right: barWindow.windowBarPos === "right" || !barWindow.windowIsVert
                }
                implicitHeight: barWindow.windowIsVert ? 0 : barInstanceScope.barThickness
                implicitWidth: barWindow.windowIsVert ? barInstanceScope.barThickness : 0
                exclusiveZone: barInstanceScope.barThickness
              }
            }
          }

          implicitHeight: barWindow.windowIsVert ? 0 : (barInstanceScope.barThickness + barWindow.shadowPadBottom)
          implicitWidth: barWindow.windowIsVert ? barInstanceScope.barThickness : 0
          color: "transparent"

          Item {
            id: barInputMask
            x: 0
            y: 0
            width: barWindow.width
            height: barWindow.windowIsVert ? barWindow.height : barInstanceScope.barThickness
          }

          Item {
            id: islandMaskHole
            readonly property var islWin: dynamicIslandLoader.item
            x: islWin ? islWin.islandX : 0
            y: 0
            width: islWin ? islWin.islandW : 0
            height: barWindow.height
          }

          mask: Region {
            item: barInputMask
            Region {
              item: (barWindow.windowIsDynamicIsland && dynamicIslandLoader.item) ? islandMaskHole : null
              intersection: Intersection.Subtract
            }
          }

          Loader {
            id: dynamicIslandLoader
            active: barWindow.windowIsDynamicIsland && barWindow.visible && !barWindow.isBlankBar
            sourceComponent: Component {
              DynamicIslandWindow {
                hostRoot: root
                hostWindow: barWindow
                hostContainer: barContentContainer
                hostScope: barInstanceScope
                screenModel: barWindow.modelData
              }
            }
          }

          property int panelItemsRev: 0
          property int knownPanelCount: 0
          Component.onCompleted: barPosSwitchAnim.restart()

          ParallelAnimation {
            id: barPosSwitchAnim
            NumberAnimation {
              target: barBackground
              property: "opacity"
              from: 0.0
              to: 1.0
              duration: 240
              easing.type: Easing.OutCubic
            }
            NumberAnimation {
              target: barContentContainer
              property: "opacity"
              from: 0.0
              to: 1.0
              duration: 240
              easing.type: Easing.OutCubic
            }
            NumberAnimation {
              target: barSlideTransform
              property: "x"
              from: barWindow.windowBarPos === "left" ? -14 : (barWindow.windowBarPos === "right" ? 14 : 0)
              to: 0
              duration: 240
              easing.type: Easing.OutCubic
            }
            NumberAnimation {
              target: barSlideTransform
              property: "y"
              from: barWindow.windowBarPos === "top" ? -14 : (barWindow.windowBarPos === "bottom" ? 14 : 0)
              to: 0
              duration: 240
              easing.type: Easing.OutCubic
            }
          }

          Rectangle {
            id: barBackground
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: barWindow.windowIsVert ? parent.bottom : undefined
            height: barWindow.windowIsVert ? parent.height : barInstanceScope.barThickness
            radius: barWindow.windowIsFloating
              ? Math.min(Math.max(0, barInstanceScope.barRadius), Math.floor(Math.min(width, height) / 2))
              : 0
            color: barWindow.windowIsDashed ? "transparent" : barWindow.effectiveBarColor
            border.color: (barWindow.windowIsFloating && !barWindow.windowIsDashed) ? root.theme.bgBorder : "transparent"
            border.width: (barWindow.windowIsFloating && !barWindow.windowIsDashed) ? 1 : 0
            transform: Translate { id: barSlideTransform; x: 0; y: 0 }

            Behavior on radius { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 200 } }
            Behavior on border.color { ColorAnimation { duration: 200 } }

            layer.enabled: barWindow.sideBarShadowActive && !barWindow.windowIsDashed
            layer.effect: MultiEffect {
              shadowEnabled: true
              shadowBlur: Math.max(0.08, Math.min(1.0, barWindow.barDropShadowBlur / 32.0))
              shadowColor: barWindow.resolvedBarShadowColor
              shadowVerticalOffset: barWindow.barDropShadowOffsetY
              shadowHorizontalOffset: 0
              autoPaddingEnabled: true
            }
          }

          // Split Island backgrounds for Dashed bar style (morphs smoothly to/from Floating)
          property bool dashMorphActive: false
          Timer {
            id: dashMorphTimer
            interval: 300
            onTriggered: barWindow.dashMorphActive = false
          }
          onWindowIsDashedChanged: {
            dashMorphActive = true;
            dashMorphTimer.restart();
          }

          Repeater {
            model: panelsOuterRepeater.count
            delegate: Item {
              id: panelIslandGroup
              required property int index
              anchors.fill: parent
              // itemAt() is not reactive: re-resolve whenever the panel Grids are rebuilt,
              // otherwise the island keeps a stale (destroyed) reference and disappears.
              readonly property var secGrid: { void barWindow.panelItemsRev; return panelsOuterRepeater.itemAt(index); }
              readonly property bool isDynamicIslandSlot: barWindow.windowIsDynamicIsland && index === barWindow.islandPanelIndex
              readonly property var segments: secGrid ? secGrid.pillSegments : []

              Repeater {
                // Integer model keeps pill Rectangles alive when widgets are added/removed
                // inside a panel so their x/y/width/height Behaviors animate smoothly.
                model: panelIslandGroup.segments.length
                delegate: Rectangle {
                  id: pillIslandRect
                  required property int index
                  readonly property var secGrid: panelIslandGroup.secGrid
                  readonly property var segIndices: (panelIslandGroup.segments && index < panelIslandGroup.segments.length)
                    ? panelIslandGroup.segments[index]
                    : []
                  readonly property var bounds: {
                    void barWindow.panelItemsRev;
                    if (!secGrid) return null;
                    void secGrid.widgetItemsRev;
                    const rep = secGrid.widgetRepeater;
                    if (!rep) return null;
                    const idxs = pillIslandRect.segIndices || [];
                    let minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
                    let found = false;
                    for (let k = 0; k < idxs.length; k++) {
                      const it = rep.itemAt(idxs[k]);
                      if (!it || !it.visible) continue;
                      const w = it.width;
                      const h = it.height;
                      if (w <= 0 || h <= 0) continue;
                      if (it.x < minX) minX = it.x;
                      if (it.y < minY) minY = it.y;
                      if (it.x + w > maxX) maxX = it.x + w;
                      if (it.y + h > maxY) maxY = it.y + h;
                      found = true;
                    }
                    if (!found) return null;
                    return { x: minX, y: minY, w: maxX - minX, h: maxY - minY };
                  }
                  property var lastValidBounds: null
                  onBoundsChanged: {
                    if (bounds) lastValidBounds = bounds;
                  }
                  readonly property var effBounds: bounds ? bounds : lastValidBounds
                  readonly property bool hasContent: bounds !== null && bounds.w > 0 && bounds.h > 0
                  readonly property real targetX: barWindow.windowIsDashed
                    ? (secGrid && effBounds ? (barContentContainer.isVert ? barBackground.x : (barContentContainer.x + secGrid.targetX + effBounds.x - 10)) : barBackground.x)
                    : barBackground.x
                  readonly property real targetY: barWindow.windowIsDashed
                    ? (secGrid && effBounds ? (barContentContainer.isVert ? (barContentContainer.y + secGrid.targetY + effBounds.y - 8) : barBackground.y) : barBackground.y)
                    : barBackground.y
                  readonly property real targetW: barWindow.windowIsDashed
                    ? (secGrid && effBounds ? (barContentContainer.isVert ? barBackground.width : (effBounds.w + 20)) : 0)
                    : barBackground.width
                  readonly property real targetH: barWindow.windowIsDashed
                    ? (secGrid && effBounds ? (barContentContainer.isVert ? (effBounds.h + 16) : barBackground.height) : 0)
                    : barBackground.height

                  visible: !panelIslandGroup.isDynamicIslandSlot && hasContent && !barWindow.isBlankBar && barInstanceScope.barThickness >= 18 && (barWindow.windowIsDashed || barWindow.dashMorphActive || opacity > 0.01)
                  x: targetX
                  y: targetY
                  width: targetW
                  height: targetH
                  radius: barWindow.windowIsDashed
                    ? Math.min(Math.max(0, barInstanceScope.barRadius), Math.floor(Math.min(width, height) / 2))
                    : barBackground.radius
                  color: barWindow.effectiveBarColor
                  border.color: root.theme.bgBorder
                  border.width: 1
                  opacity: ((barWindow.windowIsDashed || barWindow.dashMorphActive) ? barBackground.opacity : 0.0) * (secGrid ? secGrid.enter : 1.0)
                  transform: Translate {
                    x: barSlideTransform.x + (secGrid && !barContentContainer.isVert ? secGrid.slideOff : 0)
                    y: barSlideTransform.y + (secGrid && barContentContainer.isVert ? secGrid.slideOff : 0)
                  }

                  Behavior on x { enabled: barWindow.dashMorphActive || barWindow.windowIsDashed; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                  Behavior on y { enabled: barWindow.dashMorphActive || barWindow.windowIsDashed; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                  Behavior on width { enabled: barWindow.dashMorphActive || barWindow.windowIsDashed; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                  Behavior on height { enabled: barWindow.dashMorphActive || barWindow.windowIsDashed; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                  Behavior on radius { enabled: barWindow.dashMorphActive; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                  // No opacity fade: islands start fully overlaying the docked bar and morph apart
                  // (or together) while the bar background cross-fades, so there is no see-through dip.
                  Behavior on color { ColorAnimation { duration: 180 } }

                  layer.enabled: barWindow.sideBarShadowActive && barWindow.windowIsDashed
                  layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowBlur: Math.max(0.08, Math.min(1.0, barWindow.barDropShadowBlur / 32.0))
                    shadowColor: barWindow.resolvedBarShadowColor
                    shadowVerticalOffset: barWindow.barDropShadowOffsetY
                    shadowHorizontalOffset: 0
                    autoPaddingEnabled: true
                  }
                }
              }
            }
          }

          Item {
            id: barContentContainer
            anchors.fill: barBackground
            visible: !barWindow.isBlankBar && barInstanceScope.barThickness >= 18
            anchors.leftMargin: barWindow.windowIsVert
              ? 4
              : (Math.max(0, barWindow.effectiveDockedLeft - Math.round(barWindow.horizontalShrink / 2)) + (barInstanceScope.hasInnerCorners ? (barInstanceScope.innerCornerRadius + 6) : 10))
            anchors.rightMargin: barWindow.windowIsVert
              ? 4
              : (Math.max(0, barWindow.effectiveDockedRight - Math.round(barWindow.horizontalShrink / 2)) + (barInstanceScope.hasInnerCorners ? (barInstanceScope.innerCornerRadius + 6) : 10))
            anchors.topMargin: barWindow.windowIsVert
              ? (Math.max(0, barWindow.effectiveDockedTop - Math.round(barWindow.verticalShrink / 2)) + (barWindow.hasDockedTop ? 6 : (barInstanceScope.hasInnerCorners ? (barInstanceScope.innerCornerRadius + 6) : 10)))
              : 0
            anchors.bottomMargin: barWindow.windowIsVert
              ? (Math.max(0, barWindow.effectiveDockedBottom - Math.round(barWindow.verticalShrink / 2)) + (barWindow.hasDockedBottom ? 6 : (barInstanceScope.hasInnerCorners ? (barInstanceScope.innerCornerRadius + 6) : 10)))
              : 0
            transform: Translate { x: barSlideTransform.x; y: barSlideTransform.y }

            readonly property var effectivePanels: barWindow.effectivePanels
            readonly property bool isVert: barWindow.windowIsVert
            readonly property string barPos: barWindow.windowBarPos
            readonly property int vertPillWidth: Math.max(16, barBackground.width - 8)
            readonly property int pillRadius: barInstanceScope.pillRadius
            readonly property real pillOpacity: barInstanceScope.pillOpacity
            readonly property bool hidePill: barInstanceScope.hidePill
            readonly property string activeStyle: barInstanceScope.activeStyle
            readonly property string barColorSpec: barWindow.windowBarColorSpec
            readonly property int barThickness: barInstanceScope.barThickness
            readonly property real barScale: barInstanceScope.scaleWidgets ? Math.max(0.65, barThickness / 28.0) : 1.0
            readonly property int horizPillHeight: barInstanceScope.scaleWidgets ? Math.max(16, barThickness - 4) : 24
            function scaled(px) { return Math.max(1, Math.round(px * barScale)); }
            readonly property bool isFloating: barWindow.windowIsFloating
            readonly property int barEdgeOffset: (
              barWindow.windowBarPos === "top" ? (barWindow.windowIsFloating ? barWindow.floatTopClearance : 0)
              : (barWindow.windowBarPos === "bottom" ? (barWindow.windowIsFloating ? barWindow.floatBottomClearance : 0)
              : (barWindow.windowBarPos === "left" ? (barWindow.windowIsFloating ? barWindow.floatLeftClearance : 0)
              : (barWindow.windowIsFloating ? barWindow.floatRightClearance : 0)))
            ) + barInstanceScope.barThickness
            readonly property bool fluidCards: barInstanceScope.fluidCards
            readonly property bool hasInnerCorners: barInstanceScope.hasInnerCorners && !barWindow.windowIsFloating
            readonly property int innerCornerRadius: barInstanceScope.innerCornerRadius
            readonly property color barColor: barWindow.effectiveBarColor
            property Item activeInfoProvider: null
            property alias sharedInfoPopup: sharedInfoPopupInst

            SharedInfoPopup {
              id: sharedInfoPopupInst
              barWindow: barWindow
              barContainer: barContentContainer
              hostRoot: root
            }
            readonly property int vHitPadding: Math.max(0, Math.floor((barContentContainer.height - 24) / 2))
            readonly property int hHitPadding: barWindow.windowIsVert ? Math.max(0, Math.floor((barContentContainer.width - vertPillWidth) / 2)) : 4

            function _trackThemeDeps() {
              if (root.theme) {
                void root.theme.currentName;
                void root.theme.customAccent;
                void root.theme.previewAccent;
                void root.theme.wallpaperMode;
                void root.theme.accentPrimary;
                void root.theme.accentCyan;
                void root.theme.accentGreen;
                void root.theme.accentOrange;
                void root.theme.accentRed;
                void root.theme.textPrimary;
                void root.theme.textSecondary;
                void root.theme.textMuted;
                void root.theme.bgBase;
                void root.theme.bgSurface;
                void root.theme.bgHover;
                void root.theme.themes;
              }
              void BarConfig.removedWidgets;
            }

            function _toRgb(val) {
              if (!val) return null;
              if (typeof val === "object" && val.r !== undefined) {
                return { r: Number(val.r), g: Number(val.g), b: Number(val.b) };
              }
              let s = String(val).replace("#", "").trim();
              if (s.length === 8) s = s.substring(2);
              if (s.length !== 6) return null;
              let r = parseInt(s.substring(0, 2), 16) / 255.0;
              let g = parseInt(s.substring(2, 4), 16) / 255.0;
              let b = parseInt(s.substring(4, 6), 16) / 255.0;
              if (isNaN(r) || isNaN(g) || isNaN(b)) return null;
              return { r: r, g: g, b: b };
            }

            function wSpec(widgetId) {
              const map = barInstanceScope.widgetColorSpecsMap;
              return (widgetId && map && map[widgetId]) ? map[widgetId] : "";
            }

            function resolveWidgetThemeSpec(spec) {
              _trackThemeDeps();
              if (!spec) return "";
              return ColorUtils.resolveThemeSpec(root.theme, spec, "");
            }

            function hasCustomColor(widgetId) {
              return resolveWidgetThemeSpec(wSpec(widgetId)) !== "";
            }

            function wAccent(widgetId, fallbackColor) {
              const resolved = resolveWidgetThemeSpec(wSpec(widgetId));
              return resolved !== "" ? resolved : fallbackColor;
            }

            function wBg(widgetId, isHovered) {
              if (barContentContainer.activeStyle === "underline") {
                return "transparent";
              }
              if (barContentContainer.hidePill) {
                return isHovered ? Qt.rgba(root.theme.textPrimary.r, root.theme.textPrimary.g, root.theme.textPrimary.b, 0.14) : "transparent";
              }
              const base = isHovered ? root.theme.bgHover : root.theme.bgSurface;
              const alpha = isHovered
                ? Math.max(0.18, Math.min(1.0, barContentContainer.pillOpacity))
                : Math.max(0.0, Math.min(1.0, barContentContainer.pillOpacity));
              try {
                const baseRgb = _toRgb(base);
                const resolved = resolveWidgetThemeSpec(wSpec(widgetId));
                if (resolved === "") {
                  return baseRgb ? Qt.rgba(baseRgb.r, baseRgb.g, baseRgb.b, alpha) : base;
                }
                const rgb = _toRgb(resolved);
                if (!rgb || !baseRgb) return baseRgb ? Qt.rgba(baseRgb.r, baseRgb.g, baseRgb.b, alpha) : base;
                const mix = isHovered ? 0.24 : 0.15;
                return Qt.rgba(
                  baseRgb.r * (1 - mix) + rgb.r * mix,
                  baseRgb.g * (1 - mix) + rgb.g * mix,
                  baseRgb.b * (1 - mix) + rgb.b * mix,
                  alpha
                );
              } catch (e) {
                return base;
              }
            }

            function wBorder(widgetId) {
              if (barContentContainer.activeStyle === "underline" || barContentContainer.hidePill) return "transparent";
              try {
                const resolved = resolveWidgetThemeSpec(wSpec(widgetId));
                if (resolved === "") return "transparent";
                const rgb = _toRgb(resolved);
                if (!rgb) return "transparent";
                return Qt.rgba(rgb.r, rgb.g, rgb.b, 0.45);
              } catch (e) {
                return "transparent";
              }
            }

            // Universal Pill Indicator (Supports Pill, Line, and Both active/hover styles)

            // Widget component registry
            BarWidgetRegistry {
              id: widgetRegistry
              hostRoot: root
              hostContainer: barContentContainer
              hostWindow: barWindow
              hostScope: barInstanceScope
            }

            // Dynamic Panel Section Layouts (Supports Horizontal Top/Bottom and Vertical Left/Right)
            Repeater {
              id: panelsOuterRepeater
              // Integer model keeps the Grid delegates alive when panels change,
              // so their x/y can animate (slide) instead of being rebuilt in place.
              model: barWindow.effectivePanels.length
              onItemAdded: barWindow.panelItemsRev++
              onItemRemoved: barWindow.panelItemsRev++

              Grid {
                id: panelSectionGrid
                required property var modelData
                required property int index
                readonly property var panelItems: barWindow.effectivePanels[index] || []
                property alias widgetRepeater: sectionWidgetRepeater
                property int widgetItemsRev: 0

                readonly property var pillSegments: {
                  void BarConfig.panelsRevision;
                  void BarConfig.widgetVisibilityChangeCounter;
                  const items = panelSectionGrid.panelItems || [];
                  const bId = (barInstanceScope.barCfg && barInstanceScope.barCfg.id) ? String(barInstanceScope.barCfg.id) : "bar_1";
                  const segs = [];
                  let cur = [];
                  for (let i = 0; i < items.length; i++) {
                    const wid = String(items[i] || "");
                    if (BarConfig.isSeparatorWidget(wid)) {
                      if (BarConfig.isWidgetVisible(wid, bId)) {
                        if (cur.length > 0) {
                          segs.push(cur);
                          cur = [];
                        }
                      }
                    } else {
                      cur.push(i);
                    }
                  }
                  if (cur.length > 0) segs.push(cur);
                  return segs;
                }

                function isSeparatorActiveAt(sepIdx) {
                  void panelSectionGrid.widgetItemsRev;
                  void BarConfig.panelsRevision;
                  void BarConfig.widgetVisibilityChangeCounter;
                  const items = panelSectionGrid.panelItems || [];
                  const bId = (barInstanceScope.barCfg && barInstanceScope.barCfg.id) ? String(barInstanceScope.barCfg.id) : "bar_1";
                  let hasBefore = false;
                  for (let i = sepIdx - 1; i >= 0; i--) {
                    const wid = String(items[i] || "");
                    if (BarConfig.isSeparatorWidget(wid)) {
                      if (BarConfig.isWidgetVisible(wid, bId)) break;
                      continue;
                    }
                    const it = sectionWidgetRepeater.itemAt(i);
                    if (it && it.visible && (barContentContainer.isVert ? it.height > 0 : it.width > 0)) {
                      hasBefore = true;
                      break;
                    }
                  }
                  if (!hasBefore) return false;
                  for (let j = sepIdx + 1; j < items.length; j++) {
                    const wid = String(items[j] || "");
                    if (BarConfig.isSeparatorWidget(wid)) continue;
                    const it = sectionWidgetRepeater.itemAt(j);
                    if (it && it.visible && (barContentContainer.isVert ? it.height > 0 : it.width > 0)) {
                      return true;
                    }
                  }
                  return false;
                }

                // Slide-out entrance for newly added panels (existing ones stay still)
                property real enter: 1.0
                property real slideOff: 0
                opacity: enter
                transform: Translate {
                  x: barContentContainer.isVert ? 0 : panelSectionGrid.slideOff
                  y: barContentContainer.isVert ? panelSectionGrid.slideOff : 0
                }
                ParallelAnimation {
                  id: panelEnterAnim
                  NumberAnimation { target: panelSectionGrid; property: "enter"; from: 0.0; to: 1.0; duration: 300; easing.type: Easing.OutCubic }
                  NumberAnimation { target: panelSectionGrid; property: "slideOff"; from: 36; to: 0; duration: 360; easing.type: Easing.OutCubic }
                }
                Component.onCompleted: {
                  panelSectionGrid.x = targetX; panelSectionGrid.y = targetY;
                  Qt.callLater(() => { if (panelSectionGrid) panelSectionGrid.posReady = true; });
                  if (index >= barWindow.knownPanelCount && barWindow.knownPanelCount > 0)
                    panelEnterAnim.start();
                  Qt.callLater(() => {
                    if (barWindow && barWindow.effectivePanels) {
                      barWindow.knownPanelCount = barWindow.effectivePanels.length;
                    }
                  });
                }

                // Slide to new position only on big jumps (module moved / panel added);
                // tiny changes (text width jitter) snap so nothing lags or spams.
                property bool posReady: false
                NumberAnimation { id: xSlide; target: panelSectionGrid; property: "x"; duration: 220; easing.type: Easing.OutCubic }
                NumberAnimation { id: ySlide; target: panelSectionGrid; property: "y"; duration: 220; easing.type: Easing.OutCubic }
                function moveTo(anim, prop, target) {
                  const cur = panelSectionGrid[prop];
                  // Keep edge-anchored panels (first and last) pinned to their bar edge
                  // without sliding widgets off-screen; their pill Backgrounds animate smoothly.
                  const isEdgePanel = (index === 0) || (index === totalPanels - 1);
                  if (!posReady || isEdgePanel || (!anim.running && Math.abs(target - cur) < 14)) {
                    anim.stop();
                    panelSectionGrid[prop] = target;
                    return;
                  }
                  anim.stop();
                  anim.from = panelSectionGrid[prop];
                  anim.to = target;
                  anim.start();
                }
                onTargetXChanged: moveTo(xSlide, "x", targetX)
                onTargetYChanged: moveTo(ySlide, "y", targetY)
                readonly property int totalPanels: barWindow.effectivePanels.length
                readonly property bool isDynamicIslandSlot: barWindow.windowIsDynamicIsland && index === barWindow.islandPanelIndex
                visible: !isDynamicIslandSlot
                columns: barContentContainer.isVert ? 1 : Math.max(1, sectionWidgetRepeater.count)
                spacing: barContentContainer.isVert ? 6 : 8
                horizontalItemAlignment: Grid.AlignHCenter
                verticalItemAlignment: Grid.AlignVCenter

                height: barContentContainer.isVert ? implicitHeight : barContentContainer.height
                width: barContentContainer.isVert ? barContentContainer.width : (isDynamicIslandSlot ? barWindow.dynamicIslandCompactWidth : implicitWidth)

                function _calcAxisPos(isVertAxis) {
                  if (barContentContainer.isVert !== isVertAxis) return 0;
                  const containerSpan = isVertAxis ? barContentContainer.height : barContentContainer.width;
                  const selfSpan = isVertAxis ? height : width;
                  if (totalPanels <= 1 || index === 0) return 0;
                  if (index === totalPanels - 1) return Math.max(0, containerSpan - selfSpan);
                  const gap = isVertAxis ? 6 : 8;
                  const frac = index / (totalPanels - 1);
                  const ideal = (containerSpan * frac) - (selfSpan / 2);
                  let minPos = 0;
                  const prev = panelsOuterRepeater.itemAt(index - 1);
                  if (prev) {
                    const pPos = isVertAxis ? prev.y : prev.x;
                    const pSpan = isVertAxis ? prev.height : prev.width;
                    minPos = pPos + pSpan + (pSpan > 0 ? gap : 0);
                  }
                  let maxPos = Math.max(0, containerSpan - selfSpan);
                  const last = panelsOuterRepeater.itemAt(totalPanels - 1);
                  if (last) {
                    const lSpan = isVertAxis ? last.height : last.width;
                    let tail = lSpan + (lSpan > 0 ? gap : 0);
                    for (let k = index + 1; k < totalPanels - 1; k++) {
                      const mid = panelsOuterRepeater.itemAt(k);
                      const mSpan = mid ? (isVertAxis ? mid.height : mid.width) : 0;
                      if (mSpan > 0) tail += mSpan + gap;
                    }
                    maxPos = containerSpan - tail - selfSpan;
                  }
                  if (minPos <= maxPos) return Math.max(minPos, Math.min(maxPos, ideal));
                  return Math.max(0, Math.min(containerSpan - selfSpan, minPos));
                }

                readonly property real targetX: _calcAxisPos(false)
                readonly property real targetY: _calcAxisPos(true)

                Repeater {
                  id: sectionWidgetRepeater
                  model: panelSectionGrid.panelItems
                  onItemAdded: panelSectionGrid.widgetItemsRev++
                  onItemRemoved: panelSectionGrid.widgetItemsRev++
                  delegate: Loader {
                    id: panelWidgetLoader
                    required property string modelData
                    required property int index
                    readonly property string barId: (barInstanceScope.barCfg && barInstanceScope.barCfg.id) ? String(barInstanceScope.barCfg.id) : "bar_1"
                    readonly property bool isSep: BarConfig.isSeparatorWidget(modelData)
                    readonly property bool sepActive: !isSep || panelSectionGrid.isSeparatorActiveAt(index)
                    active: !barWindow.isBlankBar && !panelSectionGrid.isDynamicIslandSlot && BarConfig.isWidgetVisible(modelData, barId) && sepActive
                    sourceComponent: widgetRegistry.getWidgetComponent(modelData)
                    visible: active && sourceComponent !== null
                    width: visible ? (barContentContainer.isVert ? barContentContainer.width : (item ? (item.implicitWidth > 0 ? item.implicitWidth : item.width) : 0)) : 0
                    height: visible ? (barContentContainer.isVert ? (item ? (item.implicitHeight > 0 ? item.implicitHeight : item.height) : 28) : barContentContainer.height) : 0
                  }
                }
              }
            }


          }

        }
          }
        }
      }
    }
  }

  Variants {
    model: (Quickshell.screens || []).filter(s => s && s.name && s.name !== "")

    ScreenBorder {
      required property var modelData
      screen: modelData
      screenIndex: {
        const screens = Quickshell.screens || [];
        if (!modelData) return 0;
        for (let i = 0; i < screens.length; i++) {
          if (screens[i] === modelData) return i;
        }
        return 0;
      }
      barRoot: root
    }
  }
}
