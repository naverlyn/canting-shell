import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Io
import "../Components"
import "../../utils"
import ".."

Rectangle {
  required property var hostRoot
  required property var hostContainer
  id: btPill

  property bool isPinned: false
  readonly property bool btAvailable: BluetoothService.available
  readonly property bool btEnabled: BluetoothService.enabled
  readonly property string connectedDeviceName: BluetoothService.connectedDeviceName
  property string expandedMac: ""
  readonly property string busyMac: BluetoothService.busyMac
  readonly property var deviceList: BluetoothService.devices

  onDeviceListChanged: {
    if (!btPill.expandedMac && deviceList.length > 0 && deviceList[0].connected) {
      btPill.expandedMac = deviceList[0].mac;
    }
  }

  readonly property string btIcon: {
    if (!btAvailable || !btEnabled) return "󰂲";
    if (connectedDeviceName !== "") return "󰂱";
    return "󰂯";
  }

  implicitHeight: hostContainer.isVert ? (btVertCol.implicitHeight + 12) : (hostContainer.hidePill ? hostContainer.height : hostContainer.horizPillHeight)
  implicitWidth: hostContainer.isVert ? hostContainer.vertPillWidth : (btContent.implicitWidth + hostContainer.scaled(14))
  height: implicitHeight
  width: implicitWidth
  scale: btMouse.pressed ? 0.92 : 1.0
  Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
  radius: hostContainer.pillRadius
  Behavior on radius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
  color: hostContainer.wBg("bluetooth", btHover.hovered || btMouse.containsMouse || btPill.isPinned)
  border.color: hostContainer.wBorder("bluetooth")
  border.width: hostContainer.hasCustomColor("bluetooth") ? 1 : 0
  Behavior on color { ColorAnimation { duration: 150 } }
  Accessible.role: Accessible.Button
  Accessible.name: "Bluetooth: " + (!btAvailable ? "Unavailable" : (btEnabled ? (connectedDeviceName || "On") : "Off"))

  HoverHandler { id: btHover }

  function toggleBtRadio() {
    BluetoothService.toggleRadio();
  }

  function toggleDeviceConnection(mac, isConnected) {
    BluetoothService.toggleDeviceConnection(mac, isConnected);
  }

  function openMoreBtSettings() {
    btPill.isPinned = false;
    Quickshell.execDetached(["sh", "-c", "qs ipc call settings open bluetooth 2>/dev/null || quickshell ipc call settings open bluetooth 2>/dev/null"]);
  }

  SharedPopupProvider {
    id: btProvider
    target: btPill
    barItem: hostContainer
    hostRoot: btPill.hostRoot
    hovered: btHover.hovered || btMouse.containsMouse
    pinned: btPill.isPinned
    title: "Bluetooth"
    icon: "󰂯"
    accent: hostContainer.wAccent("bluetooth", hostRoot.theme.accentPrimary)
    preferredWidth: 304
    onIsDetailsActiveChanged: BluetoothService.fastPoll = isDetailsActive
    onActivated: BluetoothService.refresh()

    contentComponent: Component {
      ColumnLayout {
        spacing: 8
        readonly property var th: btProvider.theme

        // Top Header: "Bluetooth" + Refresh + Fluent Pill Toggle
        RowLayout {
          Layout.fillWidth: true
          Layout.topMargin: 2
          Layout.leftMargin: 6
          Layout.rightMargin: 6
          spacing: 8

          Text {
            text: "Bluetooth"
            font.family: btProvider.font
            font.pixelSize: 13
            font.bold: true
            color: th.textPrimary
          }

          Item { Layout.fillWidth: true }

          // Refresh button
          Rectangle {
            visible: btPill.btAvailable && btPill.btEnabled
            width: 26; height: 26; radius: 7
            color: btRefHov.hovered ? Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08) : "transparent"
            Behavior on color { ColorAnimation { duration: 120 } }
            HoverHandler { id: btRefHov }
            Text {
              anchors.centerIn: parent
              text: "󰑐"
              font.family: btProvider.font
              font.pixelSize: 13
              color: BluetoothService.scanning ? btProvider.accent : (btRefHov.hovered ? th.textPrimary : th.textSecondary)
            }
            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: BluetoothService.refresh()
            }
          }

          // Fluent Pill Toggle Switch
          Rectangle {
            width: 40
            height: 20
            radius: 10
            opacity: btPill.btAvailable ? 1.0 : 0.45
            color: (btPill.btAvailable && btPill.btEnabled)
              ? btProvider.accent
              : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.12)
            border.color: (btPill.btAvailable && btPill.btEnabled) ? "transparent" : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.25)
            border.width: 1
            Behavior on color { ColorAnimation { duration: 160 } }

            Rectangle {
              width: 14
              height: 14
              radius: 7
              y: 3
              x: (btPill.btAvailable && btPill.btEnabled) ? (parent.width - width - 3) : 3
              color: (btPill.btAvailable && btPill.btEnabled) ? th.bgBase : th.textSecondary
              Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
              Behavior on color { ColorAnimation { duration: 160 } }
            }

            MouseArea {
              anchors.fill: parent
              enabled: btPill.btAvailable
              cursorShape: btPill.btAvailable ? Qt.PointingHandCursor : Qt.ArrowCursor
              onClicked: btPill.toggleBtRadio()
            }
          }
        }

        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)
        }

        // Unavailable or Off state card
        Rectangle {
          visible: !btPill.btAvailable || !btPill.btEnabled
          Layout.fillWidth: true
          Layout.preferredHeight: 76
          implicitHeight: 76
          radius: 8
          color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.05)
          border.color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)
          border.width: 1

          Column {
            anchors.centerIn: parent
            spacing: 4

            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: "󰂲"
              font.family: btProvider.font
              font.pixelSize: 20
              color: th.textMuted
              horizontalAlignment: Text.AlignHCenter
            }
            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: !btPill.btAvailable ? "Bluetooth Unavailable" : "Bluetooth is turned off"
              font.family: btProvider.font
              font.pixelSize: 12
              font.bold: true
              color: th.textPrimary
              horizontalAlignment: Text.AlignHCenter
            }
            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: !btPill.btAvailable ? "No Bluetooth adapter detected" : "Turn on the switch above to connect"
              font.family: btProvider.font
              font.pixelSize: 10
              color: th.textSecondary
              horizontalAlignment: Text.AlignHCenter
            }
          }
        }

        // Empty devices state when enabled
        Item {
          visible: btPill.btAvailable && btPill.btEnabled && btPill.deviceList.length === 0
          Layout.fillWidth: true
          Layout.preferredHeight: 192

          Column {
            anchors.centerIn: parent
            spacing: 4

            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: "󰂯"
              font.family: btProvider.font
              font.pixelSize: 20
              color: th.textMuted
              horizontalAlignment: Text.AlignHCenter
            }
            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: "No paired devices found"
              font.family: btProvider.font
              font.pixelSize: 12
              font.bold: true
              color: th.textPrimary
              horizontalAlignment: Text.AlignHCenter
            }
            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: "Open Bluetooth settings to pair a new device"
              font.family: btProvider.font
              font.pixelSize: 10
              color: th.textSecondary
              horizontalAlignment: Text.AlignHCenter
            }
          }
        }

        // Scrollable Devices List
        ListView {
          id: btListView
          visible: btPill.btAvailable && btPill.btEnabled && btPill.deviceList.length > 0
          Layout.fillWidth: true
          Layout.preferredHeight: 192
          clip: true
          spacing: 4
          model: btPill.deviceList

          ScrollBar.vertical: ScrollBar {
            id: btScroll
            policy: ScrollBar.AsNeeded
            width: 4
            contentItem: Rectangle {
              implicitWidth: 3
              radius: 1.5
              color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.18)
            }
          }

          delegate: Rectangle {
            id: btDelegate
            required property var modelData
            readonly property bool isExpanded: btPill.expandedMac === modelData.mac

            width: btListView.width - (btScroll.visible ? 6 : 0)
            height: isExpanded ? 88 : 44
            radius: 10
            color: isExpanded
              ? Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.07)
              : (btRowHov.hovered ? Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.045) : "transparent")
            border.color: isExpanded
              ? Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.10)
              : "transparent"
            border.width: 1
            clip: true
            Behavior on height { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 130 } }

            HoverHandler { id: btRowHov }

            Rectangle {
              visible: btDelegate.isExpanded || btDelegate.modelData.connected
              width: 3
              height: btDelegate.isExpanded ? 24 : 16
              y: btDelegate.isExpanded ? 12 : 14
              anchors.left: parent.left
              anchors.leftMargin: 3
              radius: 1.5
              color: btProvider.accent
              Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            }

            ColumnLayout {
              anchors.fill: parent
              anchors.leftMargin: 14
              anchors.rightMargin: 12
              anchors.topMargin: 8
              anchors.bottomMargin: 10
              spacing: 8

              Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 28

                RowLayout {
                  anchors.fill: parent
                  spacing: 12

                  Text {
                    text: btDelegate.modelData.connected ? "󰂱" : "󰂯"
                    font.family: btProvider.font
                    font.pixelSize: 16
                    color: btDelegate.modelData.connected ? btProvider.accent : th.textPrimary
                    Layout.preferredWidth: 20
                    horizontalAlignment: Text.AlignHCenter
                  }

                  ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                      text: btDelegate.modelData.name
                      font.family: btProvider.font
                      font.pixelSize: 12
                      font.bold: btDelegate.modelData.connected || btDelegate.isExpanded
                      color: th.textPrimary
                      elide: Text.ElideRight
                      Layout.fillWidth: true
                    }

                    Text {
                      visible: btDelegate.isExpanded || btDelegate.modelData.connected
                      text: btPill.busyMac === btDelegate.modelData.mac
                        ? "Working..."
                        : (btDelegate.modelData.connected ? "Connected" : "Paired")
                      font.family: btProvider.font
                      font.pixelSize: 10
                      color: btDelegate.modelData.connected ? btProvider.accent : th.textSecondary
                    }
                  }
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: {
                    btPill.expandedMac = (btPill.expandedMac === btDelegate.modelData.mac) ? "" : btDelegate.modelData.mac;
                  }
                }
              }

              // Expanded Connect / Disconnect Button Row
              RowLayout {
                visible: btDelegate.isExpanded
                Layout.fillWidth: true
                Layout.leftMargin: 32
                Item { Layout.fillWidth: true }

                Rectangle {
                  width: 124
                  height: 28
                  radius: 6
                  color: btDelegate.modelData.connected
                    ? (btActHov.hovered ? Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.16) : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.10))
                    : (btActHov.hovered ? Qt.lighter(btProvider.accent, 1.1) : btProvider.accent)
                  border.color: btDelegate.modelData.connected
                    ? Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.14)
                    : "transparent"
                  border.width: 1
                  scale: btActMouse.pressed ? 0.96 : 1.0
                  Behavior on scale { NumberAnimation { duration: 100 } }
                  Behavior on color { ColorAnimation { duration: 120 } }
                  HoverHandler { id: btActHov }

                  Text {
                    anchors.centerIn: parent
                    text: btPill.busyMac === btDelegate.modelData.mac
                      ? "Working..."
                      : (btDelegate.modelData.connected ? "Disconnect" : "Connect")
                    font.family: btProvider.font
                    font.pixelSize: 11
                    font.bold: true
                    color: btDelegate.modelData.connected ? th.textPrimary : th.bgBase
                  }

                  MouseArea {
                    id: btActMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: btPill.toggleDeviceConnection(btDelegate.modelData.mac, btDelegate.modelData.connected)
                  }
                }
              }
            }
          }
        }

        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)
        }

        // Bottom Footer Link Row: "More Bluetooth settings"
        Rectangle {
          Layout.fillWidth: true
          height: 28
          radius: 7
          color: moreBtHov.hovered ? Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.06) : "transparent"
          Behavior on color { ColorAnimation { duration: 120 } }
          HoverHandler { id: moreBtHov }

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6

            Text {
              text: "More Bluetooth settings"
              font.family: btProvider.font
              font.pixelSize: 11
              font.bold: true
              color: moreBtHov.hovered ? Qt.lighter(btProvider.accent, 1.15) : btProvider.accent
            }

            Item { Layout.fillWidth: true }

            Text {
              text: "›"
              font.family: btProvider.font
              font.pixelSize: 14
              font.bold: true
              color: moreBtHov.hovered ? th.textPrimary : th.textMuted
            }
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: btPill.openMoreBtSettings()
          }
        }
      }
    }
  }

  PillIndicator {
    hostRoot: btPill.hostRoot
    hostContainer: btPill.hostContainer
    active: btMouse.pressed || btPill.isPinned
    hovered: btHover.hovered || btMouse.containsMouse
    accentColor: hostContainer.wAccent("bluetooth", hostRoot.theme.accentPrimary)
  }

  Row {
    id: btContent
    visible: !hostContainer.isVert
    anchors.centerIn: parent
    spacing: 6

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: btPill.btIcon
      color: btPill.btEnabled
        ? hostContainer.wAccent("bluetooth", hostRoot.theme.accentPrimary)
        : hostRoot.theme.textMuted
      font.pixelSize: hostContainer.scaled(13)
      font.family: hostRoot.font
    }

    Text {
      visible: Boolean(BarConfig.wifiBtShowLabels) && btPill.connectedDeviceName !== ""
      anchors.verticalCenter: parent.verticalCenter
      text: btPill.connectedDeviceName
      color: hostRoot.theme.textPrimary
      font.pixelSize: hostContainer.scaled(11)
      font.family: hostRoot.font
    }
  }

  Column {
    id: btVertCol
    visible: hostContainer.isVert
    anchors.centerIn: parent
    spacing: 2

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: btPill.btIcon
      color: btPill.btEnabled
        ? hostContainer.wAccent("bluetooth", hostRoot.theme.accentPrimary)
        : hostRoot.theme.textMuted
      font.pixelSize: hostContainer.scaled(13)
      font.family: hostRoot.font
    }
  }

  MouseArea {
    id: btMouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: (mouse) => {
      if (mouse.button === Qt.RightButton) {
        btPill.toggleBtRadio();
      } else {
        btPill.isPinned = !btPill.isPinned;
      }
    }
  }
}
