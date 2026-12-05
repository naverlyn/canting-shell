import QtQuick
import QtQuick.Layouts
import "../Common"

ColumnLayout {
    id: picker
    Layout.fillWidth: true
    spacing: 10

    property real hue: 0.6
    property real sat: 0.65
    property real val: 0.95
    property string hexColor: "#7aa2f7"
    property bool _internalSync: false

    signal colorPicked(string hex)

    function _toHexByte(n) {
        const clamped = Math.max(0, Math.min(255, Math.round(n)));
        return (clamped < 16 ? "0" : "") + clamped.toString(16);
    }

    function hsvToHex(h, s, v) {
        const c = Qt.hsva(Math.max(0, Math.min(1, h)), Math.max(0, Math.min(1, s)), Math.max(0, Math.min(1, v)), 1.0);
        return "#" + _toHexByte(c.r * 255) + _toHexByte(c.g * 255) + _toHexByte(c.b * 255);
    }

    function setHex(hexStr) {
        if (!hexStr) return;
        const clean = String(hexStr).trim();
        if (!/^#[0-9a-fA-F]{6}$/.test(clean)) return;
        const c = Qt.color(clean);
        _internalSync = true;
        hue = c.hsvHue >= 0 ? c.hsvHue : 0;
        sat = c.hsvSaturation >= 0 ? c.hsvSaturation : 0;
        val = c.hsvValue >= 0 ? c.hsvValue : 0;
        hexColor = clean.toLowerCase();
        hexInput.text = hexColor;
        _internalSync = false;
    }

    function _emitFromHsv() {
        if (_internalSync) return;
        const h = hsvToHex(hue, sat, val);
        hexColor = h;
        if (!hexInput.activeFocus) hexInput.text = h;
        colorPicked(h);
    }

    // 2D Saturation / Value Pad
    Item {
        id: svPad
        Layout.fillWidth: true
        height: 140

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: Qt.hsva(picker.hue, 1.0, 1.0, 1.0)
            clip: true

            // White-to-transparent horizontal gradient (Saturation)
            Rectangle {
                anchors.fill: parent
                radius: 8
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#ffffffff" }
                    GradientStop { position: 1.0; color: "#00ffffff" }
                }
            }

            // Transparent-to-black vertical gradient (Value)
            Rectangle {
                anchors.fill: parent
                radius: 8
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: "#00000000" }
                    GradientStop { position: 1.0; color: "#ff000000" }
                }
            }

            // Border
            Rectangle {
                anchors.fill: parent
                radius: 8
                color: "transparent"
                border.width: 1
                border.color: Style.theme.bgBorder
            }

            // Selection handle
            Rectangle {
                width: 14
                height: 14
                radius: 7
                x: Math.max(0, Math.min(parent.width - width, picker.sat * parent.width - width / 2))
                y: Math.max(0, Math.min(parent.height - height, (1.0 - picker.val) * parent.height - height / 2))
                color: picker.hexColor
                border.width: 2
                border.color: "#ffffff"
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.CrossCursor
                function updateFromPos(mx, my) {
                    picker.sat = Math.max(0, Math.min(1, mx / width));
                    picker.val = Math.max(0, Math.min(1, 1.0 - (my / height)));
                    picker._emitFromHsv();
                }
                onPressed: (mouse) => updateFromPos(mouse.x, mouse.y)
                onPositionChanged: (mouse) => { if (pressed) updateFromPos(mouse.x, mouse.y); }
            }
        }
    }

    // Hue Rainbow Slider
    Item {
        id: hueBar
        Layout.fillWidth: true
        height: 16

        Rectangle {
            anchors.fill: parent
            radius: 8
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: "#ff0000" }
                GradientStop { position: 0.17; color: "#ffff00" }
                GradientStop { position: 0.33; color: "#00ff00" }
                GradientStop { position: 0.50; color: "#00ffff" }
                GradientStop { position: 0.67; color: "#0000ff" }
                GradientStop { position: 0.83; color: "#ff00ff" }
                GradientStop { position: 1.00; color: "#ff0000" }
            }
            border.width: 1
            border.color: Style.theme.bgBorder
        }

        Rectangle {
            width: 14
            height: 14
            radius: 7
            anchors.verticalCenter: parent.verticalCenter
            x: Math.max(1, Math.min(parent.width - width - 1, picker.hue * (parent.width - width)))
            color: Qt.hsva(picker.hue, 1.0, 1.0, 1.0)
            border.width: 2
            border.color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateHue(mx) {
                picker.hue = Math.max(0, Math.min(0.999, mx / width));
                picker._emitFromHsv();
            }
            onPressed: (mouse) => updateHue(mouse.x)
            onPositionChanged: (mouse) => { if (pressed) updateHue(mouse.x); }
        }
    }

    // Live Swatch + Hex Input Row
    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Rectangle {
            width: 32
            height: 32
            radius: 8
            color: picker.hexColor
            border.width: 1
            border.color: Style.theme.bgBorder
        }

        Rectangle {
            Layout.fillWidth: true
            height: 32
            radius: 8
            color: Style.theme.bgBase
            border.width: 1
            border.color: hexInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
            clip: true

            TextInput {
                id: hexInput
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                verticalAlignment: TextInput.AlignVCenter
                font.family: Style.font
                font.pixelSize: Style.px(12)
                color: Style.theme.textPrimary
                selectByMouse: true
                text: picker.hexColor
                onTextEdited: {
                    let t = text.trim();
                    if (t.length === 6 && /^[0-9a-fA-F]{6}$/.test(t)) t = "#" + t;
                    if (/^#[0-9a-fA-F]{6}$/.test(t)) {
                        const c = Qt.color(t);
                        picker._internalSync = true;
                        picker.hue = c.hsvHue >= 0 ? c.hsvHue : 0;
                        picker.sat = c.hsvSaturation >= 0 ? c.hsvSaturation : 0;
                        picker.val = c.hsvValue >= 0 ? c.hsvValue : 0;
                        picker.hexColor = t.toLowerCase();
                        picker._internalSync = false;
                        picker.colorPicked(picker.hexColor);
                    }
                }
            }
        }
    }
}
