import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Io
import "../Components"
import ".."

Rectangle {
  id: kbPill
  required property var hostRoot
  required property var hostContainer

  property bool isPinned: false
  property string keyboardName: ""
  property string activeKeymap: "US"
  property string shortCode: "US"
  property var layoutList: []
  property int activeLayoutIndex: 0
  property bool capsLockOn: false

  function _abbreviateKeymap(keymap, layouts, idx) {
    if (Array.isArray(layouts) && idx >= 0 && idx < layouts.length && layouts[idx]) {
      return String(layouts[idx]).trim().toUpperCase().slice(0, 3);
    }
    const s = String(keymap || "").trim();
    if (!s) return "KB";
    const paren = s.match(/\(([^)]+)\)/);
    if (paren && paren[1] && paren[1].length <= 4) {
      return paren[1].toUpperCase();
    }
    return s.slice(0, 2).toUpperCase();
  }

  implicitHeight: hostContainer.isVert ? (kbVertCol.implicitHeight + 12) : (hostContainer.hidePill ? hostContainer.height : hostContainer.horizPillHeight)
  implicitWidth: hostContainer.isVert ? hostContainer.vertPillWidth : (kbRow.implicitWidth + hostContainer.scaled(14))
  height: implicitHeight
  width: implicitWidth
  scale: kbMouse.pressed ? 0.92 : 1.0
  Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
  radius: hostContainer.pillRadius
  Behavior on radius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
  color: hostContainer.wBg("keyboardLayout", kbHover.hovered || kbMouse.containsMouse || kbPill.isPinned)
  border.color: hostContainer.wBorder("keyboardLayout")
  border.width: hostContainer.hasCustomColor("keyboardLayout") ? 1 : 0
  Behavior on color { ColorAnimation { duration: 150 } }
  Accessible.role: Accessible.Button
  Accessible.name: "Keyboard Layout: " + activeKeymap

  HoverHandler { id: kbHover }

  Process {
    id: devicesProc
    command: ["hyprctl", "devices", "-j"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const data = JSON.parse(text);
          const kbs = (data && Array.isArray(data.keyboards)) ? data.keyboards : [];
          let chosen = null;
          for (let i = 0; i < kbs.length; i++) {
            if (kbs[i] && kbs[i].main) { chosen = kbs[i]; break; }
          }
          if (!chosen && kbs.length > 0) {
            for (let i = 0; i < kbs.length; i++) {
              if (kbs[i] && kbs[i].active_keymap) { chosen = kbs[i]; break; }
            }
          }
          if (!chosen) return;
          kbPill.keyboardName = String(chosen.name || "");
          kbPill.activeKeymap = String(chosen.active_keymap || "Unknown");
          const rawLayouts = String(chosen.layout || "").split(",").map(s => s.trim()).filter(Boolean);
          kbPill.layoutList = rawLayouts;
          kbPill.activeLayoutIndex = Number(chosen.active_layout_index || 0);
          kbPill.capsLockOn = Boolean(chosen.capsLock);
          kbPill.shortCode = kbPill._abbreviateKeymap(kbPill.activeKeymap, rawLayouts, kbPill.activeLayoutIndex);
        } catch (e) {
          // Ignore transient parse failures
        }
      }
    }
  }

  Process {
    id: switchProc
    running: false
    onExited: {
      if (!devicesProc.running) devicesProc.running = true;
    }
  }

  function switchLayout(target) {
    const dev = kbPill.keyboardName !== "" ? kbPill.keyboardName : "all";
    switchProc.command = ["hyprctl", "switchxkblayout", dev, String(target)];
    switchProc.running = true;
  }

  Timer {
    id: kbRefreshDebounce
    interval: 120
    repeat: false
    onTriggered: if (!devicesProc.running) devicesProc.running = true
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (!event || !event.name) return;
      if (event.name === "activelayout" || event.name === "configreloaded") {
        kbRefreshDebounce.restart();
      }
    }
  }

  Timer {
    interval: 2500
    running: kbProvider.isDetailsActive
    repeat: true
    onTriggered: if (!devicesProc.running) devicesProc.running = true
  }

  SharedPopupProvider {
    id: kbProvider
    target: kbPill
    barItem: hostContainer
    hostRoot: kbPill.hostRoot
    hovered: kbHover.hovered || kbMouse.containsMouse
    pinned: kbPill.isPinned
    title: "Keyboard Layout"
    icon: "󰌌"
    accent: hostContainer.wAccent("keyboardLayout", hostRoot.theme.accentPrimary)
    preferredWidth: 240
    onActivated: { if (!devicesProc.running) devicesProc.running = true; }

    contentComponent: Component {
      ColumnLayout {
        spacing: 8
        readonly property var th: kbProvider.theme

        RowLayout {
          Layout.fillWidth: true
          spacing: 8

          Text {
            text: "Keyboard Layout"
            font.family: kbProvider.font
            font.pixelSize: 13
            font.bold: true
            color: th.textPrimary
          }

          Item { Layout.fillWidth: true }

          Rectangle {
            visible: kbPill.capsLockOn
            implicitWidth: capsTxt.implicitWidth + 10
            implicitHeight: 18
            radius: 9
            color: Qt.rgba(th.accentOrange.r, th.accentOrange.g, th.accentOrange.b, 0.2)
            border.color: th.accentOrange
            border.width: 1

            Text {
              id: capsTxt
              anchors.centerIn: parent
              text: "CAPS"
              font.family: kbProvider.font
              font.pixelSize: 9
              font.bold: true
              color: th.accentOrange
            }
          }
        }

        Rectangle {
          Layout.fillWidth: true
          implicitHeight: activeCol.implicitHeight + 16
          radius: 8
          color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.05)
          border.color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)
          border.width: 1

          ColumnLayout {
            id: activeCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 8
            spacing: 4

            Text {
              text: "Active Keymap"
              font.family: kbProvider.font
              font.pixelSize: 10
              font.bold: true
              color: th.textSecondary
            }

            Text {
              text: kbPill.activeKeymap
              font.family: kbProvider.font
              font.pixelSize: 12
              font.bold: true
              color: kbProvider.accent
              elide: Text.ElideRight
              Layout.fillWidth: true
            }
          }
        }

        // Configured layouts selector (shown when multiple layouts exist)
        Rectangle {
          visible: kbPill.layoutList.length > 1
          Layout.fillWidth: true
          implicitHeight: laySelCol.implicitHeight + 16
          radius: 8
          color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.05)
          border.color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)
          border.width: 1

          ColumnLayout {
            id: laySelCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 8
            spacing: 6

            Text {
              text: "Switch Layout"
              font.family: kbProvider.font
              font.pixelSize: 10
              font.bold: true
              color: th.textSecondary
            }

            Flow {
              Layout.fillWidth: true
              spacing: 6

              Repeater {
                model: kbPill.layoutList
                delegate: Rectangle {
                  required property string modelData
                  required property int index
                  readonly property bool isSel: index === kbPill.activeLayoutIndex

                  implicitWidth: lTxt.implicitWidth + 16
                  implicitHeight: 26
                  radius: 6
                  color: isSel ? th.bgSelected : (lChipHov.hovered ? th.bgHover : th.bgBase)
                  border.color: isSel ? kbProvider.accent : th.bgBorder
                  border.width: 1
                  Behavior on color { ColorAnimation { duration: 140 } }

                  HoverHandler { id: lChipHov }

                  Text {
                    id: lTxt
                    anchors.centerIn: parent
                    text: modelData.toUpperCase()
                    font.family: kbProvider.font
                    font.pixelSize: 10
                    font.bold: isSel
                    color: isSel ? kbProvider.accent : th.textPrimary
                  }

                  MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: kbPill.switchLayout(index)
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  PillIndicator {
    hostRoot: kbPill.hostRoot
    hostContainer: kbPill.hostContainer
    active: kbMouse.pressed || kbPill.isPinned || kbPill.capsLockOn
    hovered: kbHover.hovered || kbMouse.containsMouse
    accentColor: kbPill.capsLockOn
      ? hostRoot.theme.accentOrange
      : hostContainer.wAccent("keyboardLayout", hostRoot.theme.accentPrimary)
  }

  Row {
    id: kbRow
    visible: !hostContainer.isVert
    anchors.centerIn: parent
    spacing: 5

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "󰌌"
      color: kbPill.capsLockOn
        ? hostRoot.theme.accentOrange
        : hostContainer.wAccent("keyboardLayout", hostRoot.theme.accentPrimary)
      font.pixelSize: hostContainer.scaled(13)
      font.family: hostRoot.font
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: kbPill.shortCode
      color: hostRoot.theme.textPrimary
      font.pixelSize: hostContainer.scaled(11)
      font.bold: true
      font.family: hostRoot.font
    }
  }

  Column {
    id: kbVertCol
    visible: hostContainer.isVert
    anchors.centerIn: parent
    spacing: 2

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: "󰌌"
      color: kbPill.capsLockOn
        ? hostRoot.theme.accentOrange
        : hostContainer.wAccent("keyboardLayout", hostRoot.theme.accentPrimary)
      font.pixelSize: hostContainer.scaled(13)
      font.family: hostRoot.font
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: kbPill.shortCode
      color: hostRoot.theme.textPrimary
      font.pixelSize: hostContainer.scaled(9)
      font.bold: true
      font.family: hostRoot.font
    }
  }

  MouseArea {
    id: kbMouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: (mouse) => {
      if (mouse.button === Qt.RightButton) {
        kbPill.isPinned = !kbPill.isPinned;
      } else {
        kbPill.switchLayout("next");
      }
    }
    onWheel: kbPill.switchLayout("next")
  }
}
