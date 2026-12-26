import QtQuick

Item {
  id: spacerRoot
  required property var hostRoot
  required property var hostContainer
  property int spacerSize: 20

  readonly property bool isVert: Boolean(hostContainer && hostContainer.isVert)

  implicitWidth: isVert ? (hostContainer ? hostContainer.width : 24) : (hostContainer ? hostContainer.scaled(spacerSize) : spacerSize)
  implicitHeight: isVert ? (hostContainer ? hostContainer.scaled(spacerSize) : spacerSize) : (hostContainer ? hostContainer.height : 24)
}
