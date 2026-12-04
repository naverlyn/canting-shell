import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Rectangle {
    id: actBtn
    property string iconText: ""
    property string label: ""
    property bool danger: false
    property bool primary: false
    property bool btnEnabled: true
    property int btnHeight: 32
    property int minWidth: 0
    signal clicked()

    readonly property color activeCol: danger ? Style.theme.accentRed : Style.theme.accentPrimary

    implicitWidth: Math.max(minWidth, actRow.implicitWidth + 24)
    implicitHeight: btnHeight
    width: visible ? implicitWidth : 0
    height: visible ? implicitHeight : 0
    Layout.preferredWidth: visible ? implicitWidth : 0
    Layout.preferredHeight: visible ? implicitHeight : 0
    Layout.alignment: Qt.AlignVCenter
    radius: 8
    opacity: btnEnabled ? 1.0 : 0.4
    scale: actMouse.pressed ? 0.95 : (actHover.hovered && actBtn.btnEnabled ? 1.02 : 1.0)
    color: !btnEnabled
        ? Style.theme.bgBase
        : (danger
            ? (actMouse.pressed
                ? Style.withAlpha(Style.theme.accentRed, 0.28)
                : (actHover.hovered ? Style.withAlpha(Style.theme.accentRed, 0.20) : Style.withAlpha(Style.theme.accentRed, 0.10)))
            : (primary
                ? (actMouse.pressed
                    ? Style.withAlpha(Style.theme.accentPrimary, 0.28)
                    : (actHover.hovered ? Style.withAlpha(Style.theme.accentPrimary, 0.22) : Style.withAlpha(Style.theme.accentPrimary, 0.14)))
                : (actMouse.pressed
                    ? Style.theme.bgSelected
                    : (actHover.hovered ? Style.withAlpha(Style.theme.accentPrimary, 0.14) : Style.theme.bgBase))))
    border.color: danger
        ? "transparent"
        : (primary
            ? Style.withAlpha(Style.theme.accentPrimary, actHover.hovered ? 0.75 : 0.45)
            : (actHover.hovered && btnEnabled ? Style.withAlpha(Style.theme.accentPrimary, 0.5) : Style.theme.bgBorder))
    border.width: danger ? 0 : 1

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 140 } }

    HoverHandler { id: actHover }

    RowLayout {
        id: actRow
        anchors.centerIn: parent
        spacing: 6

        Text {
            visible: actBtn.iconText !== ""
            Layout.preferredWidth: 14
            Layout.alignment: Qt.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            text: actBtn.iconText
            font.family: Style.font
            font.pixelSize: Style.px(12)
            color: actBtn.danger
                ? Style.theme.accentRed
                : (actHover.hovered && actBtn.btnEnabled ? actBtn.activeCol : Style.theme.textSecondary)

            Behavior on color { ColorAnimation { duration: 140 } }
        }

        Text {
            id: actTxt
            Layout.alignment: Qt.AlignVCenter
            text: actBtn.label
            font.family: Style.font
            font.pixelSize: Style.px(11)
            font.bold: Style.boldHeadings
            font.letterSpacing: Style.letterSpacing
            font.hintingPreference: Style.fontHintingEnum
            antialiasing: Style.fontAntialiasing
            renderType: Style.fontRenderTypeEnum
            color: actBtn.danger
                ? Style.theme.accentRed
                : (actBtn.primary || (actHover.hovered && actBtn.btnEnabled) ? actBtn.activeCol : Style.theme.textPrimary)

            Behavior on color { ColorAnimation { duration: 140 } }
        }
    }

    MouseArea {
        id: actMouse
        anchors.fill: parent
        enabled: actBtn.btnEnabled
        cursorShape: actBtn.btnEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: actBtn.clicked()
    }
}
