import QtQuick
import QtQuick.Layouts
import "../../Settings/Components"

ColumnLayout {
    id: root

    required property var theme
    required property string font
    required property bool isActive

    property int activeTab: 0 // 0: Display, 1: Mouse & Touchpad

    spacing: 10

    // Sliding segmented tab bar
    Rectangle {
        id: dispTabTrack
        readonly property Item activeItem: dispTabRepeater.itemAt(root.activeTab)

        height: 30
        implicitWidth: dispTabRow.implicitWidth + 6
        radius: 8
        color: root.theme.bgBase
        border.color: root.theme.bgBorder
        border.width: 1
        Layout.alignment: Qt.AlignLeft

        Rectangle {
            y: 3
            height: parent.height - 6
            x: dispTabTrack.activeItem ? (dispTabRow.x + dispTabTrack.activeItem.x) : 3
            width: dispTabTrack.activeItem ? dispTabTrack.activeItem.width : 0
            visible: width > 0
            radius: 6
            color: root.theme.bgSelected
            border.color: root.theme.accentPrimary
            border.width: 1

            Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        }

        Row {
            id: dispTabRow
            x: 3
            y: 3
            height: parent.height - 6
            spacing: 2

            Repeater {
                id: dispTabRepeater
                model: ["Display", "Mouse & Touchpad"]

                delegate: Rectangle {
                    id: dispTabBtn
                    required property string modelData
                    required property int index
                    readonly property bool isSel: root.activeTab === index

                    height: parent.height
                    implicitWidth: tabLbl.implicitWidth + 20
                    radius: 6
                    color: !isSel && tabHover.hovered ? root.theme.bgHover : "transparent"
                    Behavior on color { ColorAnimation { duration: 120 } }

                    HoverHandler { id: tabHover }

                    Text {
                        id: tabLbl
                        anchors.centerIn: parent
                        text: dispTabBtn.modelData
                        font.family: root.font
                        font.pixelSize: 12
                        font.bold: dispTabBtn.isSel
                        color: dispTabBtn.isSel ? root.theme.accentPrimary : root.theme.textSecondary
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeTab = dispTabBtn.index
                    }
                }
            }
        }
    }

    Loader {
        visible: root.activeTab === 0
        active: root.isActive && root.activeTab === 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        sourceComponent: Component {
            DisplaySettings {
                theme: root.theme
                font: root.font
            }
        }
    }

    Loader {
        visible: root.activeTab === 1
        active: root.isActive && root.activeTab === 1
        Layout.fillWidth: true
        Layout.fillHeight: true
        sourceComponent: Component {
            MouseSettings {
                theme: root.theme
                font: root.font
            }
        }
    }
}
