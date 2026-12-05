import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../Common"

RowLayout {
    required property var stageRoot
    Layout.fillWidth: true
    spacing: 10

    ColumnLayout {
        spacing: 2
        Layout.fillWidth: true

        RowLayout {
            spacing: 8
            Text {
                text: "Interactive Lock Screen Stage"
                font.family: stageRoot.font
                font.pixelSize: Style.px(13)
                font.bold: true
                color: stageRoot.theme.textPrimary
            }

            // Live Unsaved Pill
            Rectangle {
                visible: stageRoot.hasUnsavedMoves
                height: 18
                implicitWidth: unBadgeText.implicitWidth + 10
                radius: 4
                color: Qt.rgba(stageRoot.theme.accentOrange.r, stageRoot.theme.accentOrange.g, stageRoot.theme.accentOrange.b, 0.18)
                border.color: Qt.rgba(stageRoot.theme.accentOrange.r, stageRoot.theme.accentOrange.g, stageRoot.theme.accentOrange.b, 0.4)
                border.width: 1

                Text {
                    id: unBadgeText
                    anchors.centerIn: parent
                    text: "Unsaved Moves"
                    font.family: stageRoot.font
                    font.pixelSize: Style.px(9)
                    font.bold: true
                    color: stageRoot.theme.accentOrange
                }
            }
        }

        Text {
            text: stageRoot.previewMode
                ? "Live Preview Mode active: rendering real clock, date, and lock screen typography"
                : "Drag any label or password box across the screen (snaps to center & sibling edges)"
            font.family: stageRoot.font
            font.pixelSize: Style.px(11)
            color: stageRoot.theme.textSecondary
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
    }

    Item { Layout.fillWidth: true }

    // Action & Mode Buttons
    RowLayout {
        spacing: 6
        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        Layout.fillWidth: false
        Layout.preferredWidth: implicitWidth
        Layout.minimumWidth: implicitWidth

        // Preview Animation Button
        ActionButton {
            label: "Preview Anim"
            btnHeight: 28
            onClicked: stageRoot.playAnimationPreview(LockscreenConfig.animation_style)
        }

        // Snap Toggle Button
        ActionButton {
            label: "Snap"
            primary: stageRoot.snapEnabled
            btnHeight: 28
            onClicked: stageRoot.snapEnabled = !stageRoot.snapEnabled
        }

        // Snap Selected to Center X: 0
        ActionButton {
            visible: (stageRoot.selectedIndex >= 0 && stageRoot.selectedIndex < stageRoot.liveBlocks.length) || stageRoot.selectedIndex === -2
            label: "Center X: 0"
            btnHeight: 28
            onClicked: {
                if (stageRoot.selectedIndex === -2) {
                    stageRoot.liveInputX = 0;
                    stageRoot.inputHalign = "center";
                    stageRoot.hasUnsavedMoves = true;
                    stageRoot.inputMoved(0, stageRoot.liveInputY, "center", stageRoot.inputValign);
                    stageRoot.refreshTrigger++;
                } else if (stageRoot.selectedIndex >= 0 && stageRoot.selectedIndex < stageRoot.liveBlocks.length) {
                    let b = stageRoot.liveBlocks[stageRoot.selectedIndex];
                    b.halign = "center";
                    b.position_x = 0;
                    stageRoot.hasUnsavedMoves = true;
                    stageRoot.blockMoved(stageRoot.selectedIndex, 0, b.position_y, "center", b.valign);
                    stageRoot.liveBlocks = stageRoot.liveBlocks.slice();
                    stageRoot.refreshTrigger++;
                }
            }
        }

        // Remove Selected Module Button
        MiniIconButton {
            visible: stageRoot.selectedIndex >= 0 && stageRoot.selectedIndex < stageRoot.liveBlocks.length
            iconText: "󰆴"
            dangerHover: true
            onClicked: stageRoot.removeModule(stageRoot.selectedIndex)
        }

        // Reset Positions Button
        MiniIconButton {
            visible: stageRoot.hasUnsavedMoves
            iconText: "󰜉"
            onClicked: {
                stageRoot.hasUnsavedMoves = false;
                stageRoot.syncBlocks();
                stageRoot.resetRequested();
                stageRoot.refreshTrigger++;
            }
        }

        // Apply Layout / Save Positions Button
        ActionButton {
            label: stageRoot.hasUnsavedMoves ? "Apply Layout" : "Save Positions"
            primary: stageRoot.hasUnsavedMoves
            btnHeight: 28
            onClicked: {
                stageRoot.hasUnsavedMoves = false;
                stageRoot.applyRequested(stageRoot.liveBlocks);
            }
        }
    }
}
