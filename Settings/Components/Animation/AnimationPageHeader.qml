import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"
import ".."

RowLayout {
    required property var root
    Layout.fillWidth: true
    spacing: 14

    ColumnLayout {
        spacing: 2
        Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

        Text {
            text: "Animations"
            font.family: root.font
            font.pixelSize: Style.px(20)
            font.bold: true
            color: root.theme.textPrimary
        }
    }

    Item {
        Layout.fillWidth: true
    }

    RowLayout {
        id: headerBtnRow
        spacing: 6
        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

        // Create Custom Animation Button
        MiniIconButton {
            iconText: root.isCreatingCustom ? "󰅖" : "󰐕"
            active: root.isCreatingCustom
            onClicked: {
                root.isCreatingCustom = !root.isCreatingCustom;
                if (root.isCreatingCustom) root.triggerPreview();
            }
        }

        // Quick Reload Button
        MiniIconButton {
            iconText: "󰑐"
            onClicked: root.queryProcRef.running = true
        }
    }
}
