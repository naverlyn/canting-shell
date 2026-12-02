import QtQuick
import QtQuick.Layouts
import "../Common"

RowLayout {
    id: headerBar
    required property var theme
    required property string font
    required property bool btEnabled
    required property bool btAvailable

    signal enableRequested()
    signal disableRequested()

    Layout.fillWidth: true
    spacing: 10

    Text {
        text: "Bluetooth"
        font.family: headerBar.font
        font.pixelSize: Style.px(20)
        font.bold: true
        color: headerBar.theme.textPrimary
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
    }

    Text {
        visible: !headerBar.btAvailable
        text: "Unavailable"
        font.family: headerBar.font
        font.pixelSize: Style.px(12)
        color: headerBar.theme.textMuted
        Layout.alignment: Qt.AlignVCenter
    }

    // Pill Toggle Switch
    SwitchToggle {
        visible: headerBar.btAvailable
        checked: headerBar.btEnabled
        autoToggle: false
        invertThumb: true
        onToggled: (nextState) => {
            if (nextState) headerBar.enableRequested();
            else headerBar.disableRequested();
        }
    }
}
