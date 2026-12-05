import QtQuick
import QtQuick.Layouts
import "../Common"

SettingsModal {
    id: accentModal
    required property var root
    modalWidth: 380

    property string pickedHex: "#7aa2f7"
    property bool applied: false

    function openPicker() {
        applied = false;
        const startHex = (root.theme && root.theme.customAccent !== "")
            ? String(root.theme.customAccent)
            : String(root.theme ? root.theme.accentPrimary : "#7aa2f7");
        pickedHex = startHex.substring(0, 7);
        colorWidget.setHex(pickedHex);
        open();
    }

    onClosed: {
        if (!applied && root.theme) {
            root.theme.previewAccent = "";
        }
    }

    Text {
        text: "Custom Accent Color"
        font.family: Style.font
        font.pixelSize: Style.px(16)
        font.bold: Style.boldHeadings
        color: Style.theme.textPrimary
        Layout.fillWidth: true
    }

    AppearanceColorPickerWidget {
        id: colorWidget
        onColorPicked: (hex) => {
            accentModal.pickedHex = hex;
            if (root.theme) root.theme.previewAccent = hex;
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        spacing: 8

        ActionButton {
            visible: root.theme && root.theme.customAccent !== ""
            label: "Reset"
            danger: true
            onClicked: {
                accentModal.applied = true;
                if (root.theme) {
                    root.theme.previewAccent = "";
                    root.theme.setAccent("");
                }
                accentModal.close();
            }
        }

        Item { Layout.fillWidth: true }

        ActionButton {
            label: "Cancel"
            onClicked: accentModal.close()
        }

        ActionButton {
            label: "Apply"
            primary: true
            onClicked: {
                accentModal.applied = true;
                if (root.theme) {
                    root.theme.previewAccent = "";
                    root.theme.addSavedAccent(accentModal.pickedHex);
                    root.theme.setAccent(accentModal.pickedHex);
                }
                accentModal.close();
            }
        }
    }
}
