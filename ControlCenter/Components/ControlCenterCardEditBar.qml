import QtQuick
import QtQuick.Layouts
import ".."
import "../../Settings/Components/Common"

Rectangle {
    id: cardEditBar
    required property var hostCenter
    required property var hostMainRect
    required property var hostWrapper

    visible: ControlCenterConfig.isLiveEdit && hostWrapper.isCardEnabled
    width: parent.width
    height: 32
    radius: 8
    color: hostWrapper.isDropTarget
        ? Style.withAlpha(hostCenter.theme.accentPrimary, 0.18)
        : (cardDragMouseArea.containsMouse ? hostCenter.theme.bgHover : hostCenter.theme.bgBase)
    border.color: hostWrapper.isDropTarget
        ? hostCenter.theme.accentPrimary
        : (cardDragMouseArea.containsMouse
            ? Style.withAlpha(hostCenter.theme.accentPrimary, 0.45)
            : hostCenter.theme.bgBorder)
    border.width: hostWrapper.isDropTarget ? 1.5 : 1

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 5
        spacing: 6

        // Drag handle grip icon
        Text {
            text: "󰇘"
            font.family: hostCenter.font
            font.pixelSize: 13
            color: (hostWrapper.isDropTarget || cardDragMouseArea.containsMouse)
                ? hostCenter.theme.accentPrimary
                : hostCenter.theme.textMuted
        }

        Text {
            readonly property var cardDefObj: ControlCenterConfig.getCardDef(hostWrapper.cardId)
            visible: (cardDefObj ? cardDefObj.icon : "") !== ""
            text: cardDefObj ? cardDefObj.icon : ""
            font.family: hostCenter.font
            font.pixelSize: 12
            color: hostCenter.theme.accentPrimary
        }

        Text {
            text: ControlCenterConfig.getCardDef(hostWrapper.cardId).label
            font.family: hostCenter.font
            font.pixelSize: 11
            font.bold: true
            color: hostCenter.theme.textPrimary
        }

        Text {
            text: hostWrapper.isDropTarget ? "Drop here" : (cardDragMouseArea.containsMouse ? "· Drag" : "")
            font.family: hostCenter.font
            font.pixelSize: 10
            color: hostWrapper.isDropTarget ? hostCenter.theme.accentPrimary : hostCenter.theme.textMuted
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        Row {
            id: rightButtonsRow
            spacing: 5
            z: 10

            // Media Compact/Big/Auto Mode Toggle Pill
            ActionButton {
                visible: hostWrapper.cardId === "media"
                label: ControlCenterConfig.mediaEffectiveBadge
                primary: true
                btnHeight: 24
                onClicked: ControlCenterConfig.cycleMediaWidgetStyle()
            }

            // Connectivity grid size (2x2 .. 6x6)
            ActionButton {
                visible: hostWrapper.cardId === "connectivity"
                label: ControlCenterConfig.groupSize + "x" + ControlCenterConfig.groupSize
                primary: true
                btnHeight: 24
                onClicked: ControlCenterConfig.cycleGroupSize()
            }

            // Remove Card Button
            MiniIconButton {
                iconText: "󰅖"
                dangerHover: true
                onClicked: ControlCenterConfig.setCardVisible(hostWrapper.cardId, false)
            }
        }
    }

    // Drag MouseArea covering toolbar except right buttons
    MouseArea {
        id: cardDragMouseArea
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            rightMargin: rightButtonsRow.width + 10
        }
        hoverEnabled: true
        cursorShape: hostCenter.isDraggingCard ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        preventStealing: true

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
            const pt = cardDragMouseArea.mapToItem(hostMainRect, mouse.x, mouse.y);
            if (!dragStarted && Math.hypot(mouse.x - pressX, mouse.y - pressY) > 5) {
                dragStarted = true;
                hostCenter.startCardDrag(hostWrapper.cardId, hostWrapper.enabledIdx, pt.x, pt.y);
            } else if (dragStarted) {
                hostCenter.updateCardDrag(pt.x, pt.y);
            }
        }

        onReleased: (mouse) => {
            if (dragStarted) {
                const pt = cardDragMouseArea.mapToItem(hostMainRect, mouse.x, mouse.y);
                hostCenter.updateCardDrag(pt.x, pt.y);
                hostCenter.finishCardDrag();
                dragStarted = false;
            }
        }

        onCanceled: {
            if (dragStarted) {
                hostCenter.finishCardDrag();
                dragStarted = false;
            }
        }
    }
}
