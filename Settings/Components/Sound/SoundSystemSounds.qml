import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../../../osd"
import "../.."
import "../Common"
import ".."

ColumnLayout {
    required property var root
    Layout.fillWidth: true
    spacing: 8

    Text {
        text: "System Sounds"
        font.family: root.font
        font.pixelSize: Style.px(13)
        font.bold: true
        color: root.theme.textSecondary
        Layout.leftMargin: 4
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: sysSoundsCol.implicitHeight + 16
        radius: 12
        color: root.theme.bgSurface
        border.color: root.theme.bgBorder
        border.width: 1

        ColumnLayout {
            id: sysSoundsCol
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 8
            }
            spacing: 0

            /* Row 1: Alert Sound Selector */
            Item {
                Layout.fillWidth: true
                height: 44

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 16

                    ColumnLayout {
                        spacing: 2
                        Layout.preferredWidth: root.labelColWidth
                        Layout.alignment: Qt.AlignVCenter

                        Text {
                            text: "Alert Sound"
                            font.family: root.font
                            font.pixelSize: Style.px(13)
                            font.bold: true
                            color: root.theme.textPrimary
                        }
                    }

                    Item { Layout.fillWidth: true }

                    AppDropdown {
                        theme: root.theme
                        font: root.font
                        Layout.preferredWidth: 380
                        implicitWidth: 380
                        menuWidth: 380
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                        options: [
                            { desktop: "bell",               name: "Bell",        desc: "" },
                            { desktop: "dialog-information", name: "Information", desc: "" },
                            { desktop: "window-attention",   name: "Attention",   desc: "" },
                            { desktop: "message",            name: "Message",     desc: "" },
                            { desktop: "complete",           name: "Complete",    desc: "" }
                        ]
                        currentValue: root.selectedAlertSound
                        onSelected: (val) => {
                            root.selectedAlertSound = val;
                            root.playSound(val);
                        }
                    }

                    /* Standardized Play Alert Button */
                    ActionButton {
                        label: "Play"
                        minWidth: root.actionBtnWidth
                        onClicked: root.playSound(root.selectedAlertSound)
                    }
                }
            }
        }
    }
}
