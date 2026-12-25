import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import "../../../bar"
import "../../../MonitorManager"
import "../.."
import "../Common"
import ".."

ColumnLayout {
    required property var root
    id: self
    readonly property string targetTitle: {
        if (root.selectedColorTargetType === "bar") return "Bar Background";
        if (root.selectedColorTargetType === "panel") return "Entire " + BarConfig.getPanelTitle(root.selectedColorPanelIndex);
        return BarConfig.getWidgetMeta(root.selectedColorWidgetId).name;
    }
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 8
        Text {
            text: "2. Assign Color for: " + targetTitle
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            font.letterSpacing: Style.letterSpacing
            font.hintingPreference: Style.fontHintingEnum
            antialiasing: Style.fontAntialiasing
            renderType: Style.fontRenderTypeEnum
            color: root.theme.accentPrimary
            Layout.minimumWidth: implicitWidth
            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
        }
        Text {
            text: "Current: " + root.getSpecLabel(root.getActiveTargetSpec())
            font.family: Style.font
            font.pixelSize: Style.px(11)
            font.bold: true
            font.letterSpacing: Style.letterSpacing
            font.hintingPreference: Style.fontHintingEnum
            antialiasing: Style.fontAntialiasing
            renderType: Style.fontRenderTypeEnum
            color: root.resolveThemeSpec(root.getActiveTargetSpec(), root.theme.textSecondary)
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignRight
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: innerCol.implicitHeight + 12 * 2
        radius: 12
        color: Style.theme.bgSurface
        border.color: Style.theme.bgBorder
        border.width: 1

        ColumnLayout {
            id: innerCol
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 12
            }
            spacing: 14
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Active Theme Semantic Roles (" + ((root.theme && root.theme.currentName) ? root.theme.currentName : "Current Theme") + ")"
                    font.family: root.font
                    font.pixelSize: Style.px(11)
                    font.bold: true
                    color: root.theme.textSecondary
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: root.themeRoles
                        delegate: Rectangle {
                            id: semanticRoleBtn
                            required property var modelData
                            readonly property string activeSpec: root.getActiveTargetSpec()
                            readonly property bool isChosen: activeSpec === modelData.key
                            readonly property color roleCol: modelData.key === ""
                                ? root.theme.accentPrimary
                                : root.resolveThemeSpec(modelData.key, root.theme.accentPrimary)

                            implicitWidth: semanticRoleTxt.implicitWidth + 20
                            implicitHeight: 32
                            width: implicitWidth
                            height: implicitHeight
                            radius: 8
                            scale: sRoleMouse.pressed ? 0.95 : (sRoleHover.hovered ? 1.02 : 1.0)
                            color: isChosen
                                ? Style.withAlpha(roleCol, sRoleHover.hovered ? 0.24 : 0.16)
                                : (sRoleHover.hovered ? Style.withAlpha(root.theme.textPrimary, 0.14) : Style.withAlpha(root.theme.textPrimary, 0.08))
                            border.width: 0

                            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 140 } }

                            HoverHandler { id: sRoleHover }

                            Text {
                                id: semanticRoleTxt
                                anchors.centerIn: parent
                                text: semanticRoleBtn.modelData.label
                                font.family: root.font
                                font.pixelSize: Style.px(11)
                                font.bold: true
                                color: semanticRoleBtn.modelData.key === ""
                                    ? (semanticRoleBtn.isChosen ? root.theme.textPrimary : root.theme.textSecondary)
                                    : semanticRoleBtn.roleCol
                                Behavior on color { ColorAnimation { duration: 140 } }
                            }

                            MouseArea {
                                id: sRoleMouse
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.applyColorToActiveTarget(semanticRoleBtn.modelData.key)
                            }
                        }
                    }
                }
            }

            RowDivider {
                sideMargin: 0
                alpha: 1.0
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Text {
                        text: "All Palettes (" + root.filteredThemesList.length + " themes)"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        font.bold: true
                        color: root.theme.textSecondary
                    }

                    Item { Layout.fillWidth: true }

                    SettingsSearchField {
                        Layout.preferredWidth: 280
                        implicitHeight: 30
                        fontSize: Style.px(11)
                        theme: root.theme
                        font: root.font
                        placeholderText: "Search (e.g. Night, Mocha, Taiga)..."
                        text: root.themeSearchQuery
                        onTextEdited: (val) => root.themeSearchQuery = val
                    }
                }

                Flickable {
                    Layout.fillWidth: true
                    height: 280
                    contentHeight: themesGrid.implicitHeight + 8
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2
                            color: root.theme.bgBorder
                        }
                    }

                    GridLayout {
                        id: themesGrid
                        width: parent.width - 10
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 8

                        Repeater {
                            model: root.filteredThemesList
                            delegate: Rectangle {
                                id: themePaletteCard
                                required property var modelData
                                readonly property bool hasActiveSwatch: root.getActiveTargetSpec().startsWith("theme:" + modelData.name + ":")
                                Layout.fillWidth: true
                                height: 40
                                radius: 8
                                color: hasActiveSwatch
                                    ? Style.withAlpha(Style.theme.accentPrimary, themeCardHover.hovered ? 0.20 : 0.14)
                                    : Style.withAlpha(Style.theme.textPrimary, themeCardHover.hovered ? 0.14 : 0.08)
                                border.width: 0

                                Behavior on color { ColorAnimation { duration: 140 } }

                                HoverHandler { id: themeCardHover }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    spacing: 8

                                    ColumnLayout {
                                        spacing: 1
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignVCenter

                                        Text {
                                            text: themePaletteCard.modelData.name
                                            font.family: Style.font
                                            font.pixelSize: Style.px(11)
                                            font.bold: Style.boldHeadings
                                            font.letterSpacing: Style.letterSpacing
                                            font.hintingPreference: Style.fontHintingEnum
                                            antialiasing: Style.fontAntialiasing
                                            renderType: Style.fontRenderTypeEnum
                                            color: themePaletteCard.hasActiveSwatch ? root.theme.accentPrimary : root.theme.textPrimary
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                            Behavior on color { ColorAnimation { duration: 140 } }
                                        }

                                        Text {
                                            text: themePaletteCard.modelData.family || "Theme"
                                            font.family: Style.font
                                            font.pixelSize: Style.px(9)
                                            font.letterSpacing: Style.letterSpacing
                                            font.hintingPreference: Style.fontHintingEnum
                                            antialiasing: Style.fontAntialiasing
                                            renderType: Style.fontRenderTypeEnum
                                            color: root.theme.textMuted
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }

                                    RowLayout {
                                        spacing: 6
                                        Layout.alignment: Qt.AlignVCenter

                                        Repeater {
                                            model: root.themeAccentKeys
                                            delegate: Rectangle {
                                                id: swatchRect
                                                required property var modelData
                                                readonly property string fullSpec: "theme:" + themePaletteCard.modelData.name + ":" + modelData.key
                                                readonly property bool isChosen: root.getActiveTargetSpec() === fullSpec
                                                readonly property color swatchCol: themePaletteCard.modelData[modelData.key]
                                                    ? Qt.color(String(themePaletteCard.modelData[modelData.key]))
                                                    : root.theme.accentPrimary

                                                width: 16
                                                height: 16
                                                radius: width / 2
                                                scale: swatchMouse.pressed ? 0.90 : (swatchHover.hovered ? 1.18 : (isChosen ? 1.08 : 1.0))
                                                color: swatchCol
                                                border.color: isChosen ? root.theme.textPrimary : (swatchHover.hovered ? root.theme.textSecondary : root.theme.bgBorder)
                                                border.width: isChosen ? 2 : 1

                                                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                                                Behavior on border.color { ColorAnimation { duration: 120 } }

                                                HoverHandler { id: swatchHover }

                                                MouseArea {
                                                    id: swatchMouse
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: root.applyColorToActiveTarget(swatchRect.fullSpec)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
