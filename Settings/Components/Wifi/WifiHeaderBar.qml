import QtQuick
import QtQuick.Layouts
import "../Common"

RowLayout {
    id: headerBar
    required property var theme
    required property string font
    required property bool wifiEnabled

    signal enableRequested()
    signal disableRequested()

    Layout.fillWidth: true
    spacing: 10

    Text {
        text: "Wi-Fi"
        font.family: headerBar.font
        font.pixelSize: Style.px(20)
        font.bold: true
        color: headerBar.theme.textPrimary
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
    }

    // Pill Toggle Switch
    SwitchToggle {
        checked: headerBar.wifiEnabled
        autoToggle: false
        invertThumb: true
        onToggled: (nextState) => {
            if (nextState) headerBar.enableRequested();
            else headerBar.disableRequested();
        }
    }
}
