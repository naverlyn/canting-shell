import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"

Item {
    required property var root
    id: rowItem
    required property var modelData
    required property int index
    Layout.fillWidth: true
    clip: true
    readonly property bool isEditing: root.editingUid === modelData.uid && root.editingUid !== -1
    readonly property bool isConfirmingUnbind: root.confirmingUnbindUid === modelData.uid

    implicitHeight: (isEditing && editDrawerLoader.item) ? (50 + editDrawerLoader.item.implicitHeight + 8) : 50

    Behavior on implicitHeight { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    /* Main Shortcut Row */
    Rectangle {
        id: mainRowRect
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            leftMargin: 4
            rightMargin: 4
        }
        height: 50
        radius: 8
        color: rowItem.isEditing ? root.theme.bgSelected : (shortcutMouse.containsMouse ? root.theme.bgHover : "transparent")

        Behavior on color { ColorAnimation { duration: 120 } }

        MouseArea {
            id: shortcutMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.startEditing(modelData)
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 12

            ColumnLayout {
                spacing: 2
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter

                Text {
                    text: root.getFriendlyAction(modelData)
                    font.family: root.font
                    font.pixelSize: Style.px(13)
                    font.bold: true
                    color: root.theme.textPrimary
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: (modelData.dispatcher || "") + (modelData.arg ? " " + modelData.arg : "")
                    font.family: root.font
                    font.pixelSize: Style.px(10)
                    color: root.theme.textSecondary
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                    opacity: 0.8
                }
            }

            /* Keyboard Pills & Edit Trigger */
            RowLayout {
                spacing: 8
                Layout.alignment: Qt.AlignVCenter

                RowLayout {
                    spacing: 4
                    Repeater {
                        model: root.getModPills(modelData.modmask, modelData.key)

                        Rectangle {
                            required property var modelData
                            implicitWidth: keyLabel.implicitWidth + 12
                            height: 24
                            radius: 6
                            color: root.theme.bgBase
                            border.color: root.theme.bgBorder
                            border.width: 1

                            Text {
                                id: keyLabel
                                anchors.centerIn: parent
                                text: modelData
                                font.family: root.font
                                font.pixelSize: Style.px(11)
                                font.bold: true
                                color: root.theme.textPrimary
                            }
                        }
                    }
                }

                /* Edit Button */
                MiniIconButton {
                    iconText: "󰏫"
                    active: rowItem.isEditing
                    onClicked: root.startEditing(modelData)
                }

                /* Remove Button */
                MiniIconButton {
                    iconText: "󰆴"
                    dangerHover: true
                    onClicked: root.deleteKeybind(modelData)
                }
            }
        }
    }

    /* Expandable Edit Drawer (lazy-loaded so 100+ drawers are not instantiated on open) */
    Loader {
        id: editDrawerLoader
        readonly property var delegateRef: rowItem
        readonly property var mainRowRef: mainRowRect
        active: rowItem.isEditing || rowItem.implicitHeight > 50.5
        anchors {
            top: mainRowRect.bottom
            left: parent.left
            right: parent.right
            leftMargin: 8
            rightMargin: 8
            topMargin: 2
        }
        sourceComponent: Component {
            KeyboardShortcutEditDrawer {
                root: editDrawerLoader.delegateRef.root
                rowItem: editDrawerLoader.delegateRef
                mainRowRect: editDrawerLoader.mainRowRef
                modelData: editDrawerLoader.delegateRef.modelData
            }
        }
    }
}
