import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../bar"
import ".."
import "../../ThemeSwitcher"
import "../../Settings/Components/Common"
import "../../Settings/Components/Wifi"

PanelWindow {
    id: root

    property var theme: Theme
    property string font: (theme && theme.fontFamily) ? theme.fontFamily : "Lato Nerd Font"

    property bool wifiEnabled: WifiService.wifiEnabled
    readonly property string currentSsid: WifiService.currentSsid
    readonly property var networkList: WifiService.networkList
    property string selectedSsid: ""
    property bool selectedSsidSecured: false

    // Track state and selection
    property string expandedSsid: ""
    property int selectedIndex: 0

    signal setWifiRequested(bool enabled)
    signal toggleWifiRequested()
    signal networkConnected(string ssid)
    signal networkDisconnected(string ssid)

    visible: false
    focusable: true
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-wifi-selector"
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
        NumberAnimation { target: wifiMainRect; property: "opacity"; from: 0.0; to: 1.0; duration: 150; easing.type: Easing.OutCubic }
        NumberAnimation { target: wifiMainRect; property: "scale"; from: 0.96; to: 1.0; duration: 160; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: closeAnim
        NumberAnimation { target: wifiMainRect; property: "opacity"; to: 0.0; duration: 110; easing.type: Easing.InCubic }
        NumberAnimation { target: wifiMainRect; property: "scale"; to: 0.97; duration: 110; easing.type: Easing.InCubic }
        onFinished: {
            root.closing = false;
            root.visible = false;
        }
    }

    // Reset state and grab keyboard focus when opened
    onVisibleChanged: {
        if (visible) {
            root.closing = false;
            selectedIndex = 0;
            expandedSsid = "";
            WifiService.clearError();
            WifiService.refreshStatus();
            scanWifi();
            openAnim.start();
            Qt.callLater(() => networkListView.forceActiveFocus());
        } else {
            expandedSsid = "";
            WifiService.clearError();
        }
    }

    onWifiEnabledChanged: {
        if (wifiEnabled) {
            if (root.visible) scanDelayTimer.restart();
        } else {
            root.expandedSsid = "";
        }
    }

    Timer {
        id: scanDelayTimer
        interval: 800
        repeat: false
        onTriggered: {
            if (root.visible && root.wifiEnabled) {
                WifiService.scan(false);
            }
        }
    }

    Timer {
        id: periodicScanTimer
        interval: 15000
        repeat: true
        running: root.visible && root.wifiEnabled
        onTriggered: WifiService.scan(false)
    }

    Connections {
        target: WifiService
        function onNetworkConnected(ssid) {
            root.networkConnected(ssid);
            if (root.visible) root.requestClose();
        }
        function onNetworkDisconnected(ssid) {
            root.networkDisconnected(ssid);
        }
    }

    function scanWifi() {
        if (root.wifiEnabled) {
            WifiService.scan(false);
        }
    }

    function connectToNetwork(password) {
        WifiService.connect(selectedSsid, selectedSsidSecured, password);
    }

    function disconnectFromNetwork(ssid) {
        root.selectedSsid = ssid || root.currentSsid;
        WifiService.disconnect(root.selectedSsid);
    }

    // Undimmed transparent backdrop
    MouseArea {
        anchors.fill: parent
        onClicked: root.requestClose()
    }

    // Centered selection box (auto-sized to content, capped at 540px)
    Rectangle {
        id: wifiMainRect
        anchors.centerIn: parent
        width: 460
        readonly property real listContentH: root.wifiEnabled
            ? Math.max(88, Math.min(410, networkListView.contentHeight))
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

        // Keyboard navigation
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Down) {
                event.accepted = true;
                root.selectedIndex = Math.min(root.selectedIndex + 1, networkListView.count - 1);
                networkListView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
            } else if (event.key === Qt.Key_Up) {
                event.accepted = true;
                root.selectedIndex = Math.max(root.selectedIndex - 1, 0);
                networkListView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                event.accepted = true;
                if (root.selectedIndex >= 0 && root.selectedIndex < root.networkList.length) {
                    const selectedNet = root.networkList[root.selectedIndex];
                
                    if (root.expandedSsid === selectedNet.ssid) {
                        root.expandedSsid = "";
                    } else {
                        root.expandedSsid = selectedNet.ssid;
                        root.selectedSsid = selectedNet.ssid;
                        root.selectedSsidSecured = Boolean(selectedNet.secured);
                    }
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
                    text: "Wi-Fi"
                    color: root.theme.textPrimary
                    font.pixelSize: Style.px(16)
                    font.family: root.font
                    font.bold: true
                    Layout.fillWidth: true
                }

                MiniIconButton {
                    visible: root.wifiEnabled
                    iconText: "󰑐"
                    opacity: WifiService.isScanning ? 0.5 : 1.0
                    onClicked: {
                        if (!WifiService.isScanning) WifiService.scan(true);
                    }
                }

                SwitchToggle {
                    checked: root.wifiEnabled
                    autoToggle: false
                    onToggled: (nextState) => root.setWifiRequested(nextState)
                }
            }

            // Error banner when connection fails
            Rectangle {
                id: errBanner
                visible: WifiService.lastError !== ""
                Layout.fillWidth: true
                implicitHeight: modalErrText.implicitHeight + 14
                radius: 10
                color: Qt.rgba(root.theme.accentRed.r, root.theme.accentRed.g, root.theme.accentRed.b, 0.14)
                border.color: Qt.rgba(root.theme.accentRed.r, root.theme.accentRed.g, root.theme.accentRed.b, 0.35)
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 7
                    spacing: 8
                    Text {
                        id: modalErrText
                        Layout.fillWidth: true
                        text: WifiService.lastError
                        color: root.theme.accentRed
                        font.pixelSize: Style.px(11)
                        font.family: root.font
                        wrapMode: Text.WordWrap
                    }
                    MiniIconButton {
                        iconText: "󰅖"
                        dangerHover: true
                        onClicked: WifiService.clearError()
                    }
                }
            }

            // Disabled state card (matches WifiSettings)
            Rectangle {
                visible: !root.wifiEnabled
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
                        text: "󰖪"
                        font.family: root.font
                        font.pixelSize: Style.px(30)
                        color: root.theme.textMuted
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Wi-Fi is turned off"
                        font.family: root.font
                        font.pixelSize: Style.px(13)
                        font.bold: true
                        color: root.theme.textPrimary
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Turn on Wi-Fi above to view available networks"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        color: root.theme.textSecondary
                    }
                }
            }

            // Wi-Fi Network List (uses shared WifiNetworkRow from Settings, no nested card box)
            ListView {
                id: networkListView
                visible: root.wifiEnabled
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: root.networkList
                clip: true
                spacing: 2
                focus: true

                add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 220; easing.type: Easing.OutCubic } }
                remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: 150 } }
                displaced: Transition { NumberAnimation { properties: "x,y"; duration: 220; easing.type: Easing.OutCubic } }

                delegate: Column {
                    id: netItemWrapper
                    required property var modelData
                    required property int index

                    width: networkListView.width
                    spacing: 2

                    readonly property bool isCurrent: modelData.ssid === root.currentSsid
                    readonly property bool isSaved: Boolean(WifiService.savedConnections[modelData.ssid])
                    readonly property bool isExpanded: root.expandedSsid === modelData.ssid

                    WifiNetworkRow {
                        width: parent.width
                        theme: root.theme
                        font: root.font
                        networkData: netItemWrapper.modelData
                        isCurrent: netItemWrapper.isCurrent
                        isSaved: netItemWrapper.isSaved
                        connectionDetails: netItemWrapper.isCurrent ? WifiService.connectionDetails : ({})
                        isExpanded: netItemWrapper.isExpanded
                        connecting: WifiService.isConnecting && WifiService.connectingSsid === netItemWrapper.modelData.ssid
                        disconnecting: netItemWrapper.isCurrent && WifiService.isDisconnecting

                        onToggleExpandRequested: (ssid, isCur, needsPwd) => {
                            root.selectedIndex = netItemWrapper.index;
                            root.expandedSsid = (root.expandedSsid === ssid) ? "" : ssid;
                            root.selectedSsid = ssid;
                            root.selectedSsidSecured = Boolean(netItemWrapper.modelData.secured);
                            networkListView.forceActiveFocus();
                        }
                        onConnectRequested: (ssid, password, hasSecurity) => {
                            root.selectedSsid = ssid;
                            root.selectedSsidSecured = hasSecurity;
                            root.connectToNetwork(password);
                            root.expandedSsid = "";
                            networkListView.forceActiveFocus();
                        }
                        onDisconnectRequested: ssid => {
                            root.disconnectFromNetwork(ssid);
                            root.expandedSsid = "";
                            networkListView.forceActiveFocus();
                        }
                        onForgetRequested: ssid => {
                            WifiService.forget(ssid);
                            root.expandedSsid = "";
                            networkListView.forceActiveFocus();
                        }
                        onCollapseRequested: {
                            root.expandedSsid = "";
                            networkListView.forceActiveFocus();
                        }
                    }

                    Rectangle {
                        visible: netItemWrapper.index < networkListView.count - 1
                        width: parent.width - 56
                        x: 44
                        height: 1
                        color: Qt.rgba(root.theme.textPrimary.r, root.theme.textPrimary.g, root.theme.textPrimary.b, 0.06)
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "Scanning for networks..."
                    color: root.theme.textMuted
                    font.pixelSize: Style.px(12)
                    font.family: root.font
                    visible: WifiService.isScanning && root.wifiEnabled && root.networkList.length === 0
                }

                Text {
                    anchors.centerIn: parent
                    text: "No networks found"
                    color: root.theme.textMuted
                    font.pixelSize: Style.px(12)
                    font.family: root.font
                    visible: !WifiService.isScanning && root.wifiEnabled && root.networkList.length === 0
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
