import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../ThemeSwitcher"
import ".."

PopupWindow {
  id: sharedPopup

  required property var barWindow
  required property var barContainer
  required property var hostRoot

  readonly property Item provider: barContainer ? barContainer.activeInfoProvider : null
  property Item _prevProvider: null
  onProviderChanged: {
    if (_prevProvider && _prevProvider !== provider && _prevProvider.effectiveHovered !== undefined && !_prevProvider.hovered) {
      _prevProvider.effectiveHovered = false;
    }
    _prevProvider = provider;
  }
  readonly property Item targetPill: provider ? provider.target : null
  readonly property bool isDetailsActive: provider !== null && provider.isDetailsActive
  property bool cardHovered: cardHoverHandler.hovered

  readonly property var theme: (provider && provider.theme) ? provider.theme : (hostRoot ? hostRoot.theme : Theme)
  readonly property string font: (provider && provider.font) ? provider.font : hostRoot.font
  readonly property string title: provider ? provider.title : ""
  readonly property string icon: provider ? provider.icon : ""
  readonly property color accent: provider ? provider.accent : theme.accentPrimary
  readonly property var rows: (provider && provider.rows) ? provider.rows : []
  readonly property int columnCount: (provider && provider.columnCount) ? provider.columnCount : 1
  readonly property var cellModel: (provider && provider.cellModel) ? provider.cellModel : []
  readonly property bool hideHeader: Boolean(provider && provider.hideHeader)

  readonly property string barPosition: barWindow ? barWindow.windowBarPos : BarConfig.position
  readonly property bool isVert: barPosition === "left" || barPosition === "right"
  readonly property bool isFloatingBar: barContainer ? barContainer.isFloating : Boolean(BarConfig.floating)
  readonly property bool fluidEnabled: (barContainer && barContainer.fluidCards !== undefined ? Boolean(barContainer.fluidCards) : Boolean(BarConfig.fluidCards)) && !isFloatingBar
  readonly property int cornerRad: (barContainer && barContainer.innerCornerRadius !== undefined) ? barContainer.innerCornerRadius : 16
  readonly property color barColor: (barContainer && barContainer.barColor !== undefined)
    ? barContainer.barColor
    : Qt.rgba(theme.bgBase.r, theme.bgBase.g, theme.bgBase.b, BarConfig.barOpacity)
  readonly property color cardBorderColor: Qt.rgba(theme.textPrimary.r, theme.textPrimary.g, theme.textPrimary.b, 0.15)
  readonly property real cardBorderWidth: 1

  readonly property int padX: fluidEnabled ? (isVert ? 16 : (cornerRad + 12)) : 12
  readonly property int padY: fluidEnabled ? (!isVert ? 16 : (cornerRad + 12)) : 12

  readonly property int baseContentW: (provider && provider.preferredWidth !== undefined && provider.preferredWidth > 0)
    ? provider.preferredWidth
    : 264
  readonly property int measuredContentH: (contentLoader.active && contentLoader.item)
    ? Math.ceil(contentLoader.item.implicitHeight)
    : 40
  readonly property int baseContentH: (provider && provider.preferredHeight !== undefined && provider.preferredHeight > 0)
    ? provider.preferredHeight
    : Math.max(measuredContentH, 40)

  readonly property int targetCardW: baseContentW + (2 * padX)
  readonly property int targetCardH: baseContentH + (2 * padY)

  property real targetX: 0
  property real targetY: 0
  property bool joinTop: false
  property bool joinBottom: false
  property bool joinLeft: false
  property bool joinRight: false
  property bool wasVisible: false

  function updateTargetPosition() {
    if (!barWindow || !targetPill) return;
    const win = barWindow;
    const widgetRect = win.contentItem.mapFromItem(targetPill, 0, 0, targetPill.width, targetPill.height);
    const scr = win.screen;
    const pad = 8;
    const joinThreshold = 36;

    if (!isVert) {
      const widgetCenter = widgetRect.x + (widgetRect.width / 2);
      const popupW = sharedPopup.targetCardW;
      const desiredX = Math.round(widgetCenter - (popupW / 2));
      const scrW = win.width > 0 ? win.width : (scr ? scr.width : 1920);

      if (sharedPopup.fluidEnabled && desiredX <= joinThreshold) {
        sharedPopup.joinLeft = true;
        sharedPopup.joinRight = false;
        sharedPopup.targetX = 0;
      } else if (sharedPopup.fluidEnabled && (desiredX + popupW >= scrW - joinThreshold)) {
        sharedPopup.joinRight = true;
        sharedPopup.joinLeft = false;
        sharedPopup.targetX = scrW - popupW;
      } else {
        sharedPopup.joinLeft = false;
        sharedPopup.joinRight = false;
        sharedPopup.targetX = Math.max(pad, Math.min(Math.max(pad, scrW - popupW - pad), desiredX));
      }
      sharedPopup.joinTop = false;
      sharedPopup.joinBottom = false;
      sharedPopup.targetY = 0;
    } else {
      const widgetCenter = widgetRect.y + (widgetRect.height / 2);
      const popupH = sharedPopup.targetCardH;
      const desiredY = Math.round(widgetCenter - (popupH / 2));
      const scrH = win.height > 0 ? win.height : (scr ? scr.height : 1080);

      if (sharedPopup.fluidEnabled && desiredY <= joinThreshold) {
        sharedPopup.joinTop = true;
        sharedPopup.joinBottom = false;
        sharedPopup.targetY = 0;
      } else if (sharedPopup.fluidEnabled && (desiredY + popupH >= scrH - joinThreshold)) {
        sharedPopup.joinBottom = true;
        sharedPopup.joinTop = false;
        sharedPopup.targetY = scrH - popupH;
      } else {
        sharedPopup.joinTop = false;
        sharedPopup.joinBottom = false;
        sharedPopup.targetY = Math.max(pad, Math.min(Math.max(pad, scrH - popupH - pad), desiredY));
      }
      sharedPopup.joinLeft = false;
      sharedPopup.joinRight = false;
      sharedPopup.targetX = 0;
    }
  }

  onTargetPillChanged: {
    updateTargetPosition();
    if (sharedPopup.fluidEnabled) syncShadowCutout();
  }
  onTargetCardWChanged: {
    updateTargetPosition();
    if (sharedPopup.fluidEnabled) syncShadowCutout();
  }
  onTargetCardHChanged: {
    updateTargetPosition();
    if (sharedPopup.fluidEnabled) syncShadowCutout();
  }
  onFluidEnabledChanged: {
    updateTargetPosition();
    syncShadowCutout();
  }
  onBarPositionChanged: {
    updateTargetPosition();
    if (sharedPopup.fluidEnabled) syncShadowCutout();
  }

  onIsDetailsActiveChanged: {
    if (isDetailsActive) {
      updateTargetPosition();
      wasVisible = true;
      BarConfig.notifyPopupActive(sharedPopup);
      syncShadowCutout();
    } else {
      BarConfig.notifyPopupInactive(sharedPopup);
      syncShadowCutout();
    }
  }

  Component.onCompleted: {
    if (isDetailsActive) {
      updateTargetPosition();
      wasVisible = true;
      BarConfig.notifyPopupActive(sharedPopup);
      syncShadowCutout();
    }
  }

  Component.onDestruction: {
    BarConfig.notifyPopupInactive(sharedPopup);
    if (hostRoot && hostRoot.activePopupData && hostRoot.activePopupData.target === sharedPopup) {
      hostRoot.activePopupData = null;
    }
  }

  function syncShadowCutout() {
    if (!hostRoot) return;
    if (!sharedPopup.fluidEnabled || !isDetailsActive) {
      if (hostRoot.activePopupData && hostRoot.activePopupData.target === sharedPopup) {
        hostRoot.activePopupData = null;
      }
      return;
    }
    const scr = barWindow ? barWindow.screen : null;
    hostRoot.activePopupData = {
      target: sharedPopup,
      active: isDetailsActive,
      fluidEnabled: sharedPopup.fluidEnabled,
      barPos: sharedPopup.barPosition,
      x: Math.round(sharedPopup.isVert ? (sharedPopup.barPosition === "left" ? barWindow.width : 0) : sharedPopup.targetX),
      y: Math.round(!sharedPopup.isVert ? (sharedPopup.barPosition === "top" ? barWindow.height : 0) : sharedPopup.targetY),
      width: Math.round(sharedPopup.targetCardW),
      height: Math.round(sharedPopup.targetCardH),
      screen: scr,
      joinTop: sharedPopup.joinTop,
      joinBottom: sharedPopup.joinBottom,
      joinLeft: sharedPopup.joinLeft,
      joinRight: sharedPopup.joinRight,
      cornerRad: sharedPopup.cornerRad
    };
  }

  visible: isDetailsActive || morphCard.opacity > 0.005
  onVisibleChanged: {
    if (!visible) {
      wasVisible = false;
      syncShadowCutout();
    }
  }

  color: "transparent"

  readonly property int maxPopupExtent: 640
  implicitWidth: isVert ? maxPopupExtent : (barWindow && barWindow.width > 0 ? barWindow.width : (barWindow && barWindow.screen ? barWindow.screen.width : 1920))
  implicitHeight: !isVert ? maxPopupExtent : (barWindow && barWindow.height > 0 ? barWindow.height : (barWindow && barWindow.screen ? barWindow.screen.height : 1080))

  // Only capture pointer events inside the animated morphCard
  mask: Region {
    item: morphCard
  }

  anchor.window: barWindow
  anchor.edges: {
    if (barPosition === "bottom") return Edges.Top;
    if (barPosition === "left") return Edges.Right;
    if (barPosition === "right") return Edges.Left;
    return Edges.Bottom;
  }
  anchor.gravity: {
    if (barPosition === "bottom") return Edges.Top;
    if (barPosition === "left") return Edges.Right;
    if (barPosition === "right") return Edges.Left;
    return Edges.Bottom;
  }
  anchor.onAnchoring: {
    if (!barWindow) return;
    const barH = (barWindow.visualBarThickness !== undefined && barWindow.visualBarThickness > 0) ? barWindow.visualBarThickness : barWindow.height;
    if (barPosition === "top" || barPosition === "bottom") {
      anchor.rect = Qt.rect(0, 0, Math.max(1, barWindow.width > 0 ? barWindow.width : implicitWidth), Math.max(1, barH));
    } else {
      anchor.rect = Qt.rect(0, 0, Math.max(1, barWindow.width), Math.max(1, barWindow.height > 0 ? barWindow.height : implicitHeight));
    }
    updateTargetPosition();
  }

  Item {
    id: morphCard
    x: sharedPopup.isVert
      ? (sharedPopup.barPosition === "right" ? (sharedPopup.implicitWidth - width - (sharedPopup.fluidEnabled ? 0 : 6)) : (sharedPopup.fluidEnabled ? 0 : 6))
      : sharedPopup.targetX
    y: !sharedPopup.isVert
      ? (sharedPopup.barPosition === "bottom" ? (sharedPopup.implicitHeight - height - (sharedPopup.fluidEnabled ? 0 : 6)) : (sharedPopup.fluidEnabled ? 0 : 6))
      : sharedPopup.targetY
    width: sharedPopup.targetCardW
    height: sharedPopup.targetCardH
    opacity: sharedPopup.isDetailsActive ? 1.0 : 0.0

    property color animatedAccent: sharedPopup.accent
    Behavior on animatedAccent { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }

    Behavior on x {
      enabled: sharedPopup.wasVisible && !sharedPopup.isVert
      NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
    }
    Behavior on y {
      enabled: sharedPopup.wasVisible && sharedPopup.isVert
      NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
    }
    Behavior on width {
      enabled: sharedPopup.wasVisible
      NumberAnimation { duration: 210; easing.type: Easing.OutCubic }
    }
    Behavior on height {
      enabled: sharedPopup.wasVisible
      NumberAnimation { duration: 210; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
      NumberAnimation { duration: 170; easing.type: Easing.OutCubic }
    }

    transform: Translate {
      x: {
        if (sharedPopup.barPosition === "right") return sharedPopup.isDetailsActive ? 0 : 8;
        if (sharedPopup.barPosition === "left") return sharedPopup.isDetailsActive ? 0 : -8;
        return 0;
      }
      y: {
        if (sharedPopup.barPosition === "top") return sharedPopup.isDetailsActive ? 0 : -8;
        if (sharedPopup.barPosition === "bottom") return sharedPopup.isDetailsActive ? 0 : 8;
        return 0;
      }
      Behavior on x { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
      Behavior on y { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
    }

    HoverHandler {
      id: cardHoverHandler
    }

    FluidCardBackground {
      id: cardBg
      anchors.fill: parent
      fluidEnabled: sharedPopup.fluidEnabled
      barPosition: sharedPopup.barPosition
      cornerRadius: sharedPopup.cornerRad
      cardColor: sharedPopup.barColor
      borderColor: sharedPopup.cardBorderColor
      borderWidth: sharedPopup.cardBorderWidth
      joinTop: sharedPopup.joinTop
      joinBottom: sharedPopup.joinBottom
      joinLeft: sharedPopup.joinLeft
      joinRight: sharedPopup.joinRight
    }

    Item {
      anchors.fill: parent
      clip: true

      Loader {
        id: contentLoader
        width: sharedPopup.baseContentW
        height: (provider && provider.preferredHeight !== undefined && provider.preferredHeight > 0) ? provider.preferredHeight : implicitHeight
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: sharedPopup.fluidEnabled ? (sharedPopup.barPosition === "right" ? 4 : (sharedPopup.barPosition === "left" ? -4 : 0)) : 0
        anchors.top: parent.top
        anchors.topMargin: sharedPopup.padY + (sharedPopup.fluidEnabled ? (sharedPopup.barPosition === "bottom" ? 4 : (sharedPopup.barPosition === "top" ? -4 : 0)) : 0)
        visible: active
        active: provider && provider.contentComponent !== undefined && provider.contentComponent !== null
        sourceComponent: provider ? provider.contentComponent : null
        onLoaded: {
          if (item && provider && provider.preferredHeight !== undefined && provider.preferredHeight > 0) {
            item.height = provider.preferredHeight;
          }
        }
      }
    }
  }
}
