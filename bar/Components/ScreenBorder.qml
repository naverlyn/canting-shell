import Quickshell
import QtQuick
import "../Widgets"
import ".."

Item {
  id: borderRoot
  required property var screen
  required property int screenIndex
  required property var barRoot

  readonly property int borderThickness: Math.max(1, Number(BarConfig.screenBorderThickness || 4))
  readonly property int cornerRadius: 16
  readonly property int shadowSize: Math.max(1, Number(BarConfig.screenBorderShadowSize || 12))
  readonly property real shadowOpacity: 0.38

  readonly property bool hasDockedTop: barRoot.isDockedBarActive("top", undefined, screenIndex)
  readonly property bool hasDockedBottom: barRoot.isDockedBarActive("bottom", undefined, screenIndex)
  readonly property bool hasDockedLeft: barRoot.isDockedBarActive("left", undefined, screenIndex)
  readonly property bool hasDockedRight: barRoot.isDockedBarActive("right", undefined, screenIndex)
  readonly property bool hasFloatingTop: barRoot.isFloatingBarActive("top", undefined, screenIndex)
  readonly property bool hasFloatingBottom: barRoot.isFloatingBarActive("bottom", undefined, screenIndex)
  readonly property bool hasFloatingLeft: barRoot.isFloatingBarActive("left", undefined, screenIndex)
  readonly property bool hasFloatingRight: barRoot.isFloatingBarActive("right", undefined, screenIndex)
  readonly property bool hasAnyDockedBar: hasDockedTop || hasDockedBottom || hasDockedLeft || hasDockedRight
  readonly property bool hasAnyFloatingBar: hasFloatingTop || hasFloatingBottom || hasFloatingLeft || hasFloatingRight
  readonly property bool screenTargeted: barRoot.hasBarOnScreen(screenIndex)
  readonly property bool screenBorderActive: screenTargeted && Boolean(BarConfig.screenBorder)
  readonly property bool hasShadow: screenTargeted && Boolean(BarConfig.screenBorderShadow) && (hasAnyDockedBar || screenBorderActive)

  readonly property int dockedLeftW: barRoot.getDockedBarThickness("left", undefined, screenIndex)
  readonly property int dockedRightW: barRoot.getDockedBarThickness("right", undefined, screenIndex)
  readonly property int dockedTopH: barRoot.getDockedBarThickness("top", undefined, screenIndex)
  readonly property int dockedBottomH: barRoot.getDockedBarThickness("bottom", undefined, screenIndex)

  readonly property int effectiveDockedLeft: hasDockedLeft ? dockedLeftW : (screenBorderActive ? borderThickness : 0)
  readonly property int effectiveDockedRight: hasDockedRight ? dockedRightW : (screenBorderActive ? borderThickness : 0)
  readonly property int effectiveDockedTop: hasDockedTop ? dockedTopH : (screenBorderActive ? borderThickness : 0)
  readonly property int effectiveDockedBottom: hasDockedBottom ? dockedBottomH : (screenBorderActive ? borderThickness : 0)

  readonly property bool topActive: effectiveDockedTop > 0
  readonly property bool bottomActive: effectiveDockedBottom > 0
  readonly property bool leftActive: effectiveDockedLeft > 0
  readonly property bool rightActive: effectiveDockedRight > 0
  readonly property bool anyEdgeActive: topActive || bottomActive || leftActive || rightActive

  readonly property bool borderCornersEnabled: screenBorderActive && Boolean(BarConfig.screenBorderCorners)
  readonly property bool innerCornersEnabled: screenTargeted && Boolean(BarConfig.innerCorners)
  readonly property bool showTopLeftCorner: innerCornersEnabled && (hasAnyDockedBar || screenBorderActive) && (hasDockedTop || hasDockedLeft || (topActive && leftActive && borderCornersEnabled))
  readonly property bool showTopRightCorner: innerCornersEnabled && (hasAnyDockedBar || screenBorderActive) && (hasDockedTop || hasDockedRight || (topActive && rightActive && borderCornersEnabled))
  readonly property bool showBottomLeftCorner: innerCornersEnabled && (hasAnyDockedBar || screenBorderActive) && (hasDockedBottom || hasDockedLeft || (bottomActive && leftActive && borderCornersEnabled))
  readonly property bool showBottomRightCorner: innerCornersEnabled && (hasAnyDockedBar || screenBorderActive) && (hasDockedBottom || hasDockedRight || (bottomActive && rightActive && borderCornersEnabled))
  readonly property bool anyCornerVisible: showTopLeftCorner || showTopRightCorner || showBottomLeftCorner || showBottomRightCorner

  readonly property color resolvedBorderColor: resolveBarColorForPos("top")

  function resolveBarColorForPos(pos) {
    void BarConfig.panelsRevision;
    const spec = BarConfig.screenBorderColor;
    const frameAlpha = (BarConfig.screenFrameOpacity !== undefined && BarConfig.screenFrameOpacity !== null)
      ? Number(BarConfig.screenFrameOpacity)
      : 1.0;
    const list = BarConfig.bars || [];
    const scr = (Quickshell.screens && Quickshell.screens.length > borderRoot.screenIndex) ? Quickshell.screens[borderRoot.screenIndex] : null;
    const scrName = (scr && scr.name) ? String(scr.name) : ("screen_" + borderRoot.screenIndex);
    let match = null;
    for (let i = 0; i < list.length; i++) {
      const b = list[i];
      if (!b || b.enabled === false) continue;
      const bTarget = b.displayTarget || (b.allMonitors ? "all" : "primary");
      const isPrim = BarConfig.isPrimaryScreenIndex(borderRoot.screenIndex);
      if (bTarget === "primary" && !isPrim) continue;
      if (bTarget === "secondary" && isPrim) continue;
      if (bTarget !== "all" && bTarget !== "primary" && bTarget !== "secondary" && bTarget !== scrName) continue;
      const effectivePos = (!isPrim && bTarget === "all" && b.secondaryPosition) ? b.secondaryPosition : (b.position || "top");
      const effectiveFloating = (!isPrim && bTarget === "all" && b.secondaryFloating !== undefined) ? Boolean(b.secondaryFloating) : Boolean(b.floating);
      const effectiveDashed = (!isPrim && bTarget === "all" && b.secondaryDashed !== undefined) ? Boolean(b.secondaryDashed) : Boolean(b.dashed);
      const effectiveDI = ((!isPrim && bTarget === "all" && b.secondaryDynamicIsland !== undefined) ? Boolean(b.secondaryDynamicIsland) : Boolean(b.dynamicIsland)) && effectivePos === "top";
      if (effectivePos === pos && !effectiveFloating && !effectiveDashed && !effectiveDI) {
        match = b;
        break;
      }
    }
    const barAlpha = match
      ? ((match.barOpacity !== undefined && match.barOpacity !== null) ? Number(match.barOpacity) : BarConfig.barOpacity)
      : 1.0;
    const alpha = Math.min(frameAlpha, barAlpha);
    if (spec && String(spec).trim() !== "") {
      const c = barRoot.resolveThemeSpec(spec, barRoot.theme.bgBase);
      return Qt.rgba(c.r, c.g, c.b, alpha);
    }
    if (borderRoot.screenBorderActive) {
      const base = barRoot.theme.bgBase;
      return Qt.rgba(base.r, base.g, base.b, alpha);
    }
    const bObj = match;
    const isPrim = BarConfig.isPrimaryScreenIndex(borderRoot.screenIndex);
    const bTarget = bObj ? (bObj.displayTarget || (bObj.allMonitors ? "all" : "primary")) : "primary";
    const colSpec = bObj
      ? ((!isPrim && bTarget === "all" && bObj.secondaryBarColor !== undefined)
          ? bObj.secondaryBarColor
          : (bObj.barColor ? bObj.barColor : ""))
      : "";
    const baseCol = barRoot.resolveThemeSpec(colSpec, barRoot.theme.bgBase);
    return Qt.rgba(baseCol.r, baseCol.g, baseCol.b, alpha);
  }

  property bool _shadowPaintQueued: false

  function requestShadowPaint() {
    if (borderRoot._shadowPaintQueued) return;
    borderRoot._shadowPaintQueued = true;
    Qt.callLater(function() {
      borderRoot._shadowPaintQueued = false;
      if (innerOverlayLoader.item && innerOverlayLoader.item.shadowCanvasRef) {
        innerOverlayLoader.item.shadowCanvasRef.requestPaint();
      }
    });
  }

  onShadowSizeChanged: requestShadowPaint()
  onHasShadowChanged: requestShadowPaint()
  onShowTopLeftCornerChanged: requestShadowPaint()
  onShowTopRightCornerChanged: requestShadowPaint()
  onShowBottomLeftCornerChanged: requestShadowPaint()
  onShowBottomRightCornerChanged: requestShadowPaint()
  onEffectiveDockedTopChanged: requestShadowPaint()
  onEffectiveDockedBottomChanged: requestShadowPaint()
  onEffectiveDockedLeftChanged: requestShadowPaint()
  onEffectiveDockedRightChanged: requestShadowPaint()

  readonly property var activePopupData: (barRoot && barRoot.activePopupData) ? barRoot.activePopupData : null
  onActivePopupDataChanged: requestShadowPaint()

  // Top Border Strip (active when no docked top bar is present)
  Loader {
    active: borderRoot.barRoot.barVisible && borderRoot.screenBorderActive && !borderRoot.hasDockedTop
    sourceComponent: Component {
  PanelWindow {
    id: topBorderWindow
    screen: borderRoot.screen
    visible: true
    color: "transparent"
    mask: Region {}

    anchors {
      top: true
      left: true
      right: true
    }
    exclusionMode: borderRoot.hasAnyFloatingBar ? ExclusionMode.Ignore : ExclusionMode.Normal
    exclusiveZone: borderRoot.hasAnyFloatingBar ? -1 : borderRoot.borderThickness
    implicitHeight: borderRoot.borderThickness

    Rectangle {
      anchors.fill: parent
      color: borderRoot.resolveBarColorForPos("top")
      Behavior on color { ColorAnimation { duration: 180 } }
    }
  }
    }
  }

  // Bottom Border Strip (active when no docked bottom bar is present)
  Loader {
    active: borderRoot.barRoot.barVisible && borderRoot.screenBorderActive && !borderRoot.hasDockedBottom
    sourceComponent: Component {
  PanelWindow {
    id: bottomBorderWindow
    screen: borderRoot.screen
    visible: true
    color: "transparent"
    mask: Region {}

    anchors {
      bottom: true
      left: true
      right: true
    }
    exclusionMode: borderRoot.hasAnyFloatingBar ? ExclusionMode.Ignore : ExclusionMode.Normal
    exclusiveZone: borderRoot.hasAnyFloatingBar ? -1 : borderRoot.borderThickness
    implicitHeight: borderRoot.borderThickness

    Rectangle {
      anchors.fill: parent
      color: borderRoot.resolveBarColorForPos("bottom")
      Behavior on color { ColorAnimation { duration: 180 } }
    }
  }
    }
  }

  // Left Border Strip (active when no docked left bar is present)
  Loader {
    active: borderRoot.barRoot.barVisible && borderRoot.screenBorderActive && !borderRoot.hasDockedLeft
    sourceComponent: Component {
  PanelWindow {
    id: leftBorderWindow
    screen: borderRoot.screen
    visible: true
    color: "transparent"
    mask: Region {}

    anchors {
      left: true
      top: true
      bottom: true
    }
    exclusionMode: borderRoot.hasAnyFloatingBar ? ExclusionMode.Ignore : ExclusionMode.Normal
    exclusiveZone: borderRoot.hasAnyFloatingBar ? -1 : borderRoot.borderThickness
    implicitWidth: borderRoot.borderThickness

    Loader {
      active: borderRoot.hasAnyFloatingBar
      sourceComponent: Component {
        PanelWindow {
          screen: borderRoot.screen
          visible: true
          color: "transparent"
          mask: Region {}
          exclusionMode: ExclusionMode.Normal
          anchors {
            left: true
            top: true
            bottom: true
          }
          implicitWidth: borderRoot.borderThickness
          exclusiveZone: borderRoot.borderThickness
        }
      }
    }

    Rectangle {
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.bottom: parent.bottom
      anchors.topMargin: borderRoot.hasAnyFloatingBar ? borderRoot.effectiveDockedTop : 0
      anchors.bottomMargin: borderRoot.hasAnyFloatingBar ? borderRoot.effectiveDockedBottom : 0
      color: borderRoot.resolveBarColorForPos("left")
      Behavior on color { ColorAnimation { duration: 180 } }
    }
  }
    }
  }

  // Right Border Strip (active when no docked right bar is present)
  Loader {
    active: borderRoot.barRoot.barVisible && borderRoot.screenBorderActive && !borderRoot.hasDockedRight
    sourceComponent: Component {
  PanelWindow {
    id: rightBorderWindow
    screen: borderRoot.screen
    visible: true
    color: "transparent"
    mask: Region {}

    anchors {
      right: true
      top: true
      bottom: true
    }
    exclusionMode: borderRoot.hasAnyFloatingBar ? ExclusionMode.Ignore : ExclusionMode.Normal
    exclusiveZone: borderRoot.hasAnyFloatingBar ? -1 : borderRoot.borderThickness
    implicitWidth: borderRoot.borderThickness

    Loader {
      active: borderRoot.hasAnyFloatingBar
      sourceComponent: Component {
        PanelWindow {
          screen: borderRoot.screen
          visible: true
          color: "transparent"
          mask: Region {}
          exclusionMode: ExclusionMode.Normal
          anchors {
            right: true
            top: true
            bottom: true
          }
          implicitWidth: borderRoot.borderThickness
          exclusiveZone: borderRoot.borderThickness
        }
      }
    }

    Rectangle {
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.bottom: parent.bottom
      anchors.topMargin: borderRoot.hasAnyFloatingBar ? borderRoot.effectiveDockedTop : 0
      anchors.bottomMargin: borderRoot.hasAnyFloatingBar ? borderRoot.effectiveDockedBottom : 0
      color: borderRoot.resolveBarColorForPos("right")
      Behavior on color { ColorAnimation { duration: 180 } }
    }
  }
    }
  }

  // Full-Screen Inner Corners & Curved Inner Shadow Overlay
  // Uses ExclusionMode.Ignore (without exclusiveZone) so Hyprland never shifts or shrinks this window;
  // it always maps 1:1 to physical screen coordinates (0, 0, screen.width, screen.height).
  Loader {
    id: innerOverlayLoader
    active: borderRoot.barRoot.barVisible && (borderRoot.anyCornerVisible || (borderRoot.hasShadow && borderRoot.anyEdgeActive))
    sourceComponent: Component {
  PanelWindow {
    id: innerOverlayWindow
    readonly property var shadowCanvasRef: shadowCanvasLoader.item
    screen: borderRoot.screen
    visible: true
    color: "transparent"
    mask: Region {}
    exclusionMode: ExclusionMode.Ignore

    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }

    Item {
      id: innerViewport
      anchors.fill: parent
      anchors.topMargin: borderRoot.effectiveDockedTop
      anchors.bottomMargin: borderRoot.effectiveDockedBottom
      anchors.leftMargin: borderRoot.effectiveDockedLeft
      anchors.rightMargin: borderRoot.effectiveDockedRight

      Loader {
        id: shadowCanvasLoader
        anchors.fill: parent
        active: borderRoot.hasShadow && borderRoot.anyEdgeActive
        sourceComponent: Component {
      Canvas {
        id: shadowCanvas
        anchors.fill: parent
        visible: borderRoot.hasShadow && borderRoot.anyEdgeActive
        antialiasing: true
        renderStrategy: Canvas.Cooperative

        Component.onCompleted: requestPaint()
        onAvailableChanged: if (available) requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        function addRoundedRectCW(ctx, x, y, w, h, rtl, rtr, rbr, rbl) {
          ctx.moveTo(x + rtl, y);
          ctx.lineTo(x + w - rtr, y);
          if (rtr > 0) ctx.arcTo(x + w, y, x + w, y + rtr, rtr);
          else ctx.lineTo(x + w, y);
          ctx.lineTo(x + w, y + h - rbr);
          if (rbr > 0) ctx.arcTo(x + w, y + h, x + w - rbr, y + h, rbr);
          else ctx.lineTo(x + w, y + h);
          ctx.lineTo(x + rbl, y + h);
          if (rbl > 0) ctx.arcTo(x, y + h, x, y + h - rbl, rbl);
          else ctx.lineTo(x, y + h);
          ctx.lineTo(x, y + rtl);
          if (rtl > 0) ctx.arcTo(x, y, x + rtl, y, rtl);
          else ctx.lineTo(x, y);
          ctx.closePath();
        }

        function addRoundedRectCCW(ctx, x, y, w, h, rtl, rtr, rbr, rbl) {
          ctx.moveTo(x + rtl, y);
          if (rtl > 0) ctx.arcTo(x, y, x, y + rtl, rtl);
          else ctx.lineTo(x, y);
          ctx.lineTo(x, y + h - rbl);
          if (rbl > 0) ctx.arcTo(x, y + h, x + rbl, y + h, rbl);
          else ctx.lineTo(x, y + h);
          ctx.lineTo(x + w - rbr, y + h);
          if (rbr > 0) ctx.arcTo(x + w, y + h, x + w, y + h - rbr, rbr);
          else ctx.lineTo(x + w, y + h);
          ctx.lineTo(x + w, y + rtr);
          if (rtr > 0) ctx.arcTo(x + w, y, x + w - rtr, y, rtr);
          else ctx.lineTo(x + w, y);
          ctx.closePath();
        }

        onPaint: {
          const ctx = getContext("2d");
          const w = width;
          const h = height;
          if (w <= 0 || h <= 0) return;
          ctx.clearRect(0, 0, w, h);

          if (!borderRoot.hasShadow || !borderRoot.anyEdgeActive) return;

          const s = borderRoot.shadowSize;
          const baseR = borderRoot.cornerRadius;
          const rTL = borderRoot.showTopLeftCorner ? baseR : 0;
          const rTR = borderRoot.showTopRightCorner ? baseR : 0;
          const rBR = borderRoot.showBottomRightCorner ? baseR : 0;
          const rBL = borderRoot.showBottomLeftCorner ? baseR : 0;

          const outTL = rTL > 0 ? Math.max(0, rTL - 0.75) : 0;
          const outTR = rTR > 0 ? Math.max(0, rTR - 0.75) : 0;
          const outBR = rBR > 0 ? Math.max(0, rBR - 0.75) : 0;
          const outBL = rBL > 0 ? Math.max(0, rBL - 0.75) : 0;

          const pad = s * 2 + 4;
          const x0 = borderRoot.leftActive ? 0 : -pad;
          const y0 = borderRoot.topActive ? 0 : -pad;
          const x1 = borderRoot.rightActive ? w : w + pad;
          const y1 = borderRoot.bottomActive ? h : h + pad;
          const rw = x1 - x0;
          const rh = y1 - y0;

          ctx.save();
          ctx.beginPath();
          addRoundedRectCW(ctx, 0, 0, w, h, outTL, outTR, outBR, outBL);

          // Omit the straight bar shadow along the exact contour of the fluid popup where it touches the bar,
          // curving with the scoops, so the shadow never shines through the translucent card,
          // nor abruptly cuts across the desktop wallpaper outside the scoop!
          const ap = borderRoot.activePopupData;
          if (ap && ap.active && ap.fluidEnabled) {
            const sameScreen = !ap.screen || !borderRoot.screen || ap.screen === borderRoot.screen;
            if (sameScreen) {
              const r = ap.cornerRad || 16;
              const depth = Math.max(s, r);
              const joinTop = Boolean(ap.joinTop);
              const joinBottom = Boolean(ap.joinBottom);
              const joinLeft = Boolean(ap.joinLeft);
              const joinRight = Boolean(ap.joinRight);

              if (ap.barPos === "right" && borderRoot.rightActive) {
                const startY = Math.max(0, ap.y - borderRoot.effectiveDockedTop);
                const endY = startY + ap.height;
                if (ap.height > 0) {
                  ctx.moveTo(w, startY);
                  if (joinTop) {
                    ctx.lineTo(w - depth, startY);
                  } else {
                    ctx.arcTo(w, startY + r, w - r, startY + r, r);
                    ctx.lineTo(w - depth, startY + r);
                  }

                  if (joinBottom) {
                    ctx.lineTo(w - depth, endY);
                    ctx.lineTo(w, endY);
                  } else {
                    ctx.lineTo(w - depth, endY - r);
                    ctx.lineTo(w - r, endY - r);
                    ctx.arcTo(w, endY - r, w, endY, r);
                  }
                  ctx.lineTo(w, startY);
                  ctx.closePath();
                }
              } else if (ap.barPos === "left" && borderRoot.leftActive) {
                const startY = Math.max(0, ap.y - borderRoot.effectiveDockedTop);
                const endY = startY + ap.height;
                if (ap.height > 0) {
                  ctx.moveTo(0, startY);
                  if (joinTop) {
                    ctx.lineTo(depth, startY);
                  } else {
                    ctx.arcTo(0, startY + r, r, startY + r, r);
                    ctx.lineTo(depth, startY + r);
                  }

                  if (joinBottom) {
                    ctx.lineTo(depth, endY);
                    ctx.lineTo(0, endY);
                  } else {
                    ctx.lineTo(depth, endY - r);
                    ctx.lineTo(r, endY - r);
                    ctx.arcTo(0, endY - r, 0, endY, r);
                  }
                  ctx.lineTo(0, startY);
                  ctx.closePath();
                }
              } else if (ap.barPos === "top" && borderRoot.topActive) {
                const startX = Math.max(0, ap.x - borderRoot.effectiveDockedLeft);
                const endX = startX + ap.width;
                if (ap.width > 0) {
                  ctx.moveTo(startX, 0);
                  if (joinLeft) {
                    ctx.lineTo(startX, depth);
                  } else {
                    ctx.arcTo(startX + r, 0, startX + r, r, r);
                    ctx.lineTo(startX + r, depth);
                  }

                  if (joinRight) {
                    ctx.lineTo(endX, depth);
                    ctx.lineTo(endX, 0);
                  } else {
                    ctx.lineTo(endX - r, depth);
                    ctx.lineTo(endX - r, r);
                    ctx.arcTo(endX - r, 0, endX, 0, r);
                  }
                  ctx.lineTo(startX, 0);
                  ctx.closePath();
                }
              } else if (ap.barPos === "bottom" && borderRoot.bottomActive) {
                const startX = Math.max(0, ap.x - borderRoot.effectiveDockedLeft);
                const endX = startX + ap.width;
                if (ap.width > 0) {
                  ctx.moveTo(startX, h);
                  if (joinLeft) {
                    ctx.lineTo(startX, h - depth);
                  } else {
                    ctx.arcTo(startX + r, h, startX + r, h - r, r);
                    ctx.lineTo(startX + r, h - depth);
                  }

                  if (joinRight) {
                    ctx.lineTo(endX, h - depth);
                    ctx.lineTo(endX, h);
                  } else {
                    ctx.lineTo(endX - r, h - depth);
                    ctx.lineTo(endX - r, h - r);
                    ctx.arcTo(endX - r, h, endX, h, r);
                  }
                  ctx.lineTo(startX, h);
                  ctx.closePath();
                }
              }
            }
          }
          ctx.clip("evenodd");

          const steps = Math.min(14, Math.max(8, Math.round(s * 0.75)));
          for (let i = 1; i <= steps; i++) {
            const u = i / steps;
            const inset = s * u;
            const ringAlpha = (borderRoot.shadowOpacity * 2.4 / steps) * Math.pow(1.0 - u, 1.35);
            if (ringAlpha <= 0.001) continue;

            ctx.fillStyle = Qt.rgba(0, 0, 0, ringAlpha);

            const ix = x0 + inset;
            const iy = y0 + inset;
            const iw = rw - inset * 2;
            const ih = rh - inset * 2;
            if (iw <= 0 || ih <= 0) continue;

            const maxR = Math.min(iw * 0.5, ih * 0.5);
            const inTL = rTL > 0 ? Math.min(maxR, rTL * Math.exp(-inset / (rTL * 1.1))) : 0;
            const inTR = rTR > 0 ? Math.min(maxR, rTR * Math.exp(-inset / (rTR * 1.1))) : 0;
            const inBR = rBR > 0 ? Math.min(maxR, rBR * Math.exp(-inset / (rBR * 1.1))) : 0;
            const inBL = rBL > 0 ? Math.min(maxR, rBL * Math.exp(-inset / (rBL * 1.1))) : 0;

            ctx.beginPath();
            addRoundedRectCW(ctx, x0, y0, rw, rh, outTL, outTR, outBR, outBL);
            addRoundedRectCCW(ctx, ix, iy, iw, ih, inTL, inTR, inBR, inBL);
            ctx.fill();
          }
          ctx.restore();
        }
      }
        }
      }

      InnerCorner {
        id: cornerTopLeft
        visible: borderRoot.showTopLeftCorner
        cornerPosition: "top-left"
        cornerColor: borderRoot.resolveBarColorForPos("top")
        width: borderRoot.cornerRadius
        height: borderRoot.cornerRadius
        anchors.top: parent.top
        anchors.left: parent.left
      }

      InnerCorner {
        id: cornerTopRight
        visible: borderRoot.showTopRightCorner
        cornerPosition: "top-right"
        cornerColor: borderRoot.resolveBarColorForPos("top")
        width: borderRoot.cornerRadius
        height: borderRoot.cornerRadius
        anchors.top: parent.top
        anchors.right: parent.right
      }

      InnerCorner {
        id: cornerBottomLeft
        visible: borderRoot.showBottomLeftCorner
        cornerPosition: "bottom-left"
        cornerColor: borderRoot.resolveBarColorForPos("bottom")
        width: borderRoot.cornerRadius
        height: borderRoot.cornerRadius
        anchors.bottom: parent.bottom
        anchors.left: parent.left
      }

      InnerCorner {
        id: cornerBottomRight
        visible: borderRoot.showBottomRightCorner
        cornerPosition: "bottom-right"
        cornerColor: borderRoot.resolveBarColorForPos("bottom")
        width: borderRoot.cornerRadius
        height: borderRoot.cornerRadius
        anchors.bottom: parent.bottom
        anchors.right: parent.right
      }
    }
  }
    }
  }
}
