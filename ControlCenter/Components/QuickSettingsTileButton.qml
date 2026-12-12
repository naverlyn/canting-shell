import QtQuick
import QtQuick.Layouts
import "../../bar"
import ".."

            Rectangle {
                id: tileBtn
    required property var hostGrid
                required property var modelData
                required property int index

                readonly property string tid: modelData.id
                readonly property var activeTileList: hostGrid.activeTileModel
                readonly property bool isLastOdd: (tileBtn.index === activeTileList.length - 1) && (activeTileList.length % 2 === 1)
                readonly property bool isBeingDragged: hostGrid.isDragging && hostGrid.draggedTileId === tileBtn.tid
                readonly property bool isDropTarget: hostGrid.isPanelTiles
                    ? (hostGrid.hostCenterRef !== null
                        && hostGrid.hostCenterRef.isDraggingCard
                        && hostGrid.hostCenterRef.dragCardTargetPanel === hostGrid.panelIndex
                        && hostGrid.hostCenterRef.dragCardTargetItemIdx === hostGrid.blockStart + tileBtn.index
                        && hostGrid.hostCenterRef.draggedCardId !== "tile:" + tileBtn.tid)
                    : (hostGrid.isDragging && hostGrid.dragHoverIndex === tileBtn.index && hostGrid.draggedTileId !== tileBtn.tid)
                readonly property real singleColWidth: Math.max(80, Math.floor((hostGrid.tileAreaWidth - 8) / 2))

                Layout.fillWidth: true
                Layout.preferredWidth: isLastOdd ? hostGrid.tileAreaWidth : singleColWidth
                Layout.minimumWidth: isLastOdd ? hostGrid.tileAreaWidth : singleColWidth
                Layout.maximumWidth: isLastOdd ? hostGrid.tileAreaWidth : singleColWidth
                Layout.columnSpan: isLastOdd ? 2 : 1
                // Tiles on the last row absorb extra height so neighbouring panels end at the same level
                readonly property bool isLastRow: tileBtn.index >= activeTileList.length - (activeTileList.length % 2 === 1 ? 1 : 2)
                readonly property real tileHeight: 50 + (isLastRow ? hostGrid.extraHeight : 0)
                Layout.preferredHeight: tileHeight
                implicitHeight: tileHeight
                height: tileHeight
                radius: 10

                scale: isBeingDragged ? 0.94 : (isDropTarget ? 1.04 : (tileClickArea.pressed ? 0.98 : 1.0))

                // Determine active state per tile
                readonly property bool isActive: {
                    switch (tileBtn.tid) {
                    case "wifi": return hostGrid.wifiEnabled;
                    case "nightlight": return hostGrid.nightLightEnabled;
                    case "caffeine": return SystemInfo.idleInhibited;
                    case "dnd": return hostGrid.dndEnabled;
                    case "mic": return hostGrid.micMuted;
                    case "mute": return hostGrid.sinkMuted;
                    case "gamemode": return hostGrid.gameModeEnabled;
                    case "darkmode": return hostGrid.isDarkMode;
                    case "bluetooth": return hostGrid.btAvailable && hostGrid.btEnabled;
                    case "airplane": return hostGrid.airplaneEnabled;
                    default: return false;
                    }
                }

                readonly property bool isAvailable: {
                    if (tileBtn.tid === "bluetooth") return hostGrid.btAvailable;
                    return true;
                }

                readonly property bool isHovered: ControlCenterConfig.isLiveEdit ? editDragArea.containsMouse : tileClickArea.containsMouse

                opacity: isBeingDragged ? 0.35 : (isAvailable ? 1.0 : 0.55)

                // Tile background color
                color: {
                    if (tileBtn.tid === "mic" && hostGrid.micMuted) {
                        return isHovered
                            ? Qt.rgba(hostGrid.theme.accentRed.r, hostGrid.theme.accentRed.g, hostGrid.theme.accentRed.b, 0.30)
                            : Qt.rgba(hostGrid.theme.accentRed.r, hostGrid.theme.accentRed.g, hostGrid.theme.accentRed.b, 0.22);
                    }
                    if (tileBtn.tid === "mute" && hostGrid.sinkMuted) {
                        return isHovered
                            ? Qt.rgba(hostGrid.theme.accentRed.r, hostGrid.theme.accentRed.g, hostGrid.theme.accentRed.b, 0.30)
                            : Qt.rgba(hostGrid.theme.accentRed.r, hostGrid.theme.accentRed.g, hostGrid.theme.accentRed.b, 0.22);
                    }
                    if (isActive) {
                        return Qt.rgba(
                            hostGrid.theme.accentPrimary.r,
                            hostGrid.theme.accentPrimary.g,
                            hostGrid.theme.accentPrimary.b,
                            isHovered ? 0.42 : 0.32
                        );
                    }
                    if (isHovered) {
                        return Qt.rgba(hostGrid.theme.textPrimary.r, hostGrid.theme.textPrimary.g, hostGrid.theme.textPrimary.b, 0.12);
                    }
                    return Qt.rgba(hostGrid.theme.textPrimary.r, hostGrid.theme.textPrimary.g, hostGrid.theme.textPrimary.b, 0.06);
                }

                border.color: {
                    if (isDropTarget) {
                        return hostGrid.theme.accentPrimary;
                    }
                    if (ControlCenterConfig.isLiveEdit) {
                        return isHovered
                            ? hostGrid.theme.accentPrimary
                            : (isActive
                                ? Qt.rgba(hostGrid.theme.accentPrimary.r, hostGrid.theme.accentPrimary.g, hostGrid.theme.accentPrimary.b, 0.85)
                                : (hostGrid.theme.bgBorder ?? Qt.rgba(1, 1, 1, 0.08)));
                    }
                    if ((tileBtn.tid === "mic" && hostGrid.micMuted) || (tileBtn.tid === "mute" && hostGrid.sinkMuted)) {
                        return hostGrid.theme.accentRed;
                    }
                    if (isActive) return Qt.rgba(hostGrid.theme.accentPrimary.r, hostGrid.theme.accentPrimary.g, hostGrid.theme.accentPrimary.b, 0.85);
                    return hostGrid.theme.bgBorder ?? Qt.rgba(1, 1, 1, 0.08);
                }
                border.width: (isDropTarget || (ControlCenterConfig.isLiveEdit && isHovered)) ? 1.5 : 1

                Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutQuad } }
                Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutQuad } }
                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }
                Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                // Display icon & label (same layout as the Connectivity group tiles)
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    Rectangle {
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32
                        width: 32
                        height: 32
                        radius: 16
                        Layout.alignment: Qt.AlignVCenter
                        color: tileBtn.isActive
                            ? Qt.rgba(hostGrid.theme.accentPrimary.r, hostGrid.theme.accentPrimary.g, hostGrid.theme.accentPrimary.b, 0.38)
                            : Qt.rgba(hostGrid.theme.textPrimary.r, hostGrid.theme.textPrimary.g, hostGrid.theme.textPrimary.b, 0.10)

                        Text {
                            id: tileIcon
                            anchors.fill: parent
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            font.family: hostGrid.font
                            font.pixelSize: 14
                            color: ((tileBtn.tid === "mic" && hostGrid.micMuted) || (tileBtn.tid === "mute" && hostGrid.sinkMuted))
                                ? hostGrid.theme.accentRed
                                : hostGrid.theme.textPrimary
                            text: hostGrid.getTileIcon(tileBtn.tid)
                        }
                    }

                    ColumnLayout {
                        spacing: 1
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter

                        Text {
                            id: tileLabel
                            text: tileBtn.modelData.label ?? ""
                            font.family: hostGrid.font
                            font.pixelSize: 11
                            font.bold: true
                            color: ((tileBtn.tid === "mic" && hostGrid.micMuted) || (tileBtn.tid === "mute" && hostGrid.sinkMuted))
                                ? hostGrid.theme.accentRed
                                : hostGrid.theme.textPrimary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            Layout.rightMargin: ControlCenterConfig.isLiveEdit ? 14 : 0
                        }

                        Text {
                            visible: tileBtn.tid === "wifi" || (tileBtn.tid === "bluetooth" && (!hostGrid.btAvailable || hostGrid.btEnabled))
                            text: {
                                switch (tileBtn.tid) {
                                case "wifi": return hostGrid.wifiEnabled ? (hostGrid.currentSsid || "On") : "Off";
                                case "bluetooth": return hostGrid.btAvailable ? (hostGrid.btEnabled ? "On" : "") : "No adapter";
                                default: return "";
                                }
                            }
                            font.family: hostGrid.font
                            font.pixelSize: 9
                            color: tileBtn.isActive ? hostGrid.theme.accentPrimary : hostGrid.theme.textMuted
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }

                // Drag-and-drop MouseArea in live edit mode
                MouseArea {
                    id: editDragArea
                    anchors.fill: parent
                    hoverEnabled: true
                    visible: ControlCenterConfig.isLiveEdit
                    preventStealing: true
                    cursorShape: hostGrid.isDragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                    property real pressX: 0
                    property real pressY: 0
                    property bool dragStarted: false

                    onPressed: (mouse) => {
                        pressX = mouse.x;
                        pressY = mouse.y;
                        dragStarted = false;
                    }

                    onPositionChanged: (mouse) => {
                        if (!pressed) return;
                        const pt = editDragArea.mapToItem(hostGrid, mouse.x, mouse.y);
                        if (!dragStarted && Math.hypot(mouse.x - pressX, mouse.y - pressY) > 5) {
                            dragStarted = true;
                            hostGrid.startTileDrag(tileBtn.tid, tileBtn.index, pt.x, pt.y);
                        } else if (dragStarted) {
                            hostGrid.updateTileDrag(pt.x, pt.y);
                        }
                    }

                    onReleased: (mouse) => {
                        if (dragStarted) {
                            const pt = editDragArea.mapToItem(hostGrid, mouse.x, mouse.y);
                            hostGrid.updateTileDrag(pt.x, pt.y);
                            hostGrid.finishTileDrag();
                            dragStarted = false;
                        }
                    }

                    onCanceled: {
                        if (dragStarted) {
                            hostGrid.finishTileDrag();
                            dragStarted = false;
                        }
                    }
                }

                // Remove 󰅖 button in live edit mode
                Rectangle {
                    visible: ControlCenterConfig.isLiveEdit
                    width: 18
                    height: 18
                    radius: 5
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.topMargin: 4
                    anchors.rightMargin: 4
                    opacity: 1.0
                    color: removeClickArea.containsMouse
                        ? Qt.rgba((hostGrid.theme.accentRed ?? Qt.rgba(0.88, 0.32, 0.32, 1)).r,
                                  (hostGrid.theme.accentRed ?? Qt.rgba(0.88, 0.32, 0.32, 1)).g,
                                  (hostGrid.theme.accentRed ?? Qt.rgba(0.88, 0.32, 0.32, 1)).b, 0.18)
                        : "transparent"
                    border.width: 0
                    scale: removeClickArea.pressed ? 0.9 : 1.0
                    z: 15
                    Behavior on color { ColorAnimation { duration: 120 } }
                    Behavior on scale { NumberAnimation { duration: 100 } }

                    Text {
                        anchors.fill: parent
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "󰅖"
                        font.family: hostGrid.font
                        font.pixelSize: 11
                        color: (tileBtn.isHovered || removeClickArea.containsMouse)
                            ? (hostGrid.theme.accentRed ?? "#e05252")
                            : Qt.rgba((hostGrid.theme.accentRed ?? Qt.rgba(0.88, 0.32, 0.32, 1)).r,
                                      (hostGrid.theme.accentRed ?? Qt.rgba(0.88, 0.32, 0.32, 1)).g,
                                      (hostGrid.theme.accentRed ?? Qt.rgba(0.88, 0.32, 0.32, 1)).b, 0.80)
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }

                    MouseArea {
                        id: removeClickArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        preventStealing: true
                        onClicked: ControlCenterConfig.removeTile(tileBtn.tid)
                    }
                }

                MouseArea {
                    id: tileClickArea
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !ControlCenterConfig.isLiveEdit
                    acceptedButtons: (tileBtn.tid === "wifi" || tileBtn.tid === "bluetooth") ? (Qt.LeftButton | Qt.RightButton) : Qt.LeftButton
                    cursorShape: tileBtn.isAvailable ? Qt.PointingHandCursor : Qt.ForbiddenCursor
                    preventStealing: true

                    onClicked: (mouse) => {

                        switch (tileBtn.tid) {
                        case "wifi":
                            if (mouse.button === Qt.RightButton) {
                                hostGrid.toggleWifi();
                            } else {
                                hostGrid.openWifiRequested();
                            }
                            break;
                        case "nightlight":
                            hostGrid.toggleNightLight();
                            break;
                        case "caffeine":
                            SystemInfo.toggleIdleInhibitor();
                            break;
                        case "dnd":
                            hostGrid.togglednd();
                            break;
                        case "mic":
                            hostGrid.toggleMic();
                            break;
                        case "mute":
                            hostGrid.toggleSinkMute();
                            break;
                        case "gamemode":
                            hostGrid.toggleGameMode();
                            break;
                        case "clipboard":
                            hostGrid.openClipboard();
                            break;
                        case "darkmode":
                            hostGrid.toggleDarkMode();
                            break;
                        case "emoji":
                            hostGrid.openEmoji();
                            break;
                        case "screenshot":
                            hostGrid.takeScreenshot();
                            break;
                        case "lock":
                            hostGrid.lockSession();
                            break;
                        case "bluetooth":
                            if (mouse.button === Qt.RightButton) {
                                hostGrid.toggleBt();
                            } else {
                                hostGrid.openBluetoothRequested();
                            }
                            break;
                        case "airplane":
                            hostGrid.toggleAirplane();
                            break;
                    }
                }
            }
        }
