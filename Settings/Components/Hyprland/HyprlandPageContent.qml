import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"
import ".."

ColumnLayout {
    required property var root
    id: mainCol
    width: parent.width
    spacing: 18

    /* Top Page Header */
    RowLayout {
        Layout.fillWidth: true

        ColumnLayout {
            spacing: 3
            Text {
                text: "Hyprland Settings"
                font.family: root.font
                font.pixelSize: Style.px(20)
                font.bold: true
                color: root.theme.textPrimary
            }
        }

        Item { Layout.fillWidth: true }

        /* Easy / Advanced Mode Switcher */
        Rectangle {
            id: modeTrack
            readonly property int activeIdx: root.advancedMode ? 1 : 0
            implicitWidth: 164
            height: 30
            radius: 8
            color: root.theme.bgBase
            border.color: root.theme.bgBorder
            border.width: 1
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
                y: 3
                height: parent.height - 6
                width: (parent.width - 6 - 3) / 2
                x: 3 + modeTrack.activeIdx * (width + 3)
                radius: 6
                color: root.theme.bgSelected
                border.color: root.theme.accentPrimary
                border.width: 1
                Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 3
                spacing: 3

                Repeater {
                    model: [
                        { label: "Easy",     adv: false },
                        { label: "Advanced", adv: true }
                    ]

                    delegate: Rectangle {
                        id: modeBtn
                        required property var modelData
                        readonly property bool isSel: root.advancedMode === modelData.adv
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 6
                        color: !isSel && modeHover.hovered ? root.theme.bgHover : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }

                        HoverHandler { id: modeHover }

                        Text {
                            anchors.centerIn: parent
                            text: modeBtn.modelData.label
                            font.family: root.font
                            font.pixelSize: Style.px(11)
                            font.bold: modeBtn.isSel
                            color: modeBtn.isSel ? root.theme.accentPrimary : root.theme.textSecondary
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.advancedMode !== modeBtn.modelData.adv) {
                                    root.advancedMode = modeBtn.modelData.adv;
                                    subTabContentAnim.restart();
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    ParallelAnimation {
        id: subTabContentAnim
        NumberAnimation {
            target: subTabContentContainer
            property: "opacity"
            from: 0.35
            to: 1.0
            duration: 200
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: subTabContentTranslate
            property: "y"
            from: 8
            to: 0
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    /* Sub-Tab Navigation Bar */
    SubTabBar {
        currentIndex: root.currentSubTab
        tabs: root.advancedMode
            ? [
                { idx: 0, icon: "󰖲", label: "General & Layout" },
                { idx: 1, icon: "󰏘", label: "Window Decoration" },
                { idx: 2, icon: "󰕮", label: "Window Rules" },
                { idx: 3, icon: "󰌒", label: "Gestures & Touchpad" },
                { idx: 4, icon: "󰒓", label: "Misc & Compositor" }
              ]
            : [
                { idx: 0, icon: "󰖲", label: "General & Layout" },
                { idx: 1, icon: "󰏘", label: "Window Decoration" }
              ]
        onTabSelected: (idx) => {
            root.currentSubTab = idx;
            subTabContentAnim.restart();
        }
    }

    ColumnLayout {
        id: subTabContentContainer
        Layout.fillWidth: true
        spacing: 16
        transform: Translate { id: subTabContentTranslate; y: 0 }

    // TAB 0: GENERAL & LAYOUT
    HyprlandLiveWindowLayoutPreview {
        root: mainCol.root
    }

    // TAB 1: WINDOW DECORATION
    HyprlandWindowCornerRounding {
        root: mainCol.root
    }

    // TAB 2: WINDOW RULES
    HyprlandWindowRules {
        root: mainCol.root
    }

    // TAB 3: GESTURES & TOUCHPAD
    HyprlandTouchpadWorkspaceGestures {
        root: mainCol.root
    }

    // TAB 4: MISC & COMPOSITOR
    HyprlandDisplaySyncRefresh {
        root: mainCol.root
    }
}
}
