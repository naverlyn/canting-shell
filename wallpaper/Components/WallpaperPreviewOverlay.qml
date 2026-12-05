import Quickshell
import ".."
import QtQuick
import QtQuick.Layouts
import "../../Settings/Components/Common"

Rectangle {
  id: previewRoot
  required property var hostRoot

  readonly property bool isOpen: hostRoot.previewPath !== ""
  readonly property var wallpaperList: hostRoot.filteredWallpapers || []
  readonly property int currentIndex: isOpen ? wallpaperList.indexOf(hostRoot.previewPath) : -1
  readonly property bool canNavigate: wallpaperList.length > 1 && currentIndex !== -1

  function stepPreview(delta) {
    if (!canNavigate) return;
    const len = wallpaperList.length;
    const next = (currentIndex + delta + len) % len;
    hostRoot.previewPath = wallpaperList[next];
  }

  anchors.fill: parent
  color: Qt.rgba(0, 0, 0, 0.88)
  visible: isOpen
  z: 99

  Shortcut {
    sequence: "Left"
    enabled: previewRoot.isOpen
    onActivated: previewRoot.stepPreview(-1)
  }

  Shortcut {
    sequence: "Right"
    enabled: previewRoot.isOpen
    onActivated: previewRoot.stepPreview(1)
  }

  Shortcut {
    sequence: "Escape"
    enabled: previewRoot.isOpen
    onActivated: hostRoot.previewPath = ""
  }

  MouseArea {
    anchors.fill: parent
    onClicked: hostRoot.previewPath = ""
  }

  // Left navigation button
  Rectangle {
    visible: previewRoot.canNavigate
    anchors.left: parent.left
    anchors.leftMargin: 24
    anchors.verticalCenter: parent.verticalCenter
    width: 42
    height: 42
    radius: 21
    z: 2
    color: prevMouse.pressed
      ? Style.withAlpha(Style.theme.textPrimary, 0.24)
      : (prevHover.hovered ? Style.withAlpha(Style.theme.textPrimary, 0.16) : Style.withAlpha(Style.theme.bgSurface, 0.78))
    border.width: 0
    scale: prevMouse.pressed ? 0.92 : (prevHover.hovered ? 1.06 : 1.0)

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

    HoverHandler { id: prevHover }

    Text {
      anchors.centerIn: parent
      text: "󰅁"
      font.family: Style.font
      font.pixelSize: Style.px(22)
      color: prevHover.hovered ? Style.theme.accentPrimary : Style.theme.textPrimary
      Behavior on color { ColorAnimation { duration: 140 } }
    }

    MouseArea {
      id: prevMouse
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: previewRoot.stepPreview(-1)
    }
  }

  // Right navigation button
  Rectangle {
    visible: previewRoot.canNavigate
    anchors.right: parent.right
    anchors.rightMargin: 24
    anchors.verticalCenter: parent.verticalCenter
    width: 42
    height: 42
    radius: 21
    z: 2
    color: nextMouse.pressed
      ? Style.withAlpha(Style.theme.textPrimary, 0.24)
      : (nextHover.hovered ? Style.withAlpha(Style.theme.textPrimary, 0.16) : Style.withAlpha(Style.theme.bgSurface, 0.78))
    border.width: 0
    scale: nextMouse.pressed ? 0.92 : (nextHover.hovered ? 1.06 : 1.0)

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

    HoverHandler { id: nextHover }

    Text {
      anchors.centerIn: parent
      text: "󰅂"
      font.family: Style.font
      font.pixelSize: Style.px(22)
      color: nextHover.hovered ? Style.theme.accentPrimary : Style.theme.textPrimary
      Behavior on color { ColorAnimation { duration: 140 } }
    }

    MouseArea {
      id: nextMouse
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: previewRoot.stepPreview(1)
    }
  }

  ColumnLayout {
    anchors.centerIn: parent
    width: parent.width * 0.88
    height: parent.height * 0.88
    spacing: 12

    Image {
      Layout.fillWidth: true
      Layout.fillHeight: true
      source: hostRoot.previewPath !== "" ? "file://" + hostRoot.previewPath : ""
      sourceSize.width: 1920
      sourceSize.height: 1080
      cache: false
      fillMode: Image.PreserveAspectFit
      asynchronous: true
    }

    // Action Controls Bar (centered floating toolbar)
    Item {
      Layout.fillWidth: true
      implicitHeight: controlsBar.implicitHeight

      Rectangle {
        id: controlsBar
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: Math.min(parent.width, controlsRow.implicitWidth + 24)
        implicitHeight: controlsRow.implicitHeight + 16
        radius: 12
        color: hostRoot.theme.bgSurface
          ? Qt.rgba(hostRoot.theme.bgSurface.r, hostRoot.theme.bgSurface.g, hostRoot.theme.bgSurface.b, 0.92)
          : Qt.rgba(0.1, 0.1, 0.12, 0.92)
        border.color: hostRoot.theme.bgBorder ?? Qt.rgba(1, 1, 1, 0.14)
        border.width: 1

        MouseArea {
          anchors.fill: parent
          // Absorb clicks inside the bar so they don't close the preview
        }

        RowLayout {
          id: controlsRow
          anchors.centerIn: parent
          spacing: 12

          // Mode selector (Type: Fill | Fit | Stretch | Center)
          RowLayout {
            spacing: 8

            Text {
              text: "Type:"
              font.family: hostRoot.font
              font.pixelSize: 11
              font.bold: true
              color: hostRoot.theme.textSecondary ?? Qt.rgba(1, 1, 1, 0.75)
            }

            Rectangle {
              id: pModeTrack
              implicitWidth: 256
              height: 32
              radius: 8
              color: hostRoot.theme.bgBase ?? Qt.rgba(0, 0, 0, 0.4)
              border.color: hostRoot.theme.bgBorder ?? Qt.rgba(1, 1, 1, 0.15)
              border.width: 1
              clip: true

              readonly property var typeList: ["crop", "fit", "stretch", "no"]
              readonly property int activeIdx: {
                const m = (WallpaperService.resizeMode === "scale" || WallpaperService.resizeMode === "fill") ? "crop"
                        : (WallpaperService.resizeMode === "center" ? "no" : WallpaperService.resizeMode);
                const idx = typeList.indexOf(m);
                return idx !== -1 ? idx : 0;
              }
              readonly property real cellWidth: (width - 6 - (3 * 4)) / 4

              Rectangle {
                id: pModeThumb
                y: 3
                height: parent.height - 6
                width: pModeTrack.cellWidth
                x: 3 + pModeTrack.activeIdx * (pModeTrack.cellWidth + 4)
                radius: 6
                color: hostRoot.theme.bgSelected ?? Qt.rgba(1, 1, 1, 0.12)
                border.color: hostRoot.theme.accentPrimary
                border.width: 1

                Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
              }

              RowLayout {
                anchors.fill: parent
                anchors.margins: 3
                spacing: 4

                Repeater {
                  model: [
                    { label: "Fill",    value: "crop" },
                    { label: "Fit",     value: "fit" },
                    { label: "Stretch", value: "stretch" },
                    { label: "Center",  value: "no" }
                  ]

                  delegate: Rectangle {
                    id: pModeBtn
                    required property var modelData
                    required property int index
                    readonly property bool isSel: pModeTrack.activeIdx === index

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 6
                    color: !isSel && pModeHov.hovered ? (hostRoot.theme.bgHover ?? Qt.rgba(1, 1, 1, 0.08)) : "transparent"
                    Behavior on color { ColorAnimation { duration: 140 } }

                    HoverHandler { id: pModeHov }

                    Text {
                      anchors.centerIn: parent
                      text: pModeBtn.modelData.label
                      font.family: hostRoot.font
                      font.pixelSize: 11
                      font.bold: pModeBtn.isSel
                      color: pModeBtn.isSel ? (hostRoot.theme.accentPrimary ?? "#ffffff") : (hostRoot.theme.textSecondary ?? Qt.rgba(1, 1, 1, 0.7))
                    }

                    MouseArea {
                      anchors.fill: parent
                      cursorShape: Qt.PointingHandCursor
                      onClicked: {
                        WallpaperService.setWallpaperType(pModeBtn.modelData.value);
                      }
                    }
                  }
                }
              }
            }
          }

          // Subtle vertical separator
          Rectangle {
            width: 1
            height: 22
            color: hostRoot.theme.bgBorder ?? Qt.rgba(1, 1, 1, 0.14)
          }

          // Action buttons
          RowLayout {
            spacing: 8

            ActionButton {
              label: "Close"
              btnHeight: 32
              onClicked: hostRoot.previewPath = ""
            }

            ActionButton {
              label: WallpaperService.hasMultipleMonitors
                ? "Set Primary (" + WallpaperService.displayAName + ")"
                : "Apply Wallpaper"
              primary: !WallpaperService.hasMultipleMonitors
              btnHeight: 32
              onClicked: {
                WallpaperService.setWallpaper(hostRoot.previewPath, WallpaperService.hasMultipleMonitors ? "primary" : "all", WallpaperService.resizeMode);
                hostRoot.previewPath = "";
              }
            }

            ActionButton {
              visible: WallpaperService.hasMultipleMonitors
              label: "Set Secondary (" + WallpaperService.displayBName + ")"
              btnHeight: 32
              onClicked: {
                WallpaperService.setWallpaper(hostRoot.previewPath, "secondary", WallpaperService.resizeMode);
                hostRoot.previewPath = "";
              }
            }

            ActionButton {
              visible: WallpaperService.hasMultipleMonitors
              label: "Apply to All Displays"
              primary: true
              btnHeight: 32
              onClicked: {
                WallpaperService.setWallpaper(hostRoot.previewPath, "all", WallpaperService.resizeMode);
                hostRoot.previewPath = "";
              }
            }
          }
        }
      }
    }
  }
}
