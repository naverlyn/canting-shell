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
    spacing: 12

    ActionButton {
        label: "Close Studio"
        onClicked: root.isCreatingCustom = false
    }

    Item { Layout.fillWidth: true }

    ActionButton {
        label: "Test Live Motion on Hyprland"
        onClicked: root.testLiveMotion()
    }

    ActionButton {
        label: "Save & Apply Profile"
        primary: true
        onClicked: root.saveCustomAnimation()
    }
}
