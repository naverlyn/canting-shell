import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../../Lockscreen"
import "../../../ThemeSwitcher"
import "../Common"

Item {
    id: modalRoot

    property var theme: Theme
    property string font: (modalRoot.theme && modalRoot.theme.fontFamily) ? modalRoot.theme.fontFamily : "Lato Nerd Font"

    signal moduleChosen(string modType)

    visible: false
    anchors.fill: parent
    z: 9000

    Shortcut {
        sequence: "Escape"
        enabled: modalRoot.visible
        onActivated: modalRoot.visible = false
    }

    property real openProgress: 0.0
    onVisibleChanged: {
        if (visible) {
            openProgress = 0.0;
            openAnim.restart();
        }
    }

    NumberAnimation {
        id: openAnim
        target: modalRoot
        property: "openProgress"
        from: 0.0
        to: 1.0
        duration: 180
        easing.type: Easing.OutCubic
    }

    // Dimmed Backdrop
    Rectangle {
        anchors.fill: parent
        color: modalRoot.theme.bgOverlay
        opacity: modalRoot.openProgress
        MouseArea {
            anchors.fill: parent
            onClicked: modalRoot.visible = false
        }
    }

    // Modal Content Card
    Rectangle {
        anchors.centerIn: parent
        width: Math.min(540, parent.width - 40)
        implicitHeight: modalCol.implicitHeight + 28
        radius: 14
        color: modalRoot.theme.bgSurface
        border.color: modalRoot.theme.bgBorder
        border.width: 1
        opacity: modalRoot.openProgress
        scale: 0.96 + 0.04 * modalRoot.openProgress

        // Consume click events so clicking card does not close backdrop
        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: modalCol
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 16
            }
            spacing: 14

            // Modal Header
            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: "Add Lock Screen Module"
                        font.family: modalRoot.font
                        font.pixelSize: Style.px(15)
                        font.bold: true
                        color: modalRoot.theme.textPrimary
                    }
                    Text {
                        text: "Select a component to place on your lock screen"
                        font.family: modalRoot.font
                        font.pixelSize: Style.px(11)
                        color: modalRoot.theme.textSecondary
                    }
                }

                Item { Layout.fillWidth: true }

                // Close Button
                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: closeHover.hovered ? modalRoot.theme.bgHover : "transparent"
                    HoverHandler { id: closeHover }

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        font.family: modalRoot.font
                        font.pixelSize: Style.px(11)
                        color: modalRoot.theme.textSecondary
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: modalRoot.visible = false
                    }
                }
            }

            RowDivider {
                sideMargin: 0
                alpha: 1.0
            }

            // Grid of Available Modules
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: LockscreenConfig.availableModuleDefs
                    delegate: Rectangle {
                        id: itemCard
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 52
                        radius: 8
                        color: itemHover.hovered
                            ? modalRoot.theme.bgHover
                            : modalRoot.theme.bgBase
                        border.color: itemHover.hovered
                            ? modalRoot.theme.accentPrimary
                            : modalRoot.theme.bgBorder
                        border.width: 1

                        HoverHandler { id: itemHover }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 10

                            Rectangle {
                                width: 34
                                height: 34
                                radius: 8
                                color: Qt.rgba(modalRoot.theme.accentPrimary.r, modalRoot.theme.accentPrimary.g, modalRoot.theme.accentPrimary.b, 0.12)

                                Text {
                                    anchors.centerIn: parent
                                    text: itemCard.modelData.icon
                                    font.family: modalRoot.font
                                    font.pixelSize: Style.px(16)
                                    color: modalRoot.theme.accentPrimary
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: itemCard.modelData.name
                                    font.family: modalRoot.font
                                    font.pixelSize: Style.px(12)
                                    font.bold: true
                                    color: modalRoot.theme.textPrimary
                                }

                                Text {
                                    text: itemCard.modelData.desc
                                    font.family: modalRoot.font
                                    font.pixelSize: Style.px(10)
                                    color: modalRoot.theme.textMuted
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                modalRoot.moduleChosen(itemCard.modelData.type);
                                modalRoot.visible = false;
                            }
                        }
                    }
                }
            }
        }
    }
}

