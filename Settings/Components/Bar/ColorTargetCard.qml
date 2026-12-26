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
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 8
        Text {
            text: "1. Select Building Block or Panel to Color"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            font.letterSpacing: Style.letterSpacing
            font.hintingPreference: Style.fontHintingEnum
            antialiasing: Style.fontAntialiasing
            renderType: Style.fontRenderTypeEnum
            color: Style.theme.textSecondary
            Layout.minimumWidth: implicitWidth
            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
        }
        Item { Layout.fillWidth: true }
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
            spacing: 12
            Rectangle {
                Layout.fillWidth: true
                height: 44
                radius: 9
                color: root.theme.bgBase
                border.color: root.theme.bgBorder
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8

                    Text {
                        text: "Targets:"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        font.bold: true
                        color: root.theme.textSecondary
                    }

                    Rectangle {
                        id: barTargetBtn
                        readonly property bool isTarget: root.selectedColorTargetType === "bar"
                        readonly property string barSpec: BarConfig.currentBar
                            ? (root.isEditingSecondaryBar() && BarConfig.currentBar.secondaryBarColor !== undefined
                                ? String(BarConfig.currentBar.secondaryBarColor)
                                : (BarConfig.currentBar.barColor || ""))
                            : (BarConfig.barColor || "")
                        readonly property color barCol: root.resolveThemeSpec(barSpec, root.theme.bgBase)

                        implicitWidth: barTargetRow.implicitWidth + 20
                        implicitHeight: 28
                        width: implicitWidth
                        height: implicitHeight
                        radius: 8
                        scale: barTargetMouse.pressed ? 0.95 : (barTargetHover.hovered ? 1.02 : 1.0)
                        color: isTarget
                            ? Style.withAlpha(root.theme.accentPrimary, barTargetMouse.pressed ? 0.30 : (barTargetHover.hovered ? 0.24 : 0.16))
                            : Style.withAlpha(Style.theme.textPrimary, barTargetMouse.pressed ? 0.20 : (barTargetHover.hovered ? 0.14 : 0.08))
                        border.width: 0

                        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 140 } }

                        HoverHandler { id: barTargetHover }

                        RowLayout {
                            id: barTargetRow
                            anchors.centerIn: parent
                            spacing: 6

                            Rectangle {
                                width: 10
                                height: 10
                                radius: 2
                                color: barTargetBtn.barCol
                                border.color: root.theme.bgBorder
                                border.width: 1
                            }

                            Text {
                                text: "Bar Background"
                                font.family: Style.font
                                font.pixelSize: Style.px(11)
                                font.bold: Style.boldHeadings
                                font.letterSpacing: Style.letterSpacing
                                font.hintingPreference: Style.fontHintingEnum
                                antialiasing: Style.fontAntialiasing
                                renderType: Style.fontRenderTypeEnum
                                color: barTargetBtn.isTarget || barTargetHover.hovered ? root.theme.accentPrimary : root.theme.textPrimary
                                Behavior on color { ColorAnimation { duration: 140 } }
                            }
                        }

                        MouseArea {
                            id: barTargetMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.selectedColorTargetType = "bar";
                            }
                        }
                    }

                    Rectangle {
                        width: 1
                        height: 18
                        color: root.theme.bgBorder
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Text {
                        text: "Panels:"
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        font.bold: true
                        color: root.theme.textSecondary
                    }

                    Repeater {
                        model: BarConfig.panels
                        delegate: Rectangle {
                            id: panelTargetBtn
                            required property var modelData
                            required property int index
                            readonly property bool isTarget: root.selectedColorTargetType === "panel" && root.selectedColorPanelIndex === index
                            readonly property string pSpec: root.getPanelColorSpec(index)
                            readonly property color pCol: root.resolveThemeSpec(pSpec, root.theme.accentPrimary)

                            implicitWidth: panelTargetTxt.implicitWidth + 20
                            implicitHeight: 28
                            width: implicitWidth
                            height: implicitHeight
                            radius: 8
                            scale: panelTargetMouse.pressed ? 0.95 : (pTargetHover.hovered ? 1.02 : 1.0)
                            color: isTarget
                                ? Style.withAlpha(pCol, panelTargetMouse.pressed ? 0.30 : (pTargetHover.hovered ? 0.24 : 0.16))
                                : Style.withAlpha(Style.theme.textPrimary, panelTargetMouse.pressed ? 0.20 : (pTargetHover.hovered ? 0.14 : 0.08))
                            border.width: 0

                            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 140 } }

                            HoverHandler { id: pTargetHover }

                            Text {
                                id: panelTargetTxt
                                anchors.centerIn: parent
                                text: BarConfig.getPanelTitle(panelTargetBtn.index)
                                font.family: Style.font
                                font.pixelSize: Style.px(11)
                                font.bold: Style.boldHeadings
                                font.letterSpacing: Style.letterSpacing
                                font.hintingPreference: Style.fontHintingEnum
                                antialiasing: Style.fontAntialiasing
                                renderType: Style.fontRenderTypeEnum
                                color: panelTargetBtn.isTarget || pTargetHover.hovered ? panelTargetBtn.pCol : root.theme.textPrimary
                                Behavior on color { ColorAnimation { duration: 140 } }
                            }

                            MouseArea {
                                id: panelTargetMouse
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.selectedColorTargetType = "panel";
                                    root.selectedColorPanelIndex = panelTargetBtn.index;
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    ActionButton {
                        label: "Reset Block Colors"
                        danger: true
                        btnHeight: 28
                        onClicked: root.clearAllBlockColorsForCurrentBar()
                    }
                }
            }

            GridLayout {
                columns: 3
                columnSpacing: 10
                rowSpacing: 10
                Layout.fillWidth: true

                Repeater {
                    model: {
                        void BarConfig.panelsRevision;
                        void BarConfig.selectedBarIndex;
                        void BarConfig.activeEditingDisplay;
                        const pList = BarConfig.panels || [];
                        const assigned = {};
                        for (let p = 0; p < pList.length; p++) {
                            const arr = pList[p] || [];
                            for (let j = 0; j < arr.length; j++) {
                                assigned[arr[j]] = true;
                            }
                        }
                        return (BarConfig.widgetDefinitions || []).filter(w => !BarConfig.isMultiInstanceWidget(w.id) && Boolean(assigned[w.id]));
                    }
                    delegate: Rectangle {
                        id: colorBlockCard
                        required property var modelData
                        readonly property bool isSelectedTarget: root.selectedColorTargetType === "block" && root.selectedColorWidgetId === modelData.id
                        readonly property string spec: root.getBlockColorSpec(modelData.id)
                        readonly property bool hasCustom: spec !== ""
                        readonly property color resolvedCol: root.resolveThemeSpec(spec, root.theme.accentPrimary)
                        readonly property string panelBadge: root.getWidgetPanelBadge(modelData.id)

                        Layout.fillWidth: true
                        implicitHeight: 44
                        height: 44
                        radius: 8
                        scale: cbMouse.pressed ? 0.97 : (cbHover.hovered ? 1.015 : 1.0)
                        color: isSelectedTarget
                            ? Style.withAlpha(resolvedCol, cbMouse.pressed ? 0.30 : (cbHover.hovered ? 0.24 : 0.16))
                            : Style.withAlpha(Style.theme.textPrimary, cbMouse.pressed ? 0.20 : (cbHover.hovered ? 0.14 : 0.08))
                        border.width: 0

                        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 140 } }

                        HoverHandler { id: cbHover }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 8

                            Text {
                                text: colorBlockCard.modelData.icon
                                font.family: Style.font
                                font.pixelSize: Style.px(14)
                                color: colorBlockCard.resolvedCol
                                horizontalAlignment: Text.AlignHCenter
                                Layout.preferredWidth: 18
                                Layout.alignment: Qt.AlignVCenter
                            }

                            ColumnLayout {
                                spacing: 1
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter

                                Text {
                                    text: colorBlockCard.modelData.name
                                    font.family: Style.font
                                    font.pixelSize: Style.px(11)
                                    font.bold: Style.boldHeadings
                                    font.letterSpacing: Style.letterSpacing
                                    font.hintingPreference: Style.fontHintingEnum
                                    antialiasing: Style.fontAntialiasing
                                    renderType: Style.fontRenderTypeEnum
                                    color: colorBlockCard.isSelectedTarget ? colorBlockCard.resolvedCol : root.theme.textPrimary
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                    Behavior on color { ColorAnimation { duration: 140 } }
                                }

                                Text {
                                    text: colorBlockCard.panelBadge + " · " + root.getSpecLabel(colorBlockCard.spec)
                                    font.family: Style.font
                                    font.pixelSize: Style.px(9)
                                    font.letterSpacing: Style.letterSpacing
                                    font.hintingPreference: Style.fontHintingEnum
                                    antialiasing: Style.fontAntialiasing
                                    renderType: Style.fontRenderTypeEnum
                                    color: colorBlockCard.hasCustom || colorBlockCard.isSelectedTarget ? colorBlockCard.resolvedCol : root.theme.textMuted
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                    Behavior on color { ColorAnimation { duration: 140 } }
                                }
                            }
                        }

                        MouseArea {
                            id: cbMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.selectedColorTargetType = "block";
                                root.selectedColorWidgetId = colorBlockCard.modelData.id;
                            }
                        }
                    }
                }
            }
        }
    }
}
