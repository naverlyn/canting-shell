import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../Settings/Components"
import "../../Settings/Components/Common"

ColumnLayout {
    id: root

    required property var theme
    required property string font
    property string subView: "main" // "main" | "themes" | "wallpapers"
    property string themeSearchQuery: ""

    readonly property var filteredThemes: {
        const list = root.theme && root.theme.themes ? root.theme.themes : [];
        const q = root.themeSearchQuery.trim().toLowerCase();
        const out = [];
        for (let i = 0; i < list.length; i++) {
            const t = list[i];
            if (!t) continue;
            if (q === "" || String(t.name || "").toLowerCase().indexOf(q) !== -1) {
                out.push({ index: i, themeObj: t });
            }
        }
        return out;
    }

    spacing: 12

    // Main Step 2 view
    ColumnLayout {
        visible: root.subView === "main"
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Starter Palette"
                font.family: root.font
                font.pixelSize: 14
                font.bold: true
                color: root.theme.textPrimary
                Layout.fillWidth: true
            }

            ActionButton {
                iconText: root.theme.isDark ? "󰖔" : "󰖨"
                label: root.theme.isDark ? "Dark Mode" : "Light Mode"
                btnHeight: 32
                onClicked: root.theme.toggleDarkLight()
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 4
            rowSpacing: 10
            columnSpacing: 10

            Repeater {
                model: Math.min(8, root.theme.themes ? root.theme.themes.length : 0)
                delegate: SetupThemeCard {
                    required property int index
                    Layout.fillWidth: true
                    height: 64
                    theme: root.theme
                    font: root.font
                    themeObj: root.theme.themes[index]
                    isSelected: root.theme.currentIndex === index
                    onClicked: root.theme.setTheme(index)
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ActionButton {
                Layout.fillWidth: true
                label: "Browse 200+ Themes"
                btnHeight: 36
                onClicked: root.subView = "themes"
            }

            ActionButton {
                Layout.fillWidth: true
                label: "Open Wallpaper Picker"
                btnHeight: 36
                onClicked: root.subView = "wallpapers"
            }
        }

        Item { Layout.fillHeight: true }
    }

    // Inline All Themes browser
    ColumnLayout {
        visible: root.subView === "themes"
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 8
                color: root.theme.bgSurface
                border.color: themeSearchInput.activeFocus ? root.theme.accentPrimary : root.theme.bgBorder
                border.width: 1

                TextInput {
                    id: themeSearchInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: root.font
                    font.pixelSize: 12
                    color: root.theme.textPrimary
                    selectByMouse: true
                    text: root.themeSearchQuery
                    onTextChanged: root.themeSearchQuery = text

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Search themes..."
                        font.family: root.font
                        font.pixelSize: 12
                        color: root.theme.textMuted
                        visible: !themeSearchInput.text
                    }
                }
            }

            ActionButton {
                iconText: root.theme.isDark ? "󰖔" : "󰖨"
                label: root.theme.isDark ? "Dark" : "Light"
                btnHeight: 32
                onClicked: root.theme.toggleDarkLight()
            }
        }

        GridView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            cellWidth: Math.floor(width / 4)
            cellHeight: 74
            model: root.filteredThemes

            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: Item {
                required property var modelData
                width: GridView.view.cellWidth
                height: GridView.view.cellHeight

                SetupThemeCard {
                    anchors.fill: parent
                    anchors.margins: 4
                    theme: root.theme
                    font: root.font
                    themeObj: modelData.themeObj
                    isSelected: root.theme.currentIndex === modelData.index
                    onClicked: root.theme.setTheme(modelData.index)
                }
            }
        }
    }

    // Inline WallpaperSettings view
    Loader {
        visible: root.subView === "wallpapers"
        active: root.subView === "wallpapers"
        Layout.fillWidth: true
        Layout.fillHeight: true
        sourceComponent: Component {
            WallpaperSettings {
                theme: root.theme
            }
        }
    }
}
