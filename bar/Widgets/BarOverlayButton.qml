import Quickshell
import Quickshell.Io
import QtQuick
import "../Components"
import ".."

Rectangle {
  id: overlayBtn
  required property var hostRoot
  required property var hostContainer
  required property string widgetId
  required property string iconText
  required property string labelName
  required property string ipcTarget
  property string ipcAction: "toggle"
  property color fallbackAccent: hostRoot.theme.accentPrimary

  implicitHeight: hostContainer.isVert ? hostContainer.scaled(28) : (hostContainer.hidePill ? hostContainer.height : hostContainer.horizPillHeight)
  implicitWidth: hostContainer.isVert ? hostContainer.vertPillWidth : hostContainer.scaled(28)
  height: implicitHeight
  width: implicitWidth
  scale: btnArea.pressed ? 0.92 : 1.0
  Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
  radius: hostContainer.pillRadius
  Behavior on radius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
  color: hostContainer.wBg(overlayBtn.widgetId, btnArea.containsMouse)
  border.color: hostContainer.wBorder(overlayBtn.widgetId)
  border.width: hostContainer.hasCustomColor(overlayBtn.widgetId) ? 1 : 0
  Behavior on color { ColorAnimation { duration: 150 } }
  Accessible.role: Accessible.Button
  Accessible.name: overlayBtn.labelName

  PillIndicator {
    hostRoot: overlayBtn.hostRoot
    hostContainer: overlayBtn.hostContainer
    active: btnArea.pressed
    hovered: btnArea.containsMouse
    accentColor: hostContainer.wAccent(overlayBtn.widgetId, overlayBtn.fallbackAccent)
  }

  Text {
    anchors.centerIn: parent
    text: overlayBtn.iconText
    color: (btnArea.containsMouse || hostContainer.hasCustomColor(overlayBtn.widgetId))
      ? hostContainer.wAccent(overlayBtn.widgetId, overlayBtn.fallbackAccent)
      : hostRoot.theme.textPrimary
    font.pixelSize: hostContainer.scaled(13)
    font.family: hostRoot.font
    Behavior on color { ColorAnimation { duration: 140 } }
  }

  Rectangle {
    anchors.fill: parent
    radius: parent.radius
    color: hostContainer.wAccent(overlayBtn.widgetId, overlayBtn.fallbackAccent)
    opacity: (hostContainer.activeStyle !== "underline" && btnArea.containsMouse) ? 0.16 : 0.0
    Behavior on opacity { NumberAnimation { duration: 150 } }
  }

  Process {
    id: ipcProc
    command: ["qs", "ipc", "call", overlayBtn.ipcTarget, overlayBtn.ipcAction]
    running: false
  }

  MouseArea {
    id: btnArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      if (!ipcProc.running) {
        ipcProc.command = ["qs", "ipc", "call", overlayBtn.ipcTarget, overlayBtn.ipcAction];
        ipcProc.running = true;
      }
    }
  }
}
