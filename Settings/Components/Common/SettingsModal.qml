import QtQuick
import QtQuick.Layouts

// Unified in-page overlay modal with backdrop dismiss, Escape key support, and smooth open/close transitions.
Item {
    id: modalRoot

    property bool modalOpen: false
    property int modalWidth: 440
    property int modalPadding: 22
    property int contentSpacing: 14
    property bool dismissOnBackdrop: true
    property color cardBorderColor: Style.theme.bgBorder
    default property alias content: modalBody.data

    signal closed()

    function open() {
        modalOpen = true;
        forceActiveFocus();
    }

    function close() {
        if (!modalOpen) return;
        modalOpen = false;
        closed();
    }

    anchors.fill: parent
    z: 9000
    visible: opacity > 0.01
    opacity: modalOpen ? 1.0 : 0.0
    focus: modalOpen

    Behavior on opacity { NumberAnimation { duration: Style.animNormal; easing.type: Easing.OutCubic } }

    data: [
        Shortcut {
            sequence: "Escape"
            enabled: modalRoot.modalOpen
            onActivated: modalRoot.close()
        },

        // Dimmed backdrop
        Rectangle {
            anchors.fill: parent
            color: Style.withAlpha("#000000", 0.55)

            HoverHandler {
                blocking: true
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (modalRoot.dismissOnBackdrop) modalRoot.close();
                }
            }
        },

        // Centered modal card
        Rectangle {
            id: modalCard
            anchors.centerIn: parent
            width: Math.min(modalRoot.modalWidth, parent.width - 32)
            implicitHeight: modalBody.implicitHeight + modalRoot.modalPadding * 2
            height: Math.min(implicitHeight, parent.height - 40)
            radius: Style.cardRadius + 2
            color: Style.theme.bgSurface
            border.color: modalRoot.cardBorderColor
            border.width: 1
            scale: modalRoot.modalOpen ? 1.0 : 0.96

            Behavior on scale { NumberAnimation { duration: Style.animNormal; easing.type: Easing.OutCubic } }

            // Swallow clicks and hover inside the card so they don't bleed through to background
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {}
            }

            ColumnLayout {
                id: modalBody
                anchors.fill: parent
                anchors.margins: modalRoot.modalPadding
                spacing: modalRoot.contentSpacing
            }
        }
    ]
}
