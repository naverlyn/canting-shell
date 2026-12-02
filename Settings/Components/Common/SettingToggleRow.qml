import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Item {
    id: toggleRow
    property string title: ""
    property string desc: ""
    property bool checked: false
    property bool rowEnabled: true
    property bool announce: false      // emit Style.toast on click
    property bool invertThumb: false   // thumb uses base colour while checked
    property color activeColor: Style.theme.accentPrimary
    signal toggled(bool val)

    Layout.fillWidth: true
    height: toggleRow.desc !== "" ? 52 : 40
    opacity: rowEnabled ? 1.0 : 0.45

    Behavior on opacity { NumberAnimation { duration: 140 } }

    MouseArea {
        id: toggleRowMouse
        anchors.fill: parent
        z: 10
        enabled: toggleRow.rowEnabled
        cursorShape: toggleRow.rowEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            toggleRow.toggled(!toggleRow.checked);
            if (toggleRow.announce)
                Style.toast(toggleRow.title + ": " + (!toggleRow.checked ? "Enabled" : "Disabled"));
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 12

        ColumnLayout {
            spacing: 2
            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: true

            Text {
                text: toggleRow.title
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textPrimary
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                visible: toggleRow.desc !== ""
                text: toggleRow.desc
                font.family: Style.font
                font.pixelSize: Style.px(11)
                font.weight: Style.fontWeightEnum
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textSecondary
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        SwitchToggle {
            checked: toggleRow.checked
            interactive: false
            activeColor: toggleRow.activeColor
            invertThumb: toggleRow.invertThumb
            pressedState: toggleRowMouse.pressed
        }
    }
}
