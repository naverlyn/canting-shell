import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Rectangle {
    id: sw
    property bool checked: false
    property bool interactive: true
    property bool autoToggle: true
    property bool pressedState: false
    property bool invertThumb: false
    property color activeColor: Style.theme.accentPrimary ?? "#7aa2f7"
    signal toggled(bool newState)

    implicitWidth: 44
    implicitHeight: 24
    width: 44
    height: 24
    radius: height / 2
    scale: (swMouse.pressed || sw.pressedState) ? 0.94 : 1.0
    color: sw.checked ? sw.activeColor : Style.theme.bgSelected
    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

    Behavior on scale { NumberAnimation { duration: Style.animFast; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: Style.animNormal } }

    Rectangle {
        width: sw.height - 6
        height: sw.height - 6
        radius: height / 2
        anchors.verticalCenter: parent.verticalCenter
        x: sw.checked ? parent.width - width - 3 : 3
        color: sw.checked
            ? (sw.invertThumb ? Style.theme.bgBase : "#ffffff")
            : (Style.theme.textPrimary ?? "#c0caf5")

        Behavior on x { NumberAnimation { duration: Style.animNormal; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Style.animNormal } }
    }

    MouseArea {
        id: swMouse
        anchors.fill: parent
        enabled: sw.interactive && sw.enabled
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            const nextState = !sw.checked;
            if (sw.autoToggle) sw.checked = nextState;
            sw.toggled(nextState);
        }
    }
}
