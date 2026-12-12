import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../bar"
import ".."
import "../../Lockscreen"
import "../../ThemeSwitcher"
import "../../Settings/Components/Common"

RowLayout {
    id: root

    property var theme: Theme
    property string font: (theme && theme.fontFamily) ? theme.fontFamily : "Lato Nerd Font"
    property string userName: {
        const u = String(Quickshell.env("USER") || "").trim();
        return u !== "" ? (u.charAt(0).toUpperCase() + u.slice(1)) : "User";
    }

    signal closeRequested()

    width: parent ? parent.width : 300
    implicitHeight: 30
    Layout.preferredHeight: 30
    spacing: 12

    // Native Power Menu Process
    Process {
        id: powerMenuProc
        command: ["qs", "ipc", "call", "powermenu", "toggle"]
        running: false
    }

    // Quickshell Settings Process
    Process {
        id: qsSettingsProc
        command: ["qs", "ipc", "call", "settings", "toggle"]
        running: false
    }

    // Quickshell Control Center Settings Process (opens directly to tab 17)
    Process {
        id: qsCcSettingsProc
        command: ["qs", "ipc", "call", "settings", "open", "controlcenter"]
        running: false
    }

    // Quickshell Users & Profile Settings Process
    Process {
        id: qsUsersSettingsProc
        command: ["qs", "ipc", "call", "settings", "open", "users"]
        running: false
    }

    function openPowerMenu() {
        root.closeRequested();
        powerMenuProc.running = true;
    }

    function openSettings() {
        root.closeRequested();
        qsSettingsProc.running = true;
    }

    function openControlCenterSettings() {
        root.closeRequested();
        qsCcSettingsProc.running = true;
    }

    function openUserProfile() {
        root.closeRequested();
        qsUsersSettingsProc.running = true;
    }

    // User Profile Section (click to open Settings → Users & Profile)
    Rectangle {
        implicitWidth: profileRow.implicitWidth + 14
        implicitHeight: 34
        Layout.maximumWidth: 220
        radius: 17
        color: profileMouse.pressed
            ? Style.withAlpha(root.theme.textPrimary, 0.12)
            : (profileHover.hovered ? Style.withAlpha(root.theme.textPrimary, 0.06) : "transparent")
        Behavior on color { ColorAnimation { duration: 130 } }

        HoverHandler { id: profileHover }

        RowLayout {
            id: profileRow
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 2
            spacing: 8

            Item {
                width: 30
                height: 30

                Rectangle {
                    anchors.fill: parent
                    radius: 15
                    color: Style.withAlpha(root.theme.accentPrimary, 0.18)
                    visible: LockscreenConfig.faceIconPath === ""

                    Text {
                        anchors.centerIn: parent
                        text: ""
                        font.family: root.font
                        font.pixelSize: 14
                        color: root.theme.accentPrimary
                    }
                }

                Item {
                    anchors.fill: parent
                    visible: LockscreenConfig.faceIconPath !== ""

                    Image {
                        id: faceImg
                        anchors.fill: parent
                        source: LockscreenConfig.faceIconPath !== "" ? ("file://" + LockscreenConfig.faceIconPath) : ""
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 120
                        sourceSize.height: 120
                        smooth: true
                        mipmap: true
                        asynchronous: true
                        layer.enabled: true
                        layer.smooth: true
                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: faceCircleMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1.0
                        }
                    }

                    Item {
                        id: faceCircleMask
                        anchors.fill: parent
                        layer.enabled: true
                        layer.smooth: true
                        layer.samples: 4
                        visible: false
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: "#ffffff"
                            antialiasing: true
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: "transparent"
                        border.color: profileHover.hovered ? root.theme.accentPrimary : Style.withAlpha(root.theme.textPrimary, 0.16)
                        border.width: 1
                        antialiasing: true
                        Behavior on border.color { ColorAnimation { duration: 130 } }
                    }
                }
            }

            Text {
                text: root.userName
                font.family: root.font
                font.pixelSize: 13
                font.bold: true
                color: profileHover.hovered ? root.theme.accentPrimary : root.theme.textPrimary
                elide: Text.ElideRight
                Layout.maximumWidth: 160
                Behavior on color { ColorAnimation { duration: 130 } }
            }
        }

        MouseArea {
            id: profileMouse
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openUserProfile()
        }
    }

    Item { Layout.fillWidth: true }

    // Battery Info Pill (only shown when a real battery is detected)
    Rectangle {
        visible: SystemInfo.hasBattery
        width: 76
        height: 30
        radius: 15
        color: Qt.rgba(root.theme.textPrimary.r, root.theme.textPrimary.g, root.theme.textPrimary.b, 0.08)

        Row {
            anchors.centerIn: parent
            spacing: 6
            
            Text {
                text: SystemInfo.batteryIcon ? SystemInfo.batteryIcon : "󰁹"
                font.family: root.font
                font.pixelSize: 13
                color: root.theme.textPrimary
                anchors.verticalCenter: parent.verticalCenter
            }
            
            Text {
                text: SystemInfo.batteryLevel ? SystemInfo.batteryLevel : "AC"
                font.family: root.font
                font.pixelSize: 11
                font.bold: true
                color: root.theme.textPrimary
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    // Circular Edit Tiles (Pencil) Button
    Rectangle {
        id: editTilesBtn
        width: 30; height: 30; radius: 15
        color: ControlCenterConfig.isLiveEdit
            ? Style.withAlpha(root.theme.accentPrimary, 0.22)
            : (editTilesMouse.containsMouse
                ? Style.withAlpha(root.theme.textPrimary, 0.14)
                : Style.withAlpha(root.theme.textPrimary, 0.08))
        scale: editTilesMouse.pressed ? 0.94 : 1.0
        Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }

        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: "󰏫"
            font.family: root.font
            font.pixelSize: 14
            color: ControlCenterConfig.isLiveEdit ? root.theme.accentPrimary : root.theme.textPrimary
        }

        MouseArea {
            id: editTilesMouse
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    root.openControlCenterSettings();
                } else {
                    ControlCenterConfig.isLiveEdit = !ControlCenterConfig.isLiveEdit;
                }
            }
        }
    }

    // Circular Settings Button
    Rectangle {
        id: settingsBtn
        width: 30; height: 30; radius: 15
        color: settingsMouse.containsMouse
            ? Style.withAlpha(root.theme.textPrimary, 0.14)
            : Style.withAlpha(root.theme.textPrimary, 0.08)
        scale: settingsMouse.pressed ? 0.94 : 1.0
        Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }

        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: ""
            font.family: root.font
            font.pixelSize: 14
            color: root.theme.textPrimary
        }

        MouseArea {
            id: settingsMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openSettings()
        }
    }

    // Circular Power Button
    Rectangle {
        id: powerBtn
        width: 30; height: 30; radius: 15
        color: powerMouse.pressed
            ? Style.withAlpha(root.theme.accentRed, 0.28)
            : (powerMouse.containsMouse ? Style.withAlpha(root.theme.accentRed, 0.22) : Style.withAlpha(root.theme.accentRed, 0.14))
        scale: powerMouse.pressed ? 0.94 : 1.0
        Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }

        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: "󰐥"
            font.family: root.font
            font.pixelSize: 14
            color: root.theme.accentRed
        }

        MouseArea {
            id: powerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openPowerMenu()
        }
    }
}
