import QtQuick

Item {
  id: sepRoot
  required property var hostRoot
  required property var hostContainer
  property bool isDashed: false

  readonly property bool isVert: Boolean(hostContainer && hostContainer.isVert)

  // In Dashed / Dynamic Island bars, grid spacing (8px horiz / 6px vert) on both sides
  // plus this spacer (12px) yields 28px horiz (20px pill padding + 8px gap)
  // and 24px vert (16px pill padding + 8px gap) between split pills.
  // In Docked / Floating bars, renders a subtle divider line instead.
  implicitWidth: isVert ? (hostContainer ? hostContainer.width : 24) : (isDashed ? 12 : 6)
  implicitHeight: isVert ? (isDashed ? 12 : 6) : (hostContainer ? hostContainer.height : 24)

  Rectangle {
    visible: !sepRoot.isDashed
    anchors.centerIn: parent
    width: sepRoot.isVert
      ? Math.max(10, Math.round((sepRoot.hostContainer ? sepRoot.hostContainer.vertPillWidth : 20) * 0.55))
      : 1
    height: sepRoot.isVert
      ? 1
      : Math.max(10, Math.round((sepRoot.hostContainer ? sepRoot.hostContainer.horizPillHeight : 24) * 0.55))
    radius: 1
    color: sepRoot.hostRoot && sepRoot.hostRoot.theme
      ? Qt.rgba(
          sepRoot.hostRoot.theme.textMuted.r,
          sepRoot.hostRoot.theme.textMuted.g,
          sepRoot.hostRoot.theme.textMuted.b,
          0.35
        )
      : Qt.rgba(1, 1, 1, 0.25)
  }
}
