import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../utils"
import ".."
import "../../ThemeSwitcher"
import "../../Settings/Components/Common"
import "../../Settings/Components/Bluetooth"

PanelWindow {
    id: root

    property var theme: Theme
    property string font: (theme && theme.fontFamily) ? theme.fontFamily : "Lato Nerd Font"

    readonly property bool btAvailable: BluetoothService.available
    readonly property bool btEnabled: BluetoothService.enabled
    readonly property var deviceList: BluetoothService.devices
    property string expandedMac: ""
    property int selectedIndex: 0

    visible: false
    focusable: true
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-bluetooth-selector"
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    property bool closing: false

    function requestClose() {
        if (!root.visible || root.closing) return;
        root.closing = true;
        openAnim.stop();
        closeAnim.start();
    }

    ParallelAnimation {
        id: openAnim
        NumberAnimation { target: btMainRect; property: "opacity"; from: 0.0; to: 1.0; duration: 150; easing.type: Easing.OutCubic }
        NumberAnimation { target: btMainRect; property: "scale"; from: 0.96; to: 1.0; duration: 160; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: closeAnim
        NumberAnimation { target: btMainRect; property: "opacity"; to: 0.0; duration: 110; easing.type: Easing.InCubic }
        NumberAnimation { target: btMainRect; property: "scale"; to: 0.97; duration: 110; easing.type: Easing.InCubic }
        onFinished: {
            root.closing = false;
            root.visible = false;
        }
    }

    onVisibleChanged: {
        if (visible) {
            root.closing = false;
            selectedIndex = 0;
            expandedMac = "";
            BluetoothService.clearError();
            BluetoothService.fastPoll = true;
            BluetoothService.refresh();
            openAnim.start();
            Qt.callLater(() => deviceListView.forceActiveFocus());
        } else {
            expandedMac = "";
            BluetoothService.fastPoll = false;
            BluetoothService.clearError();
        }
    }

    onBtEnabledChanged: {
        if (!btEnabled) root.expandedMac = "";
    }

    // Undimmed transparent backdrop
    MouseArea {
        anchors.fill: parent
        onClicked: root.requestClose()
    }

    // Centered selection box (auto-sized to content, capped at 540px)
    Rectangle {
        id: btMainRect
        anchors.centerIn: parent
        width: 460
        readonly property real listContentH: (root.btAvailable && root.btEnabled)
            ? Math.max(88, Math.min(410, deviceListView.contentHeight))
            : 160
        height: Math.min(540, headerRow.implicitHeight + (errBanner.visible ? errBanner.implicitHeight + 12 : 0) + listContentH + footerBar.height + 44)
        Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        radius: 16
        color: root.theme.bgBase
        border.color: root.theme.bgBorder
        border.width: 1
        clip: true
        opacity: 0.0
        scale: 0.96

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Down) {
                event.accepted = true;
                root.selectedIndex = Math.min(root.selectedIndex + 1, deviceListView.count - 1);
                deviceListView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
            } else if (event.key === Qt.Key_Up) {
                event.accepted = true;
                root.selectedIndex = Math.max(root.selectedIndex - 1, 0);
                deviceListView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                event.accepted = true;
                if (root.selectedIndex >= 0 && root.selectedIndex < root.deviceList.length) {
                    const dev = root.deviceList[root.selectedIndex];
                    root.expandedMac = (root.expandedMac === dev.mac) ? "" : dev.mac;
                }
            } else if (event.key === Qt.Key_Escape) {
                event.accepted = true;
                root.requestClose();
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // Header with Title, Rescan, and Toggle Switch
            RowLayout {
                id: headerRow
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Bluetooth"
                    color: root.theme.textPrimary
                    font.pixelSize: Style.px(16)
                    font.family: root.font
                    font.bold: true
                    Layout.fillWidth: true
                }

                MiniIconButton {
                    visible: root.btAvailable && root.btEnabled
                    iconText: "󰑐"
                    opacity: BluetoothService.scanning ? 0.5 : 1.0
                    onClicked: BluetoothService.refresh()
                }

                SwitchToggle {
                    visible: root.btAvailable
                    checked: root.btEnabled
                    autoToggle: false
                    onToggled: (nextState) => BluetoothService.setEnabled(nextState)
                }
            }

            // Error banner
            Rectangle {
                id: errBanner
                visible: BluetoothService.lastError !== ""
                Layout.fillWidth: true
                implicitHeight: btErrText.implicitHeight + 14
                radius: 10
                color: Qt.rgba(root.theme.accentRed.r, root.theme.accentRed.g, root.theme.accentRed.b, 0.14)
                border.color: Qt.rgba(root.theme.accentRed.r, root.theme.accentRed.g, root.theme.accentRed.b, 0.35)
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 7
                    spacing: 8
                    Text {
                        id: btErrText
                        Layout.fillWidth: true
                        text: BluetoothService.lastError
                        color: root.theme.accentRed
                        font.pixelSize: Style.px(11)
                        font.family: root.font
                        wrapMode: Text.WordWrap
                    }
                    MiniIconButton {
                        iconText: "󰅖"
                        dangerHover: true
                        onClicked: BluetoothService.clearError()
                    }
                }
            }

            // Unavailable / Disabled state card (matches BluetoothSettings)
            Rectangle {
                visible: !root.btAvailable || !root.btEnabled
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 12
                color: root.theme.bgSurface
                border.color: root.theme.bgBorder
                border.width: 1

                Column {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "󰂲"
                        font.family: root.font
                        font.pixelSize: Style.px(30)
                        color: root.theme.textMuted
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: !root.btAvailable ? "No Bluetooth adapter found" : "Bluetooth is turned off"
                        font.family: root.font
                        font.pixelSize: Style.px(13)
                        font.bold: true
                        color: root.theme.textPrimary
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: !root.btAvailable
                            ? "Connect a Bluetooth adapter to pair devices"
                            : "Turn on Bluetooth above to view and connect devices"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textSecondary
                    }
                }
            }

            // Bluetooth Device List (uses shared BluetoothDeviceRow from Settings, no nested card box)
            ListView {
                id: deviceListView
                visible: root.btAvailable && root.btEnabled
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: root.deviceList
                clip: true
                spacing: 2
                focus: true

                add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 220; easing.type: Easing.OutCubic } }
                remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: 150 } }
                displaced: Transition { NumberAnimation { properties: "x,y"; duration: 220; easing.type: Easing.OutCubic } }

                delegate: Column {
                    id: devItemWrapper
                    required property var modelData
                    required property int index

                    width: deviceListView.width
                    spacing: 2

                    BluetoothDeviceRow {
                        width: parent.width
                        theme: root.theme
                        font: root.font
                        deviceData: devItemWrapper.modelData
                        isExpanded: root.expandedMac === devItemWrapper.modelData.mac
                        busy: BluetoothService.busyMac === devItemWrapper.modelData.mac

                        onExpandRequested: mac => {
                            root.selectedIndex = devItemWrapper.index;
                            root.expandedMac = mac;
                            deviceListView.forceActiveFocus();
                        }
                        onCollapseRequested: {
                            root.expandedMac = "";
                            deviceListView.forceActiveFocus();
                        }
                        onConnectRequested: mac => {
                            BluetoothService.connectDevice(mac);
                            deviceListView.forceActiveFocus();
                        }
                        onDisconnectRequested: mac => {
                            BluetoothService.disconnectDevice(mac);
                            deviceListView.forceActiveFocus();
                        }
                        onForgetRequested: mac => {
                            BluetoothService.forgetDevice(mac);
                            root.expandedMac = "";
                            deviceListView.forceActiveFocus();
                        }
                    }

                    Rectangle {
                        visible: devItemWrapper.index < deviceListView.count - 1
                        width: parent.width - 56
                        x: 44
                        height: 1
                        color: Qt.rgba(root.theme.textPrimary.r, root.theme.textPrimary.g, root.theme.textPrimary.b, 0.06)
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "Scanning for devices..."
                    color: root.theme.textMuted
                    font.pixelSize: Style.px(12)
                    font.family: root.font
                    visible: BluetoothService.scanning && root.deviceList.length === 0
                }

                Text {
                    anchors.centerIn: parent
                    text: "No Bluetooth devices found"
                    color: root.theme.textMuted
                    font.pixelSize: Style.px(12)
                    font.family: root.font
                    visible: !BluetoothService.scanning && root.deviceList.length === 0
                }
            }

            // Footer Hints
            Rectangle {
                id: footerBar
                Layout.fillWidth: true
                Layout.leftMargin: -16
                Layout.rightMargin: -16
                Layout.bottomMargin: -16
                height: 32
                color: root.theme.bgSurface

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 16

                    Row {
                        spacing: 4
                        Text { text: "↑↓"; color: root.theme.textMuted; font.pixelSize: 10; font.bold: true; font.family: root.font; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: "navigate"; color: root.theme.textMuted; font.pixelSize: 10; font.family: root.font; anchors.verticalCenter: parent.verticalCenter }
                    }

                    Row {
                        spacing: 4
                        Text { text: "⏎"; color: root.theme.textMuted; font.pixelSize: 10; font.bold: true; font.family: root.font; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: "select"; color: root.theme.textMuted; font.pixelSize: 10; font.family: root.font; anchors.verticalCenter: parent.verticalCenter }
                    }

                    Row {
                        spacing: 4
                        Text { text: "esc"; color: root.theme.textMuted; font.pixelSize: 10; font.bold: true; font.family: root.font; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: "close"; color: root.theme.textMuted; font.pixelSize: 10; font.family: root.font; anchors.verticalCenter: parent.verticalCenter }
                    }

                    Item { Layout.fillWidth: true }
                }
            }
        }
    }
}
