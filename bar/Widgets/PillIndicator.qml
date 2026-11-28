import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../Components"
import ".."

Item {
    required property var hostRoot
    required property var hostContainer
  id: indRoot
  anchors.fill: parent
  property bool active: false
  property bool hovered: false
  property bool showInactiveDot: false
  property color accentColor: hostRoot.theme.accentPrimary
  readonly property bool isWindows: hostContainer.activeStyle === "windows"
  readonly property bool isLineMode: hostContainer.activeStyle === "underline" || hostContainer.activeStyle === "both" || isWindows

  // Active indicator underline (horizontal bar)
  Rectangle {
    visible: indRoot.isLineMode && !hostContainer.isVert
    anchors.bottom: parent.bottom
    anchors.bottomMargin: indRoot.isWindows ? 0 : (hostContainer.hidePill ? 2 : 1)
    anchors.horizontalCenter: parent.horizontalCenter
    width: indRoot.isWindows
      ? (function() {
          const pw = Math.round(parent.width);
          const raw = indRoot.active
            ? Math.round(Math.min(18, Math.max(12, pw * 0.5)))
            : (indRoot.hovered ? 10 : (indRoot.showInactiveDot ? 6 : 0));
          if (raw === 0) return 0;
          return (pw % 2 !== raw % 2) ? (raw - 1) : raw;
        })()
      : ((indRoot.active || indRoot.hovered) ? Math.max(8, parent.width - 8) : 0)
    height: indRoot.isWindows ? 3 : 2
    radius: indRoot.isWindows ? 1.5 : 1
    color: indRoot.active ? indRoot.accentColor : (indRoot.isWindows ? hostRoot.theme.textSecondary : hostRoot.theme.textMuted)
    opacity: indRoot.active ? 1.0 : (indRoot.hovered ? 0.9 : ((indRoot.isWindows && indRoot.showInactiveDot) ? 0.75 : 0.0))
    Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 150 } }
    Behavior on color { ColorAnimation { duration: 150 } }
  }

  // Active indicator vertical bar line (vertical bar)
  Rectangle {
    visible: indRoot.isLineMode && hostContainer.isVert
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: hostContainer.barPos === "right" ? parent.left : undefined
    anchors.right: hostContainer.barPos === "left" ? parent.right : undefined
    anchors.leftMargin: 1
    anchors.rightMargin: 1
    width: indRoot.isWindows ? 3 : 2
    height: indRoot.isWindows
      ? (function() {
          const ph = Math.round(parent.height);
          const raw = indRoot.active
            ? Math.round(Math.min(18, Math.max(12, ph * 0.5)))
            : (indRoot.hovered ? 10 : (indRoot.showInactiveDot ? 6 : 0));
          if (raw === 0) return 0;
          return (ph % 2 !== raw % 2) ? (raw - 1) : raw;
        })()
      : ((indRoot.active || indRoot.hovered) ? Math.max(8, parent.height - 8) : 0)
    radius: indRoot.isWindows ? 1.5 : 1
    color: indRoot.active ? indRoot.accentColor : (indRoot.isWindows ? hostRoot.theme.textSecondary : hostRoot.theme.textMuted)
    opacity: indRoot.active ? 1.0 : (indRoot.hovered ? 0.9 : ((indRoot.isWindows && indRoot.showInactiveDot) ? 0.75 : 0.0))
    Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 150 } }
    Behavior on color { ColorAnimation { duration: 150 } }
  }
}
