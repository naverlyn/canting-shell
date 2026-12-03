import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Services.Mpris
import "../Components"
import ".."

Rectangle {
  required property var hostRoot
  required property var hostContainer
  id: mediaPill
  readonly property var player: hostRoot.activePlayer
  readonly property bool hasMedia: player !== null && (player.trackTitle || player.identity)
  readonly property bool isPlaying: player !== null && player.playbackState === MprisPlaybackState.Playing
  property bool isPinned: false

  implicitHeight: hostContainer.isVert ? hostContainer.scaled(28) : (hostContainer.hidePill ? hostContainer.height : hostContainer.horizPillHeight)
  implicitWidth: hostContainer.isVert
    ? hostContainer.vertPillWidth
    : (hasMedia ? Math.min(200, mediaContent.implicitWidth + hostContainer.scaled(16)) : (mediaEmptyContent.implicitWidth + hostContainer.scaled(14)))
  height: implicitHeight
  width: implicitWidth
  scale: mediaMouse.pressed ? 0.92 : 1.0
  Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
  radius: hostContainer.pillRadius
  Behavior on radius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
  color: hostContainer.wBg("media", mediaMouse.containsMouse)
  border.color: hostContainer.wBorder("media")
  border.width: hostContainer.hasCustomColor("media") ? 1 : 0
  clip: true
  Behavior on color { ColorAnimation { duration: 150 } }

  PillIndicator {
    hostRoot: mediaPill.hostRoot
    hostContainer: mediaPill.hostContainer
    active: mediaPill.isPlaying || mediaPill.isPinned || mediaMouse.pressed
    hovered: mediaMouse.containsMouse || mediaHover.hovered
    accentColor: hostContainer.wAccent("media", hostRoot.theme.accentPrimary)
  }

  HoverHandler { id: mediaHover }

  SharedPopupProvider {
    id: mediaProvider
    target: mediaPill
    barItem: hostContainer
    hostRoot: mediaPill.hostRoot
    hovered: mediaHover.hovered || mediaMouse.containsMouse
    pinned: mediaPill.isPinned
    title: "Media"
    icon: ""
    accent: hostContainer.wAccent("media", hostRoot.theme.accentPrimary)
    preferredWidth: 300

    contentComponent: Component {
      Item {
        id: mediaCardWrap
        readonly property bool showControl: mediaCard.hasMedia
        width: mediaProvider.preferredWidth
        implicitWidth: mediaProvider.preferredWidth
        implicitHeight: showControl ? mediaCard.implicitHeight : emptyMediaCard.implicitHeight

        BarMediaCard {
          id: mediaCard
          width: mediaProvider.preferredWidth
          theme: mediaProvider.theme
          font: mediaProvider.font
        }

        Rectangle {
          id: emptyMediaCard
          visible: !mediaCardWrap.showControl
          width: mediaProvider.preferredWidth
          implicitHeight: 56
          height: implicitHeight
          radius: 10
          color: Qt.rgba(mediaProvider.theme.textPrimary.r, mediaProvider.theme.textPrimary.g, mediaProvider.theme.textPrimary.b, 0.05)
          border.color: mediaProvider.theme.bgBorder
          border.width: 1

          RowLayout {
            anchors.centerIn: parent
            spacing: 8

            Text {
              text: "󰎆"
              font.family: mediaProvider.font
              font.pixelSize: 16
              color: mediaProvider.theme.textMuted
            }

            Text {
              text: "No media playing"
              font.family: mediaProvider.font
              font.pixelSize: 12
              color: mediaProvider.theme.textSecondary
            }
          }
        }
      }
    }
  }

  Row {
    id: mediaContent
    visible: !hostContainer.isVert && mediaPill.hasMedia
    anchors.centerIn: parent
    spacing: 6

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: mediaPill.isPlaying ? "󰏤" : "󰐊"
      color: hostContainer.wAccent("media", hostRoot.theme.accentPrimary)
      font.pixelSize: hostContainer.scaled(13)
      font.family: hostRoot.font
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: mediaPill.player ? (mediaPill.player.trackTitle || mediaPill.player.identity || "Media") : ""
      color: hostRoot.theme.textPrimary
      font.pixelSize: hostContainer.scaled(11)
      font.family: hostRoot.font
      elide: Text.ElideRight
      width: Math.min(implicitWidth, 160)
    }
  }

  Row {
    id: mediaEmptyContent
    visible: !hostContainer.isVert && !mediaPill.hasMedia
    anchors.centerIn: parent
    spacing: 6

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "󰎆"
      color: hostContainer.hasCustomColor("media")
        ? hostContainer.wAccent("media", hostRoot.theme.textMuted)
        : hostRoot.theme.textMuted
      font.pixelSize: hostContainer.scaled(13)
      font.family: hostRoot.font
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "No Media"
      color: hostRoot.theme.textMuted
      font.pixelSize: hostContainer.scaled(11)
      font.family: hostRoot.font
    }
  }

  Text {
    visible: hostContainer.isVert
    anchors.centerIn: parent
    text: mediaPill.hasMedia ? (mediaPill.isPlaying ? "󰏤" : "󰐊") : "󰎆"
    color: (mediaPill.hasMedia || hostContainer.hasCustomColor("media"))
      ? hostContainer.wAccent("media", hostRoot.theme.accentPrimary)
      : hostRoot.theme.textMuted
    font.pixelSize: hostContainer.scaled(13)
    font.family: hostRoot.font
  }

  MouseArea {
    id: mediaMouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    onClicked: (mouse) => {
      if (mouse.button === Qt.LeftButton) {
        mediaPill.isPinned = !mediaPill.isPinned;
      } else if (mediaPill.player) {
        if (mouse.button === Qt.RightButton) mediaPill.player.next();
        else if (mouse.button === Qt.MiddleButton) mediaPill.player.togglePlaying();
      }
    }
  }
}
