import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import "../Components"
import "../../utils"
import ".."

Item {
  id: pinnedRoot
  required property var hostRoot
  required property var hostContainer

  readonly property bool isLua: HyprlandEnv.isLua

  readonly property bool isVert: Boolean(hostContainer && hostContainer.isVert)
  readonly property int iconTileSize: hostContainer.isVert
    ? hostContainer.vertPillWidth
    : (hostContainer.hidePill ? hostContainer.height : hostContainer.horizPillHeight)
  readonly property int iconGlyphSize: Math.max(14, Math.round(hostContainer.scaled(16)))

  Timer {
    id: toplevelRefreshTimer
    interval: 100
    repeat: false
    onTriggered: Hyprland.refreshToplevels()
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (!event || !event.name) return;
      const n = event.name;
      if (n === "openwindow" || n === "closewindow" || n === "destroywindow" || n === "activewindowv2") {
        toplevelRefreshTimer.restart();
      }
    }
  }

  Component.onCompleted: Hyprland.refreshToplevels()

  function findDesktopEntry(appId) {
    if (!appId) return null;
    const target = String(appId).trim().toLowerCase();
    if (!target) return null;
    const entries = (DesktopEntries && DesktopEntries.applications && DesktopEntries.applications.values)
      ? DesktopEntries.applications.values
      : [];
    for (let i = 0; i < entries.length; i++) {
      const e = entries[i];
      if (!e) continue;
      const eid = String(e.id || "").toLowerCase();
      const ename = String(e.name || "").toLowerCase();
      if (eid === target || ename === target) return e;
    }
    return DesktopEntries.heuristicLookup(appId) || null;
  }

  function _normalizeMatchKey(s) {
    return String(s || "").trim().toLowerCase().replace(/\.desktop$/, "");
  }

  function findRunningWindows(entry, rawId) {
    const toplevels = (Hyprland && Hyprland.toplevels && Hyprland.toplevels.values) ? Hyprland.toplevels.values : [];
    const keys = [];
    const addKey = (val) => {
      const k = _normalizeMatchKey(val);
      if (k && keys.indexOf(k) === -1) keys.push(k);
      const lastSeg = k.split(".").pop();
      if (lastSeg && lastSeg.length >= 3 && keys.indexOf(lastSeg) === -1) keys.push(lastSeg);
    };
    addKey(rawId);
    if (entry) {
      addKey(entry.id);
      addKey(entry.startupClass);
      addKey(entry.name);
      if (entry.execString) {
        const bin = String(entry.execString).trim().split(/\s+/)[0].split("/").pop();
        addKey(bin);
      }
    }

    const matches = [];
    let anyFocused = false;
    for (let i = 0; i < toplevels.length; i++) {
      const t = toplevels[i];
      if (!t || !t.address) continue;
      const ipc = t.lastIpcObject;
      if (ipc && (ipc.mapped === false || ipc.hidden === true)) continue;
      const cls = _normalizeMatchKey((ipc && (ipc.class || ipc.initialClass)) || (t.wayland && t.wayland.appId) || "");
      const clsTail = cls.split(".").pop();
      if (!cls) continue;
      if (keys.indexOf(cls) !== -1 || (clsTail && keys.indexOf(clsTail) !== -1)) {
        matches.push(t);
        if (Boolean(t.activated)) anyFocused = true;
      }
    }
    if (matches.length === 0) return null;
    return { windows: matches, focused: anyFocused };
  }

  readonly property var resolvedItems: {
    void BarConfig.panelsRevision;
    const ids = Array.isArray(BarConfig.pinnedApps) ? BarConfig.pinnedApps : [];
    const out = [];
    for (let i = 0; i < ids.length; i++) {
      const e = pinnedRoot.findDesktopEntry(ids[i]);
      if (e) out.push({ rawId: String(ids[i]), entry: e });
    }
    return out;
  }

  Process {
    id: settingsProc
    command: ["qs", "ipc", "call", "settings", "open", "bar"]
    running: false
  }

  function focusToplevel(toplevel) {
    if (!toplevel) return;
    const wsObj = toplevel.workspace;
    if (wsObj && typeof wsObj.activate === "function") {
      wsObj.activate();
    }
    if (toplevel.wayland && typeof toplevel.wayland.activate === "function") {
      toplevel.wayland.activate();
    }
    if (toplevel.address) {
      let addr = String(toplevel.address);
      if (!addr.startsWith("0x")) addr = "0x" + addr;
      if (pinnedRoot.isLua) {
        Hyprland.dispatch('hl.dsp.focus({ window = "address:' + addr + '" })');
      } else {
        Hyprland.dispatch("focuswindow address:" + addr);
      }
    }
  }

  function focusOrCycleRunning(runState) {
    if (!runState || !runState.windows || runState.windows.length === 0) return;
    if (runState.windows.length === 1) {
      focusToplevel(runState.windows[0]);
      return;
    }
    const curIdx = runState.windows.findIndex(t => Boolean(t.activated));
    const nextIdx = curIdx >= 0 ? (curIdx + 1) % runState.windows.length : 0;
    focusToplevel(runState.windows[nextIdx]);
  }

  implicitWidth: isVert
    ? hostContainer.vertPillWidth
    : (resolvedItems.length > 0 ? itemsGrid.implicitWidth : emptyBtn.implicitWidth)
  implicitHeight: isVert
    ? (resolvedItems.length > 0 ? itemsGrid.implicitHeight : emptyBtn.implicitHeight)
    : (hostContainer.hidePill ? hostContainer.height : hostContainer.horizPillHeight)
  width: implicitWidth
  height: implicitHeight

  // Empty state button when no apps are pinned yet
  Rectangle {
    id: emptyBtn
    visible: pinnedRoot.resolvedItems.length === 0
    anchors.centerIn: parent
    implicitWidth: pinnedRoot.isVert ? hostContainer.vertPillWidth : (emptyRow.implicitWidth + hostContainer.scaled(14))
    implicitHeight: pinnedRoot.isVert ? hostContainer.scaled(28) : (hostContainer.hidePill ? hostContainer.height : hostContainer.horizPillHeight)
    width: implicitWidth
    height: implicitHeight
    radius: hostContainer.pillRadius
    color: hostContainer.wBg("pinnedApps", emptyMouse.containsMouse)
    border.color: hostContainer.wBorder("pinnedApps")
    border.width: hostContainer.hasCustomColor("pinnedApps") ? 1 : 0
    scale: emptyMouse.pressed ? 0.92 : 1.0
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 140 } }

    Row {
      id: emptyRow
      anchors.centerIn: parent
      spacing: 5

      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: "󰐃"
        font.family: hostRoot.font
        font.pixelSize: hostContainer.scaled(13)
        color: hostContainer.wAccent("pinnedApps", hostRoot.theme.accentPrimary)
      }

      Text {
        visible: !pinnedRoot.isVert
        anchors.verticalCenter: parent.verticalCenter
        text: "Pin Apps"
        font.family: hostRoot.font
        font.pixelSize: hostContainer.scaled(11)
        color: hostRoot.theme.textSecondary
      }
    }

    MouseArea {
      id: emptyMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: if (!settingsProc.running) settingsProc.running = true
    }
  }

  // Pinned app icons strip
  Grid {
    id: itemsGrid
    visible: pinnedRoot.resolvedItems.length > 0
    anchors.centerIn: parent
    columns: pinnedRoot.isVert ? 1 : Math.max(1, pinnedRoot.resolvedItems.length)
    spacing: pinnedRoot.isVert ? 4 : 4

    Repeater {
      model: pinnedRoot.resolvedItems
      delegate: Rectangle {
        id: appBtn
        required property var modelData
        readonly property var entry: modelData.entry
        readonly property string iconName: String(entry.icon || "")
        readonly property string iconPath: iconName !== "" ? (Quickshell.iconPath(iconName, true) || "") : ""
        readonly property bool isFileIcon: iconPath.startsWith("file://") || iconPath.startsWith("/")

        // Track running / focused window state reactively
        readonly property var runState: {
          void Hyprland.toplevels.values;
          void Hyprland.focusedWorkspace;
          return pinnedRoot.findRunningWindows(entry, modelData.rawId);
        }
        readonly property bool isRunning: runState !== null
        readonly property bool isFocused: runState !== null && runState.focused

        implicitWidth: pinnedRoot.isVert ? hostContainer.vertPillWidth : hostContainer.scaled(28)
        implicitHeight: pinnedRoot.isVert ? hostContainer.scaled(28) : (hostContainer.hidePill ? hostContainer.height : hostContainer.horizPillHeight)
        width: implicitWidth
        height: implicitHeight
        radius: hostContainer.pillRadius
        scale: appMouse.pressed ? 0.88 : (appHover.hovered ? 1.06 : 1.0)
        color: hostContainer.wBg("pinnedApps", appHover.hovered || appMouse.containsMouse)
        border.color: hostContainer.wBorder("pinnedApps")
        border.width: hostContainer.hasCustomColor("pinnedApps") ? 1 : 0

        Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 140 } }

        Accessible.role: Accessible.Button
        Accessible.name: String(entry.name || modelData.rawId)

        HoverHandler { id: appHover }

        IconImage {
          id: themeIcon
          anchors.centerIn: parent
          implicitSize: pinnedRoot.iconGlyphSize
          source: (!appBtn.isFileIcon && appBtn.iconPath !== "") ? appBtn.iconPath : ""
          visible: source !== "" && status === Image.Ready
        }

        Image {
          id: fileIcon
          anchors.centerIn: parent
          width: pinnedRoot.iconGlyphSize
          height: pinnedRoot.iconGlyphSize
          source: appBtn.isFileIcon
            ? (appBtn.iconPath.startsWith("/") ? ("file://" + appBtn.iconPath) : appBtn.iconPath)
            : ""
          sourceSize.width: pinnedRoot.iconGlyphSize * 2
          sourceSize.height: pinnedRoot.iconGlyphSize * 2
          fillMode: Image.PreserveAspectFit
          asynchronous: true
          smooth: true
          visible: source !== "" && status === Image.Ready && themeIcon.status !== Image.Ready
        }

        Text {
          anchors.centerIn: parent
          visible: themeIcon.status !== Image.Ready && fileIcon.status !== Image.Ready
          text: String(appBtn.entry.name || "A").slice(0, 1).toUpperCase()
          font.family: hostRoot.font
          font.pixelSize: hostContainer.scaled(12)
          font.bold: true
          color: hostContainer.wAccent("pinnedApps", hostRoot.theme.accentPrimary)
        }

        // Windows-style running / focused indicator dot
        Rectangle {
          visible: appBtn.isRunning
          anchors.horizontalCenter: pinnedRoot.isVert ? undefined : parent.horizontalCenter
          anchors.bottom: pinnedRoot.isVert ? undefined : parent.bottom
          anchors.bottomMargin: pinnedRoot.isVert ? 0 : 2
          anchors.verticalCenter: pinnedRoot.isVert ? parent.verticalCenter : undefined
          anchors.left: pinnedRoot.isVert ? parent.left : undefined
          anchors.leftMargin: pinnedRoot.isVert ? 2 : 0
          width: pinnedRoot.isVert ? 3 : (appBtn.isFocused ? 12 : 5)
          height: pinnedRoot.isVert ? (appBtn.isFocused ? 12 : 5) : 3
          radius: 1.5
          color: appBtn.isFocused
            ? hostContainer.wAccent("pinnedApps", hostRoot.theme.accentPrimary)
            : hostRoot.theme.textSecondary
          opacity: appBtn.isFocused ? 1.0 : 0.75

          Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
          Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
          Behavior on color { ColorAnimation { duration: 140 } }
        }

        MouseArea {
          id: appMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
          onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
              if (appBtn.runState) pinnedRoot.focusOrCycleRunning(appBtn.runState);
            } else {
              try { appBtn.entry.execute(); } catch (e) {}
            }
          }
        }
      }
    }
  }
}
