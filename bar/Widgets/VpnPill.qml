import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../Components"
import ".."

Rectangle {
  id: vpnPill
  required property var hostRoot
  required property var hostContainer

  property bool isPinned: false
  property bool busy: false

  // Tailscale state
  property bool tailscaleInstalled: false
  property bool tailscaleConnected: false
  property string tailscaleState: ""
  property string tailscaleIp: ""

  // NetworkManager VPN connections: [{ name, type, active }]
  property var nmVpns: []

  readonly property string activeNmName: {
    for (let i = 0; i < nmVpns.length; i++) {
      if (nmVpns[i] && nmVpns[i].active) return nmVpns[i].name;
    }
    return "";
  }

  readonly property bool isConnected: tailscaleConnected || activeNmName !== ""
  readonly property string displayLabel: {
    if (activeNmName !== "") return activeNmName;
    if (tailscaleConnected) return "Tailscale";
    return "VPN";
  }

  readonly property color stateAccent: isConnected
    ? hostContainer.wAccent("vpn", hostRoot.theme.accentGreen)
    : hostContainer.wAccent("vpn", hostRoot.theme.textSecondary)

  implicitHeight: hostContainer.isVert ? (vpnVertCol.implicitHeight + 12) : (hostContainer.hidePill ? hostContainer.height : hostContainer.horizPillHeight)
  implicitWidth: hostContainer.isVert ? hostContainer.vertPillWidth : (vpnRow.implicitWidth + hostContainer.scaled(14))
  height: implicitHeight
  width: implicitWidth
  scale: vpnMouse.pressed ? 0.92 : 1.0
  Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
  radius: hostContainer.pillRadius
  Behavior on radius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
  color: hostContainer.wBg("vpn", vpnHover.hovered || vpnMouse.containsMouse || vpnPill.isPinned)
  border.color: hostContainer.wBorder("vpn")
  border.width: hostContainer.hasCustomColor("vpn") ? 1 : 0
  Behavior on color { ColorAnimation { duration: 150 } }
  Accessible.role: Accessible.Button
  Accessible.name: "VPN: " + (isConnected ? displayLabel : "Disconnected")

  HoverHandler { id: vpnHover }

  Process {
    id: pollProc
    command: [
      "sh", "-c",
      "if command -v tailscale >/dev/null 2>&1; then " +
      "  echo 'TS_INST:1'; " +
      "  ts_json=$(tailscale status --json 2>/dev/null); " +
      "  if [ -n \"$ts_json\" ]; then " +
      "    printf '%s' \"$ts_json\" | python3 -c \"import sys,json; d=json.load(sys.stdin); ips=d.get('Self',{}).get('TailscaleIPs') or []; print('TS_STATE:' + str(d.get('BackendState',''))); print('TS_IP:' + (ips[0] if ips else ''))\" 2>/dev/null; " +
      "  fi; " +
      "else echo 'TS_INST:0'; fi; " +
      "if command -v nmcli >/dev/null 2>&1; then " +
      "  nmcli -t -f NAME,TYPE,STATE connection show 2>/dev/null | awk -F: '$2==\"vpn\" || $2==\"wireguard\" {print \"NM:\" $1 \"|\" $2 \"|\" $3}'; " +
      "fi"
    ]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.trim().split("\n");
        let tsInst = false;
        let tsState = "";
        let tsIp = "";
        const list = [];
        for (let i = 0; i < lines.length; i++) {
          const l = lines[i].trim();
          if (l.startsWith("TS_INST:")) tsInst = (l.substring(8).trim() === "1");
          else if (l.startsWith("TS_STATE:")) tsState = l.substring(9).trim();
          else if (l.startsWith("TS_IP:")) tsIp = l.substring(6).trim();
          else if (l.startsWith("NM:")) {
            const parts = l.substring(3).split("|");
            if (parts.length >= 3 && parts[0]) {
              list.push({
                name: parts[0],
                type: parts[1],
                active: parts[2] === "activated"
              });
            }
          }
        }
        vpnPill.tailscaleInstalled = tsInst;
        vpnPill.tailscaleState = tsState;
        vpnPill.tailscaleConnected = (tsState === "Running");
        vpnPill.tailscaleIp = tsIp;
        vpnPill.nmVpns = list;
        vpnPill.busy = false;
      }
    }
  }

  Process {
    id: actionProc
    running: false
    onExited: {
      vpnPill.busy = false;
      if (!pollProc.running) pollProc.running = true;
    }
  }

  function refreshStatus() {
    if (!pollProc.running) pollProc.running = true;
  }

  function toggleTailscale() {
    if (actionProc.running) return;
    vpnPill.busy = true;
    actionProc.command = vpnPill.tailscaleConnected ? ["tailscale", "down"] : ["tailscale", "up"];
    actionProc.running = true;
  }

  function toggleNmVpn(name, currentlyActive) {
    if (actionProc.running || !name) return;
    vpnPill.busy = true;
    actionProc.command = ["nmcli", "connection", currentlyActive ? "down" : "up", name];
    actionProc.running = true;
  }

  function quickToggle() {
    if (vpnPill.activeNmName !== "") {
      toggleNmVpn(vpnPill.activeNmName, true);
    } else if (vpnPill.tailscaleConnected) {
      toggleTailscale();
    } else if (vpnPill.nmVpns.length > 0) {
      toggleNmVpn(vpnPill.nmVpns[0].name, false);
    } else if (vpnPill.tailscaleInstalled) {
      toggleTailscale();
    } else {
      vpnPill.isPinned = !vpnPill.isPinned;
    }
  }

  Timer {
    interval: vpnProvider.isDetailsActive ? 3000 : 8000
    running: true
    repeat: true
    onTriggered: vpnPill.refreshStatus()
  }

  SharedPopupProvider {
    id: vpnProvider
    target: vpnPill
    barItem: hostContainer
    hostRoot: vpnPill.hostRoot
    hovered: vpnHover.hovered || vpnMouse.containsMouse
    pinned: vpnPill.isPinned
    title: "VPN"
    icon: vpnPill.isConnected ? "󰦝" : "󰦞"
    accent: vpnPill.stateAccent
    preferredWidth: 268
    onActivated: vpnPill.refreshStatus()

    contentComponent: Component {
      ColumnLayout {
        spacing: 8
        readonly property var th: vpnProvider.theme

        // Header: "VPN" + status text + Refresh button (matching WifiPill/VolumePill)
        RowLayout {
          Layout.fillWidth: true
          Layout.leftMargin: 2
          Layout.rightMargin: 2
          spacing: 8

          Text {
            text: "VPN"
            font.family: vpnProvider.font
            font.pixelSize: 13
            font.bold: true
            color: th.textPrimary
          }

          Item { Layout.fillWidth: true }

          Text {
            text: vpnPill.busy ? "Working…" : (vpnPill.isConnected ? "Connected" : "Disconnected")
            font.family: vpnProvider.font
            font.pixelSize: 10
            font.bold: true
            color: vpnPill.isConnected ? th.accentGreen : th.textMuted
          }

          Rectangle {
            width: 24
            height: 24
            radius: 6
            color: vpnRefHov.hovered ? Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08) : "transparent"
            Behavior on color { ColorAnimation { duration: 120 } }
            HoverHandler { id: vpnRefHov }

            Text {
              anchors.centerIn: parent
              text: "󰑐"
              font.family: vpnProvider.font
              font.pixelSize: 12
              color: vpnRefHov.hovered ? th.textPrimary : th.textSecondary
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: vpnPill.refreshStatus()
            }
          }
        }

        // Tailscale Card
        Rectangle {
          visible: vpnPill.tailscaleInstalled
          Layout.fillWidth: true
          implicitHeight: tsRow.implicitHeight + 16
          radius: 8
          color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.05)
          border.color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)
          border.width: 1

          RowLayout {
            id: tsRow
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.margins: 8
            spacing: 10

            Text {
              text: vpnPill.tailscaleConnected ? "󰦝" : "󰦞"
              font.family: vpnProvider.font
              font.pixelSize: 16
              color: vpnPill.tailscaleConnected ? th.accentGreen : th.textSecondary
              Layout.leftMargin: 2
              Behavior on color { ColorAnimation { duration: 150 } }
            }

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 1

              Text {
                text: "Tailscale"
                font.family: vpnProvider.font
                font.pixelSize: 11
                font.bold: true
                color: th.textPrimary
              }

              Text {
                text: vpnPill.tailscaleConnected
                  ? (vpnPill.tailscaleIp !== "" ? vpnPill.tailscaleIp : "Running")
                  : (vpnPill.tailscaleState !== "" ? vpnPill.tailscaleState : "Stopped")
                font.family: vpnProvider.font
                font.pixelSize: 10
                color: vpnPill.tailscaleConnected ? th.textSecondary : th.textMuted
                elide: Text.ElideRight
                Layout.fillWidth: true
              }
            }

            // Fluent Pill Toggle Switch (matching WifiPill)
            Rectangle {
              width: 38
              height: 20
              radius: 10
              opacity: vpnPill.busy ? 0.5 : 1.0
              color: vpnPill.tailscaleConnected
                ? th.accentPrimary
                : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.12)
              border.color: vpnPill.tailscaleConnected ? "transparent" : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.22)
              border.width: 1
              Behavior on color { ColorAnimation { duration: 160 } }

              Rectangle {
                width: 14
                height: 14
                radius: 7
                y: 3
                x: vpnPill.tailscaleConnected ? (parent.width - width - 3) : 3
                color: vpnPill.tailscaleConnected ? th.bgBase : th.textSecondary
                Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 160 } }
              }

              MouseArea {
                anchors.fill: parent
                enabled: !vpnPill.busy
                cursorShape: Qt.PointingHandCursor
                onClicked: vpnPill.toggleTailscale()
              }
            }
          }
        }

        // NetworkManager VPN Connections
        Repeater {
          model: vpnPill.nmVpns
          delegate: Rectangle {
            required property var modelData
            Layout.fillWidth: true
            implicitHeight: nmRow.implicitHeight + 16
            radius: 8
            color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.05)
            border.color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)
            border.width: 1

            RowLayout {
              id: nmRow
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              anchors.margins: 8
              spacing: 10

              Text {
                text: modelData.active ? "󰦝" : "󰦞"
                font.family: vpnProvider.font
                font.pixelSize: 16
                color: modelData.active ? th.accentGreen : th.textSecondary
                Layout.leftMargin: 2
                Behavior on color { ColorAnimation { duration: 150 } }
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                  text: modelData.name
                  font.family: vpnProvider.font
                  font.pixelSize: 11
                  font.bold: true
                  color: th.textPrimary
                  elide: Text.ElideRight
                  Layout.fillWidth: true
                }

                Text {
                  text: modelData.type.toUpperCase() + (modelData.active ? " · Active" : " · Inactive")
                  font.family: vpnProvider.font
                  font.pixelSize: 10
                  color: modelData.active ? th.textSecondary : th.textMuted
                }
              }

              Rectangle {
                width: 38
                height: 20
                radius: 10
                opacity: vpnPill.busy ? 0.5 : 1.0
                color: modelData.active
                  ? th.accentPrimary
                  : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.12)
                border.color: modelData.active ? "transparent" : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.22)
                border.width: 1
                Behavior on color { ColorAnimation { duration: 160 } }

                Rectangle {
                  width: 14
                  height: 14
                  radius: 7
                  y: 3
                  x: modelData.active ? (parent.width - width - 3) : 3
                  color: modelData.active ? th.bgBase : th.textSecondary
                  Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                  Behavior on color { ColorAnimation { duration: 160 } }
                }

                MouseArea {
                  anchors.fill: parent
                  enabled: !vpnPill.busy
                  cursorShape: Qt.PointingHandCursor
                  onClicked: vpnPill.toggleNmVpn(modelData.name, modelData.active)
                }
              }
            }
          }
        }

        // Empty state
        Text {
          visible: !vpnPill.tailscaleInstalled && vpnPill.nmVpns.length === 0
          text: "No VPN profiles or Tailscale detected."
          font.family: vpnProvider.font
          font.pixelSize: 11
          color: th.textMuted
          Layout.fillWidth: true
        }
      }
    }
  }

  PillIndicator {
    hostRoot: vpnPill.hostRoot
    hostContainer: vpnPill.hostContainer
    active: vpnMouse.pressed || vpnPill.isPinned
    hovered: vpnHover.hovered || vpnMouse.containsMouse
    accentColor: vpnPill.stateAccent
  }

  Row {
    id: vpnRow
    visible: !hostContainer.isVert
    anchors.centerIn: parent
    spacing: 5

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: vpnPill.isConnected ? "󰦝" : "󰦞"
      color: vpnPill.stateAccent
      font.pixelSize: hostContainer.scaled(14)
      font.family: hostRoot.font
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: vpnPill.displayLabel
      color: vpnPill.isConnected ? hostRoot.theme.textPrimary : hostRoot.theme.textSecondary
      font.pixelSize: hostContainer.scaled(11)
      font.bold: vpnPill.isConnected
      font.family: hostRoot.font
    }
  }

  Column {
    id: vpnVertCol
    visible: hostContainer.isVert
    anchors.centerIn: parent
    spacing: 2

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: vpnPill.isConnected ? "󰦝" : "󰦞"
      color: vpnPill.stateAccent
      font.pixelSize: hostContainer.scaled(14)
      font.family: hostRoot.font
    }
  }

  MouseArea {
    id: vpnMouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: (mouse) => {
      if (mouse.button === Qt.RightButton) {
        vpnPill.quickToggle();
      } else {
        vpnPill.isPinned = !vpnPill.isPinned;
      }
    }
  }
}
