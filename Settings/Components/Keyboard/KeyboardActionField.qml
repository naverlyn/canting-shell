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
    spacing: 10

    Text {
        text: "Action:"
        font.family: root.font
        font.pixelSize: Style.px(11)
        font.bold: true
        color: root.theme.textSecondary
        Layout.preferredWidth: 70
        Layout.alignment: Qt.AlignVCenter
    }

    AppDropdown {
        theme: root.theme
        font: root.font
        Layout.fillWidth: true
        implicitHeight: 32
        menuWidth: width
        options: (root.addDispatcherOptions || []).map(o => ({
            desktop: String(o.val),
            name: String(o.name),
            desc: ""
        }))
        currentValue: String(root.addDispatcher || "exec")
        onSelected: (val) => root.addDispatcher = val
    }

}
