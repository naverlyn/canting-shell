import QtQuick
import QtQuick.Layouts
import ".."
import "../../Settings/Components/Common"

Rectangle {
    id: poolTray
    required property var hostCenter

    visible: ControlCenterConfig.isLiveEdit && (ControlCenterConfig.unassignedCards.length > 0 || ControlCenterConfig.unassignedTiles.length > 0)
    width: parent.width
    implicitHeight: poolCol.implicitHeight + 20
    radius: 10
    color: hostCenter.theme.bgBase
    border.color: hostCenter.theme.bgBorder
    border.width: 1

    Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
    Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }

    ColumnLayout {
        id: poolCol
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: 10
        }
        spacing: 12

        // Available Sections (Unassigned Cards) — matches Bar Settings Available Building Blocks
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            visible: ControlCenterConfig.unassignedCards.length > 0

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Available Sections"
                    font.family: hostCenter.font
                    font.pixelSize: Style.px(11)
                    font.bold: true
                    color: hostCenter.theme.accentPrimary
                }

                Text {
                    text: "(" + ControlCenterConfig.unassignedCards.length + " available)"
                    font.family: hostCenter.font
                    font.pixelSize: Style.px(11)
                    color: hostCenter.theme.textMuted
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "Click to add to panel"
                    font.family: hostCenter.font
                    font.pixelSize: Style.px(10)
                    color: hostCenter.theme.textMuted
                }
            }

            Flow {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: ControlCenterConfig.unassignedCards

                    delegate: Rectangle {
                        id: secChip
                        required property var modelData
                        implicitWidth: cChipRow.implicitWidth + 16
                        implicitHeight: 30
                        width: implicitWidth
                        height: implicitHeight
                        radius: 8
                        scale: cChipMouse.pressed ? 0.96 : (cChipHover.hovered ? 1.02 : 1.0)
                        color: cChipHover.hovered ? hostCenter.theme.bgHover : hostCenter.theme.bgSurface
                        border.color: cChipHover.hovered ? hostCenter.theme.accentPrimary : hostCenter.theme.bgBorder
                        border.width: 1

                        Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                        HoverHandler { id: cChipHover }

                        Row {
                            id: cChipRow
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                width: 16
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignHCenter
                                text: secChip.modelData.icon || ""
                                font.family: hostCenter.font
                                font.pixelSize: Style.px(13)
                                color: hostCenter.theme.accentPrimary
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: secChip.modelData.label || ""
                                font.family: hostCenter.font
                                font.pixelSize: Style.px(11)
                                font.bold: true
                                color: hostCenter.theme.textPrimary
                            }
                        }

                        MouseArea {
                            id: cChipMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true
                            onClicked: ControlCenterConfig.setCardVisible(secChip.modelData.id, true)
                        }
                    }
                }
            }
        }

        // Available Quick Settings Tiles (Unassigned Tiles)
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            visible: ControlCenterConfig.unassignedTiles.length > 0

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Available Tiles"
                    font.family: hostCenter.font
                    font.pixelSize: Style.px(11)
                    font.bold: true
                    color: hostCenter.theme.accentPrimary
                }

                Text {
                    text: "(" + ControlCenterConfig.unassignedTiles.length + " available)"
                    font.family: hostCenter.font
                    font.pixelSize: Style.px(11)
                    color: hostCenter.theme.textMuted
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "Click to add to panel"
                    font.family: hostCenter.font
                    font.pixelSize: Style.px(10)
                    color: hostCenter.theme.textMuted
                }
            }

            Flow {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: ControlCenterConfig.unassignedTiles

                    delegate: Rectangle {
                        id: tileChip
                        required property var modelData
                        implicitWidth: tChipRow.implicitWidth + 16
                        implicitHeight: 30
                        width: implicitWidth
                        height: implicitHeight
                        radius: 8
                        scale: tChipMouse.pressed ? 0.96 : (tChipHover.hovered ? 1.02 : 1.0)
                        color: tChipHover.hovered ? hostCenter.theme.bgHover : hostCenter.theme.bgSurface
                        border.color: tChipHover.hovered ? hostCenter.theme.accentPrimary : hostCenter.theme.bgBorder
                        border.width: 1

                        Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                        HoverHandler { id: tChipHover }

                        Row {
                            id: tChipRow
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                width: 16
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignHCenter
                                text: tileChip.modelData.icon || "󰒓"
                                font.family: hostCenter.font
                                font.pixelSize: Style.px(13)
                                color: hostCenter.theme.accentPrimary
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: tileChip.modelData.label || ""
                                font.family: hostCenter.font
                                font.pixelSize: Style.px(11)
                                font.bold: true
                                color: hostCenter.theme.textPrimary
                            }
                        }

                        MouseArea {
                            id: tChipMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true
                            onClicked: ControlCenterConfig.setCardVisible("tile:" + tileChip.modelData.id, true)
                        }
                    }
                }
            }
        }
    }
}
