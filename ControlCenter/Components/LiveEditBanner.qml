import QtQuick
import QtQuick.Layouts
import ".."
import "../../Settings/Components/Common"

Rectangle {
    id: editBanner
    required property var hostCenter

    visible: ControlCenterConfig.isLiveEdit
    width: parent.width
    height: 42
    radius: 10
    color: hostCenter.theme.bgSurface
    border.color: hostCenter.theme.bgBorder
    border.width: 1

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 8
        spacing: 8

        Text {
            text: "󰏫"
            font.family: hostCenter.font
            font.pixelSize: 13
            color: hostCenter.theme.accentPrimary
        }

        Text {
            text: "Edit"
            font.family: hostCenter.font
            font.pixelSize: 12
            font.bold: true
            color: hostCenter.theme.textPrimary
        }

        // 1P / 2P / 3P Sliding Segmented Panel Count Selector
        Rectangle {
            id: pCountTrack
            readonly property int activeIdx: Math.max(0, Math.min(2, (ControlCenterConfig.panelLayout === "horizontal" ? ControlCenterConfig.panelCount : 1) - 1))
            implicitWidth: 88
            height: 28
            radius: 8
            color: hostCenter.theme.bgBase
            border.color: hostCenter.theme.bgBorder
            border.width: 1

            Rectangle {
                y: 3
                height: parent.height - 6
                width: (parent.width - 6 - 4) / 3
                x: 3 + pCountTrack.activeIdx * (width + 2)
                radius: 6
                color: hostCenter.theme.bgSelected
                border.color: hostCenter.theme.accentPrimary
                border.width: 1
                Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 3
                spacing: 2

                Repeater {
                    model: [1, 2, 3]
                    delegate: Rectangle {
                        id: pCountBtn
                        required property int modelData
                        required property int index
                        readonly property bool isActiveCount: pCountTrack.activeIdx === index
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 6
                        color: !isActiveCount && pCountHover.hovered ? hostCenter.theme.bgHover : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }

                        HoverHandler { id: pCountHover }

                        Text {
                            anchors.fill: parent
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: pCountBtn.modelData + "P"
                            font.family: hostCenter.font
                            font.pixelSize: 10
                            font.bold: pCountBtn.isActiveCount
                            color: pCountBtn.isActiveCount ? hostCenter.theme.accentPrimary : hostCenter.theme.textSecondary
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true
                            onClicked: ControlCenterConfig.setPanelCount(pCountBtn.modelData)
                        }
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        ActionButton {
            label: "Reset"
            danger: true
            btnHeight: 28
            onClicked: ControlCenterConfig.resetDefaults()
        }

        ActionButton {
            label: "Done"
            primary: true
            btnHeight: 28
            onClicked: ControlCenterConfig.isLiveEdit = false
        }
    }
}
