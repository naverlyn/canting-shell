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
    property alias panelRepeater: panelColumnsRepeater
    property int knownPanelCount: 0
    property alias poolCard: availPoolCard
    visible: root.currentSubTab === 0
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 8
        Text {
            text: {
        const cur = BarConfig.currentBar;
        const tgt = cur ? (cur.displayTarget || (cur.allMonitors ? "all" : "primary")) : "primary";
        if (tgt === "all") {
            const isSec = root.hasMultipleMonitors && BarConfig.activeEditingDisplay === "secondary";
            const mName = root.getMonitorNameForTarget(isSec ? "secondary" : "primary");
            return "Bar Layout & Building Blocks: " + (isSec ? "Secondary Bar" : "Primary Bar") + " (" + mName + (root.isSingleMonitor ? " · Single Monitor" : "") + ")";
        }
        const mName = root.getMonitorNameForTarget(tgt);
        return "Bar Layout & Building Blocks: " + root.cleanBarName(cur ? cur.name : "") + " (" + mName + (root.isSingleMonitor ? " · Single Monitor" : "") + ")";
    }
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
                visible: BarConfig.activeEditingDisplay !== "secondary" || (BarConfig.currentBar ? (BarConfig.currentBar.secondaryMode || "custom") : BarConfig.secondaryMode) === "custom"
                Layout.fillWidth: true
                implicitHeight: 44
                radius: 9
                color: root.theme.bgBase
                border.color: root.theme.bgBorder
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10

                    Text {
                        text: "Bar Panels:"
                        font.family: root.font
                        font.pixelSize: Style.px(12)
                        font.bold: true
                        color: root.theme.textPrimary
                    }

                    RowLayout {
                        spacing: 8

                        Repeater {
                            model: [2, 3, 4, 5]
                            delegate: Rectangle {
                                id: pCountBtn
                                required property int modelData
                                readonly property bool isCurrent: BarConfig.panels.length === modelData
                                implicitWidth: pCountTxt.implicitWidth + 16
                                implicitHeight: 30
                                width: implicitWidth
                                height: implicitHeight
                                color: "transparent"
                                border.width: 0
                                scale: pCountMouse.pressed ? 0.94 : (pCountHover.hovered ? 1.04 : 1.0)
                                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                                HoverHandler { id: pCountHover }

                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    height: 2
                                    radius: 1
                                    width: pCountBtn.isCurrent ? parent.width - 6 : (pCountHover.hovered ? parent.width * 0.5 : 0)
                                    opacity: pCountBtn.isCurrent ? 1.0 : (pCountHover.hovered ? 0.5 : 0.0)
                                    color: pCountBtn.isCurrent ? root.theme.accentPrimary : root.theme.textSecondary

                                    Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                                    Behavior on opacity { NumberAnimation { duration: 140 } }
                                    Behavior on color { ColorAnimation { duration: 140 } }
                                }

                                Text {
                                    id: pCountTxt
                                    anchors.centerIn: parent
                                    text: pCountBtn.modelData + " Panels"
                                    font.family: root.font
                                    font.pixelSize: Style.px(11)
                                    font.bold: pCountBtn.isCurrent
                                    color: pCountBtn.isCurrent
                                        ? root.theme.accentPrimary
                                        : (pCountHover.hovered ? root.theme.textPrimary : root.theme.textSecondary)
                                    Behavior on color { ColorAnimation { duration: 140 } }
                                }

                                MouseArea {
                                    id: pCountMouse
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: BarConfig.setPanelCount(pCountBtn.modelData)
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    ActionButton {
                        label: "Add Blank Panel"
                        btnEnabled: BarConfig.panels.length < 6
                        btnHeight: 28
                        onClicked: BarConfig.addBlankPanel()
                    }
                }
            }

            GridLayout {
                id: blockBuilderLayout
                visible: BarConfig.activeEditingDisplay !== "secondary" || (BarConfig.currentBar ? (BarConfig.currentBar.secondaryMode || "custom") : BarConfig.secondaryMode) === "custom"
                columns: BarConfig.panels.length > 3 ? 2 : Math.max(1, BarConfig.panels.length)
                columnSpacing: 12
                rowSpacing: 12
                Layout.fillWidth: true

                Repeater {
                    id: panelColumnsRepeater
                    model: BarConfig.panels
                    delegate: Rectangle {
                        id: panelColumnCard
                        required property var modelData
                        required property int index
                        property alias blocksRepeater: panelBlocksRepeater
                        readonly property var currentPanelItems: (BarConfig.panels && BarConfig.panels[panelColumnCard.index]) ? BarConfig.panels[panelColumnCard.index] : (panelColumnCard.modelData || [])
                        readonly property bool isMaxedOut: panelColumnCard.currentPanelItems.length >= (BarConfig.maxPanelWidgets || 10)
                        readonly property bool isIncomingBlocked: isMaxedOut && root.isDraggingBlock && root.dragSourcePanelIndex !== panelColumnCard.index
                        readonly property bool isPanelDropTarget: root.isDraggingBlock && root.dragHoverPanelIndex === panelColumnCard.index

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        implicitHeight: Math.max(320, panelColContent.implicitHeight + 20)
                        radius: 10
                        color: isPanelDropTarget
                            ? (isIncomingBlocked ? root.withAlpha(root.theme.accentRed, 0.08) : root.withAlpha(root.theme.accentPrimary, 0.08))
                            : root.theme.bgBase
                        border.color: isPanelDropTarget
                            ? (isIncomingBlocked ? root.theme.accentRed : root.theme.accentPrimary)
                            : (isMaxedOut ? root.withAlpha(root.theme.accentRed, 0.35) : root.theme.bgBorder)
                        border.width: isPanelDropTarget ? 1.5 : 1

                        Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }

                        // Slide-in for newly added panels only (not for rebuilds caused by edits/drags)
                        transform: Translate { id: panelSlide; x: 0 }
                        ParallelAnimation {
                            id: panelEnterAnim
                            NumberAnimation { target: panelColumnCard; property: "opacity"; from: 0.0; to: 1.0; duration: 260; easing.type: Easing.OutCubic }
                            NumberAnimation { target: panelSlide; property: "x"; from: 48; to: 0; duration: 320; easing.type: Easing.OutCubic }
                        }
                        Component.onCompleted: {
                            if (panelColumnCard.index >= self.knownPanelCount && self.knownPanelCount > 0)
                                panelEnterAnim.start();
                            Qt.callLater(() => { self.knownPanelCount = BarConfig.panels.length; });
                        }

                        ColumnLayout {
                            id: panelColContent
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                                margins: 10
                            }
                            spacing: 8

                            Rectangle {
                                Layout.fillWidth: true
                                height: 30
                                radius: 7
                                color: root.theme.bgSelected

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 4
                                    spacing: 6

                                    Text {
                                        text: BarConfig.getPanelTitle(panelColumnCard.index)
                                        font.family: root.font
                                        font.pixelSize: Style.px(11)
                                        font.bold: true
                                        color: panelColumnCard.isMaxedOut ? root.theme.accentRed : root.theme.accentPrimary
                                    }

                                    Rectangle {
                                        implicitWidth: pCountBadgeTxt.implicitWidth + 10
                                        implicitHeight: 18
                                        radius: 9
                                        color: panelColumnCard.isMaxedOut
                                            ? root.withAlpha(root.theme.accentRed, 0.18)
                                            : root.withAlpha(root.theme.textMuted, 0.12)
                                        border.color: panelColumnCard.isMaxedOut ? root.theme.accentRed : "transparent"
                                        border.width: 1

                                        Text {
                                            id: pCountBadgeTxt
                                            anchors.centerIn: parent
                                            text: panelColumnCard.isMaxedOut
                                                ? ("MAX (" + (BarConfig.maxPanelWidgets || 12) + "/" + (BarConfig.maxPanelWidgets || 12) + ")")
                                                : ("(" + panelColumnCard.currentPanelItems.length + "/" + (BarConfig.maxPanelWidgets || 12) + ")")
                                            font.family: root.font
                                            font.pixelSize: Style.px(10)
                                            font.bold: panelColumnCard.isMaxedOut
                                            color: panelColumnCard.isMaxedOut ? root.theme.accentRed : root.theme.textMuted
                                        }
                                    }

                                    Item { Layout.fillWidth: true }

                                    MiniIconButton {
                                        visible: !panelColumnCard.isMaxedOut && BarConfig.unassignedWidgets.length > 0
                                        iconText: "󰐕"
                                        onClicked: {
                                            if (BarConfig.unassignedWidgets.length > 0) {
                                                const wid = BarConfig.unassignedWidgets[0].id;
                                                if (BarConfig.addWidgetToPanel(wid, panelColumnCard.index)) {
                                                    self.root.showToast("Added " + BarConfig.getWidgetMeta(wid).name + " to " + BarConfig.getPanelTitle(panelColumnCard.index));
                                                }
                                            }
                                        }
                                    }

                                    MiniIconButton {
                                        visible: BarConfig.panels.length > 1
                                        iconText: "󰅖"
                                        dangerHover: true
                                        onClicked: BarConfig.removePanelAt(panelColumnCard.index)
                                    }
                                }
                            }

                            Repeater {
                                id: panelBlocksRepeater
                                model: panelColumnCard.currentPanelItems
                                delegate: BlockCard {
                                    root: self.root
                                    required property string modelData
                                    required property int index
                                    widgetId: modelData
                                    panelIdx: panelColumnCard.index
                                    itemIndex: index
                                    panelTotalItems: panelColumnCard.currentPanelItems.length
                                }
                            }

                            Rectangle {
                                visible: panelColumnCard.currentPanelItems.length === 0
                                Layout.fillWidth: true
                                implicitHeight: 70
                                radius: 8
                                color: panelColumnCard.isPanelDropTarget
                                    ? root.withAlpha(root.theme.accentPrimary, 0.14)
                                    : (blankHover.hovered && BarConfig.unassignedWidgets.length > 0
                                        ? root.withAlpha(root.theme.bgSelected, 0.7)
                                        : "transparent")
                                border.color: panelColumnCard.isPanelDropTarget
                                    ? root.theme.accentPrimary
                                    : (blankHover.hovered && BarConfig.unassignedWidgets.length > 0 ? root.theme.accentPrimary : root.theme.bgBorder)
                                border.width: panelColumnCard.isPanelDropTarget ? 1.5 : 1

                                Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }

                                HoverHandler { id: blankHover }

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: panelColumnCard.isPanelDropTarget
                                            ? "Drop here to place in " + BarConfig.getPanelTitle(panelColumnCard.index)
                                            : ("Blank Panel (" + BarConfig.getPanelTitle(panelColumnCard.index) + ")")
                                        font.family: root.font
                                        font.pixelSize: Style.px(11)
                                        font.bold: true
                                        color: panelColumnCard.isPanelDropTarget ? root.theme.accentPrimary : root.theme.textMuted
                                        horizontalAlignment: Text.AlignHCenter
                                    }

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        visible: !panelColumnCard.isPanelDropTarget
                                        text: BarConfig.unassignedWidgets.length > 0
                                            ? "Drag block here, or click to add"
                                            : "Drag any building block here"
                                        font.family: root.font
                                        font.pixelSize: Style.px(10)
                                        color: blankHover.hovered && BarConfig.unassignedWidgets.length > 0 ? root.theme.accentPrimary : root.theme.textMuted
                                        horizontalAlignment: Text.AlignHCenter
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: !root.isDraggingBlock && BarConfig.unassignedWidgets.length > 0
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: {
                                        if (BarConfig.unassignedWidgets.length > 0) {
                                            const wid = BarConfig.unassignedWidgets[0].id;
                                            if (BarConfig.addWidgetToPanel(wid, panelColumnCard.index)) {
                                                self.root.showToast("Added " + BarConfig.getWidgetMeta(wid).name + " to " + BarConfig.getPanelTitle(panelColumnCard.index));
                                            }
                                        }
                                    }
                                }
                            }

                            Item {
                                visible: panelColumnCard.currentPanelItems.length > 0 && root.isDraggingBlock && root.dragHoverPanelIndex === panelColumnCard.index && (root.dragHoverItemIndex >= panelColumnCard.currentPanelItems.length || panelColumnCard.isIncomingBlocked)
                                Layout.fillWidth: true
                                implicitHeight: 36

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    radius: 7
                                    color: panelColumnCard.isIncomingBlocked
                                        ? root.withAlpha(root.theme.accentRed, 0.14)
                                        : root.withAlpha(root.theme.accentPrimary, 0.12)
                                    border.color: panelColumnCard.isIncomingBlocked ? root.theme.accentRed : root.theme.accentPrimary
                                    border.width: 1.5

                                    RowLayout {
                                        anchors.centerIn: parent
                                        spacing: 6

                                        Text {
                                            text: panelColumnCard.isIncomingBlocked ? "󰀪" : "󰐕"
                                            font.family: root.font
                                            font.pixelSize: Style.px(11)
                                            color: panelColumnCard.isIncomingBlocked ? root.theme.accentRed : root.theme.accentPrimary
                                        }

                                        Text {
                                            text: panelColumnCard.isIncomingBlocked
                                                ? "Already maxed out, please move somewhere else"
                                                : ("Append to " + BarConfig.getPanelTitle(panelColumnCard.index))
                                            font.family: root.font
                                            font.pixelSize: Style.px(10)
                                            font.bold: true
                                            color: panelColumnCard.isIncomingBlocked ? root.theme.accentRed : root.theme.accentPrimary
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Blank Bar Mode Graphic Preview Card
            Rectangle {
                visible: BarConfig.activeEditingDisplay === "secondary" && (BarConfig.currentBar ? (BarConfig.currentBar.secondaryMode || "custom") : BarConfig.secondaryMode) === "blank"
                Layout.fillWidth: true
                implicitHeight: 200
                radius: 10
                color: root.theme.bgBase
                border.color: root.theme.bgBorder
                border.width: 1

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        text: "󰌨"
                        font.family: root.font
                        font.pixelSize: Style.px(36)
                        color: root.theme.accentPrimary
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "Clean Blank Bar Active on Secondary Display"
                        font.family: root.font
                        font.pixelSize: Style.px(14)
                        font.bold: true
                        color: root.theme.textPrimary
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "An empty status bar frame matching your bar's height, opacity, and corners is displayed on your secondary monitor.\nThis maintains window docking margins and desktop balance with zero widget overhead."
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        horizontalAlignment: Text.AlignHCenter
                        color: root.theme.textSecondary
                        Layout.alignment: Qt.AlignHCenter
                    }

                    ActionButton {
                        Layout.alignment: Qt.AlignHCenter
                        label: "Switch to Custom Layout"
                        btnHeight: 32
                        onClicked: BarConfig.updateBarProp("secondaryMode", "custom")
                    }
                }
            }

            // Mirror Primary Graphic Preview Card
            Rectangle {
                visible: BarConfig.activeEditingDisplay === "secondary" && (BarConfig.currentBar ? (BarConfig.currentBar.secondaryMode || "custom") : BarConfig.secondaryMode) === "mirror"
                Layout.fillWidth: true
                implicitHeight: 200
                radius: 10
                color: root.theme.bgBase
                border.color: root.theme.bgBorder
                border.width: 1

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        text: "󰍹"
                        font.family: root.font
                        font.pixelSize: Style.px(36)
                        color: root.theme.accentPrimary
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "Mirroring Primary Display Layout"
                        font.family: root.font
                        font.pixelSize: Style.px(14)
                        font.bold: true
                        color: root.theme.textPrimary
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "Your secondary monitor duplicates the exact panel layout and widgets configured on the Primary Display bar in real time."
                        font.family: root.font
                        font.pixelSize: Style.px(11)
                        horizontalAlignment: Text.AlignHCenter
                        color: root.theme.textSecondary
                        Layout.alignment: Qt.AlignHCenter
                    }

                    ActionButton {
                        Layout.alignment: Qt.AlignHCenter
                        label: "Customize Secondary Layout Independently"
                        btnHeight: 32
                        onClicked: BarConfig.updateBarProp("secondaryMode", "custom")
                    }
                }
            }

            Rectangle {
                id: availPoolCard
                visible: BarConfig.activeEditingDisplay !== "secondary" || (BarConfig.currentBar ? (BarConfig.currentBar.secondaryMode || "custom") : BarConfig.secondaryMode) === "custom"
                readonly property bool isPoolDropTarget: root.isDraggingBlock && root.dragHoverPanelIndex === -2 && root.dragSourcePanelIndex >= 0
                property string selectedCategory: "all"
                onSelectedCategoryChanged: poolSwitchAnim.restart()
                readonly property var poolCategories: [
                    { id: "all",      label: "All" },
                    { id: "layout",   label: "Layout" },
                    { id: "hardware", label: "Hardware" },
                    { id: "controls", label: "Controls" },
                    { id: "media",    label: "Info & Media" },
                    { id: "actions",  label: "Actions" }
                ]
                readonly property var filteredUnassignedWidgets: {
                    const list = BarConfig.unassignedWidgets || [];
                    if (selectedCategory === "all") return list;
                    return list.filter(w => w && w.category === selectedCategory);
                }
                function categoryCount(catId) {
                    const list = BarConfig.unassignedWidgets || [];
                    if (catId === "all") return list.length;
                    let c = 0;
                    for (let i = 0; i < list.length; i++) {
                        if (list[i] && list[i].category === catId) c++;
                    }
                    return c;
                }
                Layout.fillWidth: true
                implicitHeight: availPoolCol.implicitHeight + 20
                Behavior on implicitHeight { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                radius: 10
                color: isPoolDropTarget
                    ? root.withAlpha(root.theme.accentRed, 0.12)
                    : root.theme.bgBase
                border.color: isPoolDropTarget
                    ? root.theme.accentRed
                    : root.theme.bgBorder
                border.width: isPoolDropTarget ? 1.5 : 1

                Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }

                ColumnLayout {
                    id: availPoolCol
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 10
                    }
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Available Building Blocks"
                            font.family: root.font
                            font.pixelSize: Style.px(11)
                            font.bold: true
                            color: availPoolCard.isPoolDropTarget ? root.theme.accentRed : root.theme.accentPrimary
                        }

                        Text {
                            text: "(" + availPoolCard.filteredUnassignedWidgets.length + " available)"
                            font.family: root.font
                            font.pixelSize: Style.px(11)
                            color: root.theme.textMuted
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: availPoolCard.isPoolDropTarget
                                ? "Release here to remove from bar"
                                : (BarConfig.unassignedWidgets.length > 0
                                    ? "Drag block into any panel above"
                                    : "All building blocks are placed on panels (drag here or click ✕ to remove)")
                            font.family: root.font
                            font.pixelSize: Style.px(10)
                            font.bold: availPoolCard.isPoolDropTarget
                            color: availPoolCard.isPoolDropTarget ? root.theme.accentRed : root.theme.textMuted
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: availPoolCard.poolCategories
                            delegate: Rectangle {
                                id: catTab
                                required property var modelData
                                readonly property bool isSel: availPoolCard.selectedCategory === modelData.id
                                readonly property int cnt: availPoolCard.categoryCount(modelData.id)

                                implicitWidth: catTabRow.implicitWidth + 14
                                implicitHeight: 24
                                radius: 6
                                color: isSel
                                    ? root.withAlpha(root.theme.accentPrimary, 0.16)
                                    : (catTabHov.hovered ? root.theme.bgHover : "transparent")
                                border.color: isSel ? root.withAlpha(root.theme.accentPrimary, 0.45) : "transparent"
                                border.width: 1
                                Behavior on color { ColorAnimation { duration: 130 } }
                                Behavior on border.color { ColorAnimation { duration: 130 } }

                                HoverHandler { id: catTabHov }

                                Row {
                                    id: catTabRow
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: catTab.modelData.label
                                        font.family: root.font
                                        font.pixelSize: Style.px(10)
                                        font.bold: catTab.isSel
                                        color: catTab.isSel
                                            ? root.theme.accentPrimary
                                            : (catTabHov.hovered ? root.theme.textPrimary : root.theme.textSecondary)
                                        Behavior on color { ColorAnimation { duration: 130 } }
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: String(catTab.cnt)
                                        font.family: root.font
                                        font.pixelSize: Style.px(9)
                                        color: catTab.isSel ? root.theme.accentPrimary : root.theme.textMuted
                                        opacity: 0.85
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: availPoolCard.selectedCategory = catTab.modelData.id
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }
                    }

                    ParallelAnimation {
                        id: poolSwitchAnim
                        NumberAnimation { target: poolBlocksContainer; property: "opacity"; from: 0.0; to: 1.0; duration: 180; easing.type: Easing.OutCubic }
                        NumberAnimation { target: poolBlocksSlide; property: "y"; from: 6; to: 0; duration: 200; easing.type: Easing.OutCubic }
                    }

                    ColumnLayout {
                        id: poolBlocksContainer
                        Layout.fillWidth: true
                        spacing: 0
                        transform: Translate { id: poolBlocksSlide; y: 0 }

                        Text {
                            visible: availPoolCard.filteredUnassignedWidgets.length === 0 && availPoolCard.selectedCategory !== "all"
                            text: "All blocks in this category are already placed on panels."
                            font.family: root.font
                            font.pixelSize: Style.px(10)
                            color: root.theme.textMuted
                            Layout.topMargin: 2
                            Layout.bottomMargin: 2
                        }

                        Flow {
                            visible: availPoolCard.filteredUnassignedWidgets.length > 0
                            Layout.fillWidth: true
                            spacing: 6

                            Repeater {
                                model: availPoolCard.filteredUnassignedWidgets
                            delegate: Rectangle {
                                id: poolCard
                                required property var modelData
                                readonly property color blockAccent: root.resolveThemeSpec(root.getBlockColorSpec(poolCard.modelData.id), root.theme.accentPrimary)
                                readonly property bool isBeingDragged: root.isDraggingBlock && root.draggedWidgetId === poolCard.modelData.id

                                implicitWidth: poolRow.implicitWidth + 16
                                implicitHeight: 30
                                width: implicitWidth
                                height: implicitHeight
                                radius: 8
                                scale: isBeingDragged ? 0.94 : (poolHover.hovered ? 1.02 : 1.0)
                                opacity: isBeingDragged ? 0.35 : 1.0
                                color: poolHover.hovered ? root.theme.bgHover : root.theme.bgSurface
                                border.color: poolHover.hovered ? poolCard.blockAccent : root.theme.bgBorder
                                border.width: 1

                                Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                                HoverHandler { id: poolHover }

                                Row {
                                    id: poolRow
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        width: 16
                                        anchors.verticalCenter: parent.verticalCenter
                                        horizontalAlignment: Text.AlignHCenter
                                        text: poolCard.modelData.icon
                                        font.family: root.font
                                        font.pixelSize: Style.px(13)
                                        color: poolCard.blockAccent
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: poolCard.modelData.name
                                        font.family: root.font
                                        font.pixelSize: Style.px(11)
                                        font.bold: true
                                        color: root.theme.textPrimary
                                    }
                                }

                                BlockDragArea {
                                    id: poolDragArea
                                    root: self.root
                                    anchors.fill: parent
                                    widgetId: poolCard.modelData.id
                                    panelIdx: -1
                                    itemIdx: -1
                                    onClickedWithoutDrag: {
                                        const wid = poolCard.modelData.id;
                                        const wname = poolCard.modelData.name || wid;
                                        if (BarConfig.addWidgetToPanel(wid, 0)) {
                                            const targetPanel = BarConfig.isMultiInstanceWidget(wid) ? 0 : BarConfig.getWidgetPanelIndex(wid);
                                            const targetTitle = targetPanel >= 0 ? BarConfig.getPanelTitle(targetPanel) : "Panel";
                                            poolDragArea.root.showToast("Added " + wname + " to " + targetTitle);
                                        } else {
                                            poolDragArea.root.showToast("Already maxed out, please move somewhere else", true);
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
