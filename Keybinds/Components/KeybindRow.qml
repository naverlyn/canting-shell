import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    required property var theme
    required property string font
    required property var bindItem

    signal executeRequested(var bindItem)
    signal copyRequested(var bindItem)

    property bool justCopied: false

    Timer {
        id: copiedResetTimer
        interval: 1400
        repeat: false
        onTriggered: root.justCopied = false
    }

    function triggerCopy() {
        root.justCopied = true;
        copiedResetTimer.restart();
        root.copyRequested(root.bindItem);
    }

    width: ListView.view ? ListView.view.width : 680
    height: 48
    radius: 10
    scale: rowMouse.pressed ? 0.99 : 1.0
    color: (rowMouse.containsMouse || copyMouse.containsMouse) ? root.theme.bgHover : "transparent"
    Behavior on color { ColorAnimation { duration: 100 } }
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                root.triggerCopy();
            } else {
                root.executeRequested(root.bindItem);
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        // Description & dispatcher
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: root.bindItem.title || ""
                font.family: root.font
                font.pixelSize: 13
                font.bold: true
                color: root.theme.textPrimary
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: (root.bindItem.dispatcherLabel || "") !== ""
                text: root.bindItem.dispatcherLabel || ""
                font.family: root.font
                font.pixelSize: 10
                color: root.theme.textMuted
                elide: Text.ElideRight
            }
        }

        // Hover-revealed Copy button
        Rectangle {
            id: copyBtn
            Layout.preferredWidth: 26
            Layout.preferredHeight: 26
            Layout.alignment: Qt.AlignVCenter
            radius: 6
            opacity: (rowMouse.containsMouse || copyMouse.containsMouse || root.justCopied) ? 1.0 : 0.0
            visible: opacity > 0.01
            scale: copyMouse.pressed ? 0.88 : (copyMouse.containsMouse ? 1.08 : 1.0)
            color: root.justCopied
                ? Qt.rgba(root.theme.accentGreen.r, root.theme.accentGreen.g, root.theme.accentGreen.b, 0.18)
                : (copyMouse.containsMouse ? Qt.rgba(root.theme.accentPrimary.r, root.theme.accentPrimary.g, root.theme.accentPrimary.b, 0.16) : "transparent")

            Behavior on opacity { NumberAnimation { duration: 110 } }
            Behavior on color { ColorAnimation { duration: 110 } }
            Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

            Text {
                anchors.centerIn: parent
                text: root.justCopied ? "󰄬" : "󰆏"
                font.family: root.font
                font.pixelSize: 12
                color: root.justCopied
                    ? root.theme.accentGreen
                    : (copyMouse.containsMouse ? root.theme.accentPrimary : root.theme.textSecondary)
                Behavior on color { ColorAnimation { duration: 110 } }
            }

            MouseArea {
                id: copyMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: (mouse) => {
                    mouse.accepted = true;
                    root.triggerCopy();
                }
            }
        }

        // Keycap combo
        Row {
            Layout.alignment: Qt.AlignVCenter
            spacing: 5

            Repeater {
                model: root.bindItem.mods || []
                delegate: Row {
                    spacing: 5
                    required property string modelData

                    KeycapBadge {
                        theme: root.theme
                        font: root.font
                        label: modelData
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "+"
                        font.family: root.font
                        font.pixelSize: 11
                        color: root.theme.textMuted
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            KeycapBadge {
                theme: root.theme
                font: root.font
                label: root.bindItem.keyLabel || ""
                isPrimary: true
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
