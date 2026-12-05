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
    spacing: 8

    ActionButton {
        label: "Test Live Motion"
        onClicked: root.testLiveMotion()
    }

    ActionButton {
        label: "Save & Apply Profile"
        primary: true
        onClicked: root.saveCustomAnimation()
    }

    MiniIconButton {
        iconText: "󰅖"
        onClicked: root.isCreatingCustom = false
    }
}
