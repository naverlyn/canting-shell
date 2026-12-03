import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

ColumnLayout {
  id: popupRoot
  required property var ownerContainer
  required property var ownerPopup

  spacing: 8
  readonly property var th: popupRoot.ownerPopup.theme
  readonly property bool isGrouped: Boolean(popupRoot.ownerContainer.hoveredGroup && popupRoot.ownerContainer.hoveredGroup.count > 1)
  readonly property var groupWindows: isGrouped ? popupRoot.ownerContainer.hoveredGroup.windows : []

  // Window / App Header: App Icon + Title + Workspace or Count Badge
  RowLayout {
    Layout.fillWidth: true
    spacing: 7

    Item {
      Layout.preferredWidth: 16
      Layout.preferredHeight: 16
      Layout.alignment: Qt.AlignVCenter

      IconImage {
        anchors.fill: parent
        source: popupRoot.ownerContainer.hoveredIconSource
        visible: popupRoot.ownerContainer.hoveredIconSource !== ""
      }

      Text {
        anchors.centerIn: parent
        visible: popupRoot.ownerContainer.hoveredIconSource === ""
        text: "󰖯"
        font.family: popupRoot.ownerPopup.font
        font.pixelSize: 14
        color: popupRoot.ownerPopup.accent
      }
    }

    Text {
      Layout.fillWidth: true
      Layout.alignment: Qt.AlignVCenter
      text: popupRoot.ownerContainer.hoveredTitle
      elide: Text.ElideRight
      font.family: popupRoot.ownerPopup.font
      font.pixelSize: 12
      font.bold: true
      color: th.textPrimary
    }

    Rectangle {
      visible: isGrouped || popupRoot.ownerContainer.hoveredWsId > 0
      Layout.alignment: Qt.AlignVCenter
      implicitWidth: wsBadgeTxt.implicitWidth + 10
      implicitHeight: 18
      radius: 5
      color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)

      Text {
        id: wsBadgeTxt
        anchors.centerIn: parent
        text: isGrouped
          ? (groupWindows.length + " windows")
          : ("WS " + popupRoot.ownerContainer.hoveredWsId)
        font.family: popupRoot.ownerPopup.font
        font.pixelSize: 10
        font.bold: true
        color: th.textSecondary
      }
    }

    // Close Button for Single-Window Popup
    Rectangle {
      id: singleCloseBtn
      visible: !isGrouped && popupRoot.ownerContainer.hoveredToplevel !== null
      Layout.preferredWidth: 20
      Layout.preferredHeight: 20
      Layout.alignment: Qt.AlignVCenter
      radius: 5
      color: singleCloseHover.hovered
        ? Qt.rgba(th.accentRed.r, th.accentRed.g, th.accentRed.b, 0.22)
        : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.06)
      scale: singleCloseMouse.pressed ? 0.84 : (singleCloseHover.hovered ? 1.10 : 1.0)
      opacity: singleCloseHover.hovered ? 1.0 : 0.78

      Behavior on color { ColorAnimation { duration: 140 } }
      Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
      Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

      HoverHandler { id: singleCloseHover }

      Text {
        anchors.centerIn: parent
        text: "󰅖"
        font.family: popupRoot.ownerPopup.font
        font.pixelSize: 11
        color: singleCloseHover.hovered ? th.accentRed : th.textSecondary
        Behavior on color { ColorAnimation { duration: 140 } }
      }

      MouseArea {
        id: singleCloseMouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          if (popupRoot.ownerContainer.hoveredToplevel) {
            popupRoot.ownerContainer.closeTask(popupRoot.ownerContainer.hoveredToplevel);
          }
        }
      }
    }
  }

  // Side-by-Side Live Window Preview Cards (shown when multiple windows are merged)
  Flickable {
    visible: isGrouped
    Layout.fillWidth: true
    implicitHeight: visible ? Math.min(340, groupGrid.implicitHeight) : 0
    contentHeight: groupGrid.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    GridLayout {
      id: groupGrid
      width: parent.width
      columns: popupRoot.ownerPopup.previewCols
      rowSpacing: popupRoot.ownerPopup.previewTileGap
      columnSpacing: popupRoot.ownerPopup.previewTileGap

      Repeater {
        model: groupWindows

        delegate: Rectangle {
          id: winCard
          required property var modelData
          readonly property bool isWinFocused: Boolean(modelData && modelData.activated)
          readonly property int winWsId: (modelData && modelData.workspace) ? modelData.workspace.id : -1
          readonly property string winTitle: (modelData && modelData.title && modelData.title.trim() !== "")
            ? modelData.title
            : popupRoot.ownerContainer.hoveredTitle

          Layout.fillWidth: true
          Layout.preferredWidth: popupRoot.ownerPopup.previewTileW
          implicitHeight: winCardCol.implicitHeight + 12
          radius: 8
          color: winCardHover.hovered
            ? Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)
            : (isWinFocused ? Qt.rgba(popupRoot.ownerPopup.accent.r, popupRoot.ownerPopup.accent.g, popupRoot.ownerPopup.accent.b, 0.10) : th.bgBase)
          border.width: 1
          border.color: (winCardHover.hovered || isWinFocused)
            ? popupRoot.ownerPopup.accent
            : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.12)

          Behavior on color { ColorAnimation { duration: 120 } }
          Behavior on border.color { ColorAnimation { duration: 120 } }
          HoverHandler { id: winCardHover }

          MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
              if (mouse.button === Qt.MiddleButton) {
                popupRoot.ownerContainer.closeTask(winCard.modelData);
              } else {
                popupRoot.ownerContainer.focusTask(winCard.modelData);
              }
            }
          }

          ColumnLayout {
            id: winCardCol
            anchors {
              left: parent.left
              right: parent.right
              top: parent.top
              margins: 6
            }
            spacing: 6

            // Card Header: Focus Dot + Title + WS Badge + Close
            RowLayout {
              Layout.fillWidth: true
              spacing: 5

              Rectangle {
                width: 6
                height: 6
                radius: 3
                Layout.alignment: Qt.AlignVCenter
                color: winCard.isWinFocused ? popupRoot.ownerPopup.accent : th.textMuted
                opacity: winCard.isWinFocused ? 1.0 : 0.45
              }

              Text {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                text: winCard.winTitle
                elide: Text.ElideRight
                font.family: popupRoot.ownerPopup.font
                font.pixelSize: 11
                font.bold: winCard.isWinFocused
                color: winCard.isWinFocused ? popupRoot.ownerPopup.accent : th.textPrimary
              }

              Text {
                visible: winCard.winWsId > 0
                Layout.alignment: Qt.AlignVCenter
                text: "WS " + winCard.winWsId
                font.family: popupRoot.ownerPopup.font
                font.pixelSize: 9
                font.bold: true
                color: th.textMuted
              }

              Rectangle {
                id: winCloseBtn
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                Layout.alignment: Qt.AlignVCenter
                radius: 5
                color: closeHover.hovered
                  ? Qt.rgba(th.accentRed.r, th.accentRed.g, th.accentRed.b, 0.24)
                  : Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, winCardHover.hovered ? 0.08 : 0.0)
                scale: closeMouse.pressed ? 0.84 : (closeHover.hovered ? 1.12 : 1.0)
                opacity: (winCardHover.hovered || closeHover.hovered) ? 1.0 : 0.55

                Behavior on color { ColorAnimation { duration: 140 } }
                Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                HoverHandler { id: closeHover }

                Text {
                  anchors.centerIn: parent
                  text: "󰅖"
                  font.family: popupRoot.ownerPopup.font
                  font.pixelSize: 10
                  color: closeHover.hovered ? th.accentRed : th.textSecondary
                  Behavior on color { ColorAnimation { duration: 140 } }
                }

                MouseArea {
                  id: closeMouse
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: popupRoot.ownerContainer.closeTask(winCard.modelData)
                }
              }
            }

            // Live Thumbnail
            Rectangle {
              Layout.fillWidth: true
              implicitHeight: 118
              radius: 6
              color: th.bgSurface
              border.width: 1
              border.color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.08)
              clip: true

              ScreencopyView {
                id: cardPreview
                anchors.fill: parent
                captureSource: (popupRoot.ownerPopup.isDetailsActive && winCard.modelData && winCard.modelData.wayland)
                  ? winCard.modelData.wayland
                  : null
                live: true
                paintCursor: false
                constraintSize: Qt.size(Math.max(1, width), Math.max(1, height))
                visible: hasContent
              }

              Item {
                anchors.fill: parent
                visible: !cardPreview.hasContent

                IconImage {
                  anchors.centerIn: parent
                  width: 28
                  height: 28
                  source: popupRoot.ownerContainer.hoveredIconSource
                  visible: popupRoot.ownerContainer.hoveredIconSource !== ""
                  opacity: 0.75
                }

                Text {
                  anchors.centerIn: parent
                  visible: popupRoot.ownerContainer.hoveredIconSource === ""
                  text: "󰖯"
                  font.family: popupRoot.ownerPopup.font
                  font.pixelSize: 22
                  color: th.textMuted
                }
              }
            }
          }
        }
      }
    }
  }

  // Single-Window Live Thumbnail Preview
  Rectangle {
    visible: !isGrouped
    Layout.fillWidth: true
    implicitHeight: 146
    radius: 8
    color: th.bgBase
    border.width: 1
    border.color: Qt.rgba(th.textPrimary.r, th.textPrimary.g, th.textPrimary.b, 0.10)
    clip: true

    ScreencopyView {
      id: previewView
      anchors.fill: parent
      captureSource: (popupRoot.ownerPopup.isDetailsActive && popupRoot.ownerContainer.hoveredToplevel && popupRoot.ownerContainer.hoveredToplevel.wayland)
        ? popupRoot.ownerContainer.hoveredToplevel.wayland
        : null
      live: true
      paintCursor: false
      constraintSize: Qt.size(Math.max(1, width), Math.max(1, height))
      visible: hasContent
    }

    Item {
      anchors.fill: parent
      visible: !previewView.hasContent

      IconImage {
        anchors.centerIn: parent
        width: 36
        height: 36
        source: popupRoot.ownerContainer.hoveredIconSource
        visible: popupRoot.ownerContainer.hoveredIconSource !== ""
        opacity: 0.75
      }

      Text {
        anchors.centerIn: parent
        visible: popupRoot.ownerContainer.hoveredIconSource === ""
        text: "󰖯"
        font.family: popupRoot.ownerPopup.font
        font.pixelSize: 28
        color: th.textMuted
      }
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: {
        if (popupRoot.ownerContainer.hoveredToplevel) {
          popupRoot.ownerContainer.focusTask(popupRoot.ownerContainer.hoveredToplevel);
        }
      }
    }
  }
}
