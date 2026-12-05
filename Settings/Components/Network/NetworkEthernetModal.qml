import QtQuick
import QtQuick.Layouts
import "../Common"

SettingsModal {
    id: ethModal
    modalWidth: 460
    cardBorderColor: Style.theme.bgBorder

    property string deviceName: ""
    property string profileUuid: ""
    property string profileName: ""
    property bool deviceConnected: false
    property bool autoconnect: true
    property string ipv4Method: "auto"
    property string ipv4Address: ""
    property string ipv4Gateway: ""
    property string ipv4Dns: ""

    signal configSaved(var payload)

    function openForInterface(iface) {
        if (!iface) return;
        deviceName = iface.device || "";
        profileUuid = iface.profile_uuid || "";
        profileName = iface.profile_name || deviceName;
        deviceConnected = Boolean(iface.connected);
        autoconnect = iface.autoconnect !== undefined ? Boolean(iface.autoconnect) : true;
        ipv4Method = iface.ipv4_method === "manual" ? "manual" : "auto";
        ipv4Address = iface.ipv4_address || "";
        ipv4Gateway = iface.ipv4_gateway || "";
        ipv4Dns = iface.ipv4_dns || "";
        open();
    }

    Text {
        text: "Ethernet (" + ethModal.deviceName + ")"
        font.family: Style.font
        font.pixelSize: Style.px(16)
        font.bold: Style.boldHeadings
        color: Style.theme.textPrimary
        Layout.fillWidth: true
    }

    Text {
        text: ethModal.profileName + (ethModal.deviceConnected ? "" : " (unplugged)")
        font.family: Style.font
        font.pixelSize: Style.px(11)
        color: Style.theme.textSecondary
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }

    // Autoconnect row
    RowLayout {
        Layout.fillWidth: true
        spacing: 12

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                text: "Auto connect"
                font.family: Style.font
                font.pixelSize: Style.px(12)
                font.bold: Style.boldHeadings
                color: Style.theme.textPrimary
                Layout.fillWidth: true
            }

            Text {
                text: "Connect when cable is plugged in"
                font.family: Style.font
                font.pixelSize: Style.px(10)
                color: Style.theme.textMuted
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        SwitchToggle {
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            checked: ethModal.autoconnect
            onToggled: (nextState) => ethModal.autoconnect = nextState
        }
    }

    // IPv4 Method
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "IPv4 Method"
            font.family: Style.font
            font.pixelSize: Style.px(12)
            font.bold: Style.boldHeadings
            color: Style.theme.textPrimary
        }

        Rectangle {
            Layout.fillWidth: true
            height: 36
            radius: 9
            color: Style.theme.bgBase
            border.width: 1
            border.color: Style.theme.bgBorder
            clip: true

            // Sliding active pill indicator
            Rectangle {
                id: methodSlider
                y: 3
                height: parent.height - 6
                width: (parent.width - 6) / 2
                x: ethModal.ipv4Method === "manual" ? (3 + width) : 3
                radius: 7
                color: Style.withAlpha(Style.theme.accentPrimary, 0.18)
                border.width: 1
                border.color: Style.theme.accentPrimary

                Behavior on x { NumberAnimation { duration: Style.animNormal; easing.type: Easing.OutCubic } }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 3
                spacing: 0

                Repeater {
                    model: [
                        { id: "auto", label: "Automatic (DHCP)" },
                        { id: "manual", label: "Manual (Static)" }
                    ]

                    delegate: Item {
                        required property var modelData
                        readonly property bool selected: ethModal.ipv4Method === modelData.id
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            font.family: Style.font
                            font.pixelSize: Style.px(11)
                            font.bold: selected
                            color: selected ? Style.theme.accentPrimary : (mMouse.containsMouse ? Style.theme.textPrimary : Style.theme.textSecondary)

                            Behavior on color { ColorAnimation { duration: Style.animFast } }
                        }

                        MouseArea {
                            id: mMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ethModal.ipv4Method = modelData.id
                        }
                    }
                }
            }
        }
    }

    // Static IPv4 Address & Gateway (smoothly expands/collapses)
    AnimatedSection {
        expanded: ethModal.ipv4Method === "manual"

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    text: "IPv4 Address (CIDR)"
                    font.family: Style.font
                    font.pixelSize: Style.px(11)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    radius: 8
                    color: Style.theme.bgBase
                    border.width: 1
                    border.color: ipInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                    clip: true

                    Behavior on border.color { ColorAnimation { duration: Style.animFast } }

                    TextInput {
                        id: ipInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Style.font
                        font.pixelSize: Style.px(12)
                        color: Style.theme.textPrimary
                        selectByMouse: true
                        text: ethModal.ipv4Address
                        onTextEdited: ethModal.ipv4Address = text

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "192.168.1.50/24"
                            font.family: Style.font
                            font.pixelSize: Style.px(11)
                            color: Style.theme.textMuted
                            visible: ipInput.text === "" && !ipInput.activeFocus
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    text: "Gateway"
                    font.family: Style.font
                    font.pixelSize: Style.px(11)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    radius: 8
                    color: Style.theme.bgBase
                    border.width: 1
                    border.color: gwInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                    clip: true

                    Behavior on border.color { ColorAnimation { duration: Style.animFast } }

                    TextInput {
                        id: gwInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Style.font
                        font.pixelSize: Style.px(12)
                        color: Style.theme.textPrimary
                        selectByMouse: true
                        text: ethModal.ipv4Gateway
                        onTextEdited: ethModal.ipv4Gateway = text

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "192.168.1.1"
                            font.family: Style.font
                            font.pixelSize: Style.px(11)
                            color: Style.theme.textMuted
                            visible: gwInput.text === "" && !gwInput.activeFocus
                        }
                    }
                }
            }
        }
    }

    // DNS Servers + Presets
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "DNS Servers"
            font.family: Style.font
            font.pixelSize: Style.px(12)
            font.bold: Style.boldHeadings
            color: Style.theme.textPrimary
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: [
                    { label: "Automatic", value: "" },
                    { label: "Cloudflare", value: "1.1.1.1, 1.0.0.1" },
                    { label: "Google", value: "8.8.8.8, 8.8.4.4" },
                    { label: "Quad9", value: "9.9.9.9, 149.112.112.112" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool active: ethModal.ipv4Dns.trim() === modelData.value
                    Layout.fillWidth: true
                    height: 28
                    radius: 7
                    color: active
                        ? Style.withAlpha(Style.theme.accentPrimary, 0.16)
                        : (dMouse.containsMouse ? Style.theme.bgHover : Style.theme.bgBase)
                    border.width: 1
                    border.color: active ? Style.theme.accentPrimary : Style.theme.bgBorder

                    Behavior on color { ColorAnimation { duration: Style.animFast } }
                    Behavior on border.color { ColorAnimation { duration: Style.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        font.family: Style.font
                        font.pixelSize: Style.px(10)
                        font.bold: active
                        color: active ? Style.theme.accentPrimary : Style.theme.textPrimary

                        Behavior on color { ColorAnimation { duration: Style.animFast } }
                    }

                    MouseArea {
                        id: dMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ethModal.ipv4Dns = modelData.value
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 34
            radius: 8
            color: Style.theme.bgBase
            border.width: 1
            border.color: dnsInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
            clip: true

            TextInput {
                id: dnsInput
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                verticalAlignment: TextInput.AlignVCenter
                font.family: Style.font
                font.pixelSize: Style.px(12)
                color: Style.theme.textPrimary
                selectByMouse: true
                text: ethModal.ipv4Dns
                onTextEdited: ethModal.ipv4Dns = text

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    text: "Leave blank for Automatic DHCP DNS"
                    font.family: Style.font
                    font.pixelSize: Style.px(11)
                    color: Style.theme.textMuted
                    visible: dnsInput.text === "" && !dnsInput.activeFocus
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        spacing: 10

        Item { Layout.fillWidth: true }

        ActionButton {
            label: "Cancel"
            btnHeight: 32
            onClicked: ethModal.close()
        }

        ActionButton {
            label: "Save"
            primary: true
            btnHeight: 32
            btnEnabled: ethModal.ipv4Method !== "manual" || ethModal.ipv4Address.trim() !== ""
            onClicked: {
                ethModal.configSaved({
                    device: ethModal.deviceName,
                    profile_uuid: ethModal.profileUuid,
                    connected: ethModal.deviceConnected,
                    autoconnect: ethModal.autoconnect,
                    ipv4_method: ethModal.ipv4Method,
                    ipv4_address: ethModal.ipv4Address.trim(),
                    ipv4_gateway: ethModal.ipv4Gateway.trim(),
                    ipv4_dns: ethModal.ipv4Dns.trim()
                });
                ethModal.close();
            }
        }
    }
}
