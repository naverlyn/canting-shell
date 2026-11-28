import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../../bar"
import "../../MonitorManager"
import "./Common"
import "./Bar"
import "./Bar/BarColorSpecUtils.js" as BarColorSpecUtils
import "../../utils/ColorUtils.js" as ColorUtils

Item {
    id: root
    readonly property var settingsRoot: root
    property var theme
    property string font: "Lato Nerd Font"
    property bool showHeaderActions: true

    property int currentSubTab: 0
    onCurrentSubTabChanged: {
        if (root.isDraggingBlock) {
            root.isDraggingBlock = false;
            root.dragHoverPanelIndex = -1;
            root.dragHoverItemIndex = -1;
        }
    }
    property string selectedColorTargetType: "bar"
    property string selectedColorWidgetId: "launcher"
    property int selectedColorPanelIndex: 0
    property string themeSearchQuery: ""
    property string optionSearchQuery: ""

    function matchesOptionFilter(keywords) {
        const q = optionSearchQuery.toLowerCase().trim();
        return q === "" || keywords.toLowerCase().indexOf(q) !== -1;
    }

    property bool isDraggingBlock: false
    property string draggedWidgetId: ""
    property int dragSourcePanelIndex: -1
    property int dragSourceItemIndex: -1
    property real dragMouseX: 0
    property real dragMouseY: 0
    property int dragHoverPanelIndex: -1
    property int dragHoverItemIndex: -1

    property bool confirmReset: false

    Timer {
        id: resetConfirmTimer
        interval: 3500
        repeat: false
        onTriggered: root.confirmReset = false
    }

    function showToast(msg, isWarn) {
        Style.notify(msg, isWarn);
    }

    Connections {
        target: BarConfig
        function onConfigWarning(msg) {
            root.showToast(msg, true);
        }
        function onPanelsUpdated() {
            void BarConfig.panelsRevision;
        }
    }

    property int _monitorRevision: 0
    property alias subTabContentAnimation: subTabContentAnim
    property alias generalTab: barState

    // Reactive current-bar state shared across all sub-tabs without keeping hidden sub-tab UI mounted
    QtObject {
        id: barState
        readonly property string curPos: BarConfig.currentBar ? BarConfig.currentBar.position : BarConfig.position
        readonly property bool curIsVert: (curPos === "left" || curPos === "right")
        readonly property int curHeight: BarConfig.currentBar ? Number(BarConfig.currentBar.barHeight) : BarConfig.barHeight
        readonly property string curDisplayTarget: BarConfig.currentBar ? (BarConfig.currentBar.displayTarget || (BarConfig.currentBar.allMonitors ? "all" : "primary")) : BarConfig.displayTarget
        readonly property bool isEditingSecondary: root.hasMultipleMonitors && curDisplayTarget === "all" && BarConfig.activeEditingDisplay === "secondary"
        readonly property bool curFloating: BarConfig.currentBar
            ? (isEditingSecondary && BarConfig.currentBar.secondaryFloating !== undefined
                ? Boolean(BarConfig.currentBar.secondaryFloating)
                : Boolean(BarConfig.currentBar.floating))
            : BarConfig.floating
        readonly property bool curDashed: BarConfig.currentBar
            ? (isEditingSecondary && BarConfig.currentBar.secondaryDashed !== undefined
                ? Boolean(BarConfig.currentBar.secondaryDashed)
                : Boolean(BarConfig.currentBar.dashed))
            : BarConfig.dashed
        readonly property bool curDynamicIsland: BarConfig.currentBar
            ? (isEditingSecondary && BarConfig.currentBar.secondaryDynamicIsland !== undefined
                ? Boolean(BarConfig.currentBar.secondaryDynamicIsland)
                : Boolean(BarConfig.currentBar.dynamicIsland))
            : BarConfig.dynamicIsland
        readonly property real curOpacity: BarConfig.currentBar ? Number(BarConfig.currentBar.barOpacity) : BarConfig.barOpacity
        readonly property int curPillRadius: BarConfig.currentBar ? (BarConfig.currentBar.pillRadius !== undefined ? Number(BarConfig.currentBar.pillRadius) : 10) : BarConfig.pillRadius
        readonly property real curPillOpacity: BarConfig.currentBar ? (BarConfig.currentBar.pillOpacity !== undefined ? Number(BarConfig.currentBar.pillOpacity) : 1.0) : BarConfig.pillOpacity
        readonly property bool curHidePill: BarConfig.currentBar ? Boolean(BarConfig.currentBar.hidePill) : BarConfig.hidePill
        readonly property bool curScaleWidgets: BarConfig.currentBar ? (BarConfig.currentBar.scaleWidgets !== undefined ? Boolean(BarConfig.currentBar.scaleWidgets) : Boolean(BarConfig.scaleWidgets)) : Boolean(BarConfig.scaleWidgets)
        readonly property string curActiveStyle: BarConfig.currentBar ? (BarConfig.currentBar.activeStyle || BarConfig.activeStyle || "pill") : (BarConfig.activeStyle || "pill")
        readonly property string curBarColor: BarConfig.currentBar
            ? (isEditingSecondary && BarConfig.currentBar.secondaryBarColor !== undefined
                ? String(BarConfig.currentBar.secondaryBarColor)
                : (BarConfig.currentBar.barColor || ""))
            : (BarConfig.barColor || "")
        readonly property bool curAllMonitors: BarConfig.currentBar ? Boolean(BarConfig.currentBar.allMonitors) : BarConfig.allMonitors
        readonly property string curSecondaryMode: BarConfig.currentBar ? (BarConfig.currentBar.secondaryMode || "custom") : BarConfig.secondaryMode
        readonly property bool curBlankOnSecondary: BarConfig.currentBar ? (BarConfig.currentBar.blankOnSecondary !== undefined ? Boolean(BarConfig.currentBar.blankOnSecondary) : false) : BarConfig.blankOnSecondary
        readonly property bool curEnabled: BarConfig.currentBar ? (BarConfig.currentBar.enabled !== false) : BarConfig.barVisible
    }

    Component.onCompleted: {
        if (typeof MonitorService !== "undefined") {
            MonitorService.refresh();
        }
        if (root.isSingleMonitor && BarConfig.activeEditingDisplay === "secondary") {
            BarConfig.activeEditingDisplay = "primary";
        }
    }

    Connections {
        target: (typeof MonitorService !== "undefined") ? MonitorService : null
        function onMonitorsLoaded() {
            root._monitorRevision++;
            if (root.isSingleMonitor && BarConfig.activeEditingDisplay === "secondary") {
                BarConfig.activeEditingDisplay = "primary";
            }
        }
    }

    readonly property var themeRoles: [
        { key: "",              label: "Auto (Default)" },
        { key: "accentPrimary", label: "Primary" },
        { key: "accentCyan",    label: "Cyan" },
        { key: "accentGreen",   label: "Green" },
        { key: "accentOrange",  label: "Orange" },
        { key: "accentRed",     label: "Red" },
        { key: "textPrimary",   label: "Text" },
        { key: "textSecondary", label: "Subtext" },
        { key: "textMuted",     label: "Muted" }
    ]

    readonly property var themeAccentKeys: [
        { key: "accentPrimary", label: "Primary" },
        { key: "accentCyan",    label: "Cyan" },
        { key: "accentGreen",   label: "Green" },
        { key: "accentOrange",  label: "Orange" },
        { key: "accentRed",     label: "Red" },
        { key: "textPrimary",   label: "Text" }
    ]

    readonly property var filteredThemesList: {
        const all = (root.theme && root.theme.themes) ? root.theme.themes : [];
        const q = root.themeSearchQuery.toLowerCase().trim();
        let res = [];
        for (let i = 0; i < all.length; i++) {
            const t = all[i];
            if (!t || !t.name) continue;
            if (q === ""
                || String(t.name).toLowerCase().indexOf(q) !== -1
                || (t.family && String(t.family).toLowerCase().indexOf(q) !== -1)) {
                res.push(t);
            }
        }
        return res;
    }

    function cleanBarName(raw, fallback) {
        const s = String(raw || fallback || "Primary Bar")
            .replace(/[\uE000-\uF8FF]/g, "")
            .replace(/\s*\((Top|Bottom|Left|Right)\)$/i, "")
            .replace(/\s*\([^)]+\)$/i, "")
            .trim();
        return s || (fallback || "Primary Bar");
    }

    readonly property var activeScreensList: {
        void root._monitorRevision;
        if (Quickshell.screens) void Quickshell.screens.length;
        if (typeof MonitorService !== "undefined" && MonitorService.monitors) void MonitorService.monitors.length;

        const qscreens = Quickshell.screens || [];
        const validQS = [];
        for (let i = 0; i < qscreens.length; i++) {
            const s = qscreens[i];
            if (s && s.name) {
                validQS.push({
                    name: String(s.name),
                    model: String(s.model || s.description || "").trim(),
                    width: s.width || 0,
                    height: s.height || 0,
                    x: s.x || 0,
                    y: s.y || 0
                });
            }
        }
        if (validQS.length > 0) {
            validQS.sort((a, b) => ((a.x === 0 && a.y === 0) ? 0 : 1) - ((b.x === 0 && b.y === 0) ? 0 : 1));
            return validQS;
        }

        if (typeof MonitorService !== "undefined" && MonitorService.monitors && MonitorService.monitors.length > 0) {
            const activeMS = MonitorService.monitors.filter(m => !m.disabled);
            if (activeMS.length > 0) {
                const mapped = activeMS.map((m, idx) => ({
                    name: String(m.name || ("Display " + (idx + 1))),
                    model: String(m.description || m.model || "").trim(),
                    width: m.width || 0,
                    height: m.height || 0,
                    x: m.x || 0,
                    y: m.y || 0
                }));
                mapped.sort((a, b) => ((a.x === 0 && a.y === 0) ? 0 : 1) - ((b.x === 0 && b.y === 0) ? 0 : 1));
                return mapped;
            }
        }

        return [{ name: "HDMI-A-1", model: "", width: 1920, height: 1080 }];
    }

    readonly property int monitorCount: root.activeScreensList.length
    readonly property bool hasMultipleMonitors: root.monitorCount >= 2
    readonly property bool isSingleMonitor: root.monitorCount <= 1

    function getMonitorNameForTarget(target) {
        const screens = root.activeScreensList;
        if (target === "primary") {
            return (screens.length > 0 && screens[0] && screens[0].name) ? screens[0].name : "HDMI-A-1";
        }
        if (target === "secondary") {
            return (screens.length > 1 && screens[1] && screens[1].name) ? screens[1].name : "";
        }
        for (let i = 0; i < screens.length; i++) {
            if (screens[i] && screens[i].name === target) return screens[i].name;
        }
        return target || (screens.length > 0 ? screens[0].name : "Display");
    }

    readonly property string activeMonitorsSummary: root.activeScreensList.map(s => s.name || "Display").join(", ")

    property bool addBarModalVisible: false
    property string addBarChosenTarget: "primary"
    property string addBarChosenPosition: "bottom"

    readonly property var addBarTargetOptions: {
        const screens = root.activeScreensList;
        const primMon = root.getMonitorNameForTarget("primary");
        const secMon = root.getMonitorNameForTarget("secondary");

        const opts = [{
            id: "primary",
            title: "Primary Display (" + primMon + ")",
            desc: root.hasMultipleMonitors
                ? "Show this bar only on your main screen"
                : "Show this bar on your active display (" + primMon + ")"
        }];

        if (root.hasMultipleMonitors && secMon) {
            opts.push({
                id: "secondary",
                title: "Secondary Display (" + secMon + ")",
                desc: "Show this bar only on your secondary screen"
            });
            opts.push({
                id: "all",
                title: "All Displays",
                desc: "Show synchronized bar across all screens (" + root.activeMonitorsSummary + ")"
            });
        } else {
            opts.push({
                id: "all",
                title: "All Displays (Single Screen)",
                desc: "Show on current display (" + primMon + ")"
            });
        }

        for (let i = 2; i < screens.length; i++) {
            const sName = screens[i] ? screens[i].name : ("Display " + (i + 1));
            opts.push({
                id: sName,
                title: "Display " + (i + 1) + " (" + sName + ")",
                desc: "Show this bar only on " + sName
            });
        }
        return opts;
    }

    function openAddBarConfirm() {
        if (BarConfig.bars && BarConfig.bars.length >= 4) {
            root.showToast("Maximum of 4 bars reached", true);
            return;
        }
        const usedPos = (BarConfig.bars || []).map(b => b.position);
        const order = ["bottom", "left", "right", "top"];
        let defaultPos = "bottom";
        for (let i = 0; i < order.length; i++) {
            if (usedPos.indexOf(order[i]) === -1) {
                defaultPos = order[i];
                break;
            }
        }
        root.addBarChosenPosition = defaultPos;
        root.addBarChosenTarget = (root.hasMultipleMonitors && root.selectedMonitorFilter === "secondary") ? "secondary" : "primary";
        root.addBarModalVisible = true;
    }

    function confirmAddBar() {
        if (BarConfig.bars && BarConfig.bars.length >= 4) {
            root.showToast("Maximum of 4 bars reached", true);
            root.addBarModalVisible = false;
            return;
        }
        BarConfig.addBar(root.addBarChosenPosition, root.addBarChosenTarget);
        root.addBarModalVisible = false;
        const targetLabel = (root.addBarChosenTarget === "all")
            ? "All Displays"
            : root.getMonitorNameForTarget(root.addBarChosenTarget);
        const posLabel = root.addBarChosenPosition.charAt(0).toUpperCase() + root.addBarChosenPosition.slice(1);
        root.showToast("Added Bar " + BarConfig.bars.length + " on " + targetLabel + " (" + posLabel + ")", false);
    }

    property string selectedMonitorFilter: "primary"

    onHasMultipleMonitorsChanged: {
        if (!hasMultipleMonitors) {
            selectedMonitorFilter = "primary";
            BarConfig.activeEditingDisplay = "primary";
        }
    }

    function selectMonitorFilter(target) {
        root.selectedMonitorFilter = target;
        if (target === "secondary" || target === "primary") {
            BarConfig.activeEditingDisplay = target;
            const matching = root.allDesktopBarTabs.filter(t => t.monitorTarget === target);
            if (matching.length > 0 && !matching.some(t => t.barIndex === BarConfig.selectedBarIndex)) {
                BarConfig.selectedBarIndex = matching[0].barIndex;
            }
        }
        subTabContentAnim.restart();
    }

    readonly property var allDesktopBarTabs: {
        void BarConfig.bars;
        void BarConfig.selectedBarIndex;
        void BarConfig.position;
        void BarConfig.secondaryPosition;
        void BarConfig.displayTarget;
        void BarConfig.panelsRevision;
        void root.activeScreensList;

        const primMon = root.getMonitorNameForTarget("primary");
        const secMon = root.getMonitorNameForTarget("secondary");
        const list = [];
        const rawBars = BarConfig.bars || [];
        for (let i = 0; i < rawBars.length; ++i) {
            const bar = rawBars[i];
            if (!bar) continue;
            const dispTarget = bar.displayTarget || (bar.allMonitors ? "all" : "primary");
            const primPos = bar.position || "top";
            const secPos = (dispTarget === "all") ? (bar.secondaryPosition || bar.position || "top") : (bar.position || "bottom");
            const baseName = root.cleanBarName(bar.name, i === 0 ? "Primary Bar" : ("Bar " + (i + 1)));

            if (dispTarget === "all") {
                list.push({
                    barIndex: i, display: "primary",
                    name: (rawBars.length === 1 && i === 0) ? "Primary Bar" : baseName,
                    pos: primPos, posLabel: primPos.charAt(0).toUpperCase() + primPos.slice(1),
                    monitor: primMon, monitorRole: root.hasMultipleMonitors ? "Primary" : "Single",
                    monitorTarget: "primary", enabled: bar.enabled !== false, isSecondary: false, rawBar: bar
                });
                if (root.hasMultipleMonitors && secMon) {
                    list.push({
                        barIndex: i, display: "secondary",
                        name: (rawBars.length === 1 && i === 0) ? "Secondary Bar" : baseName,
                        pos: secPos, posLabel: secPos.charAt(0).toUpperCase() + secPos.slice(1),
                        monitor: secMon, monitorRole: "Secondary",
                        monitorTarget: "secondary", enabled: bar.enabled !== false, isSecondary: true, rawBar: bar
                    });
                }
            } else if (dispTarget === "secondary") {
                const targetMon = secMon || (root.hasMultipleMonitors ? "Secondary" : primMon);
                list.push({
                    barIndex: i, display: root.hasMultipleMonitors ? "secondary" : "primary",
                    name: baseName, pos: secPos, posLabel: secPos.charAt(0).toUpperCase() + secPos.slice(1),
                    monitor: targetMon, monitorRole: root.hasMultipleMonitors ? "Secondary" : "Single",
                    monitorTarget: "secondary", enabled: bar.enabled !== false, isSecondary: root.hasMultipleMonitors, rawBar: bar
                });
            } else {
                const targetMon = (dispTarget === "primary") ? primMon : root.getMonitorNameForTarget(dispTarget);
                list.push({
                    barIndex: i, display: "primary",
                    name: baseName, pos: primPos, posLabel: primPos.charAt(0).toUpperCase() + primPos.slice(1),
                    monitor: targetMon, monitorRole: root.hasMultipleMonitors ? "Primary" : "Single",
                    monitorTarget: "primary", enabled: bar.enabled !== false, isSecondary: false, rawBar: bar
                });
            }
        }
        return list;
    }

    readonly property var desktopBarTabs: {
        const all = root.allDesktopBarTabs;
        if (!root.hasMultipleMonitors || root.selectedMonitorFilter === "all") return all;
        return all.filter(t => t.monitorTarget === root.selectedMonitorFilter);
    }

    function currentBarId() {
        return (BarConfig.currentBar && BarConfig.currentBar.id) ? String(BarConfig.currentBar.id) : "bar_1";
    }

    function withAlpha(col, alpha) {
        return ColorUtils.withAlpha(col, alpha);
    }

    readonly property int _colorRevision: {
        if (root.theme) {
            void root.theme.currentName;
            void root.theme.customAccent;
            void root.theme.previewAccent;
            void root.theme.wallpaperMode;
            void root.theme.accentPrimary;
            void root.theme.accentCyan;
            void root.theme.accentGreen;
            void root.theme.accentOrange;
            void root.theme.accentRed;
            void root.theme.textPrimary;
            void root.theme.textSecondary;
            void root.theme.textMuted;
            void root.theme.bgBase;
            void root.theme.themes;
        }
        void BarConfig.selectedBarIndex;
        void BarConfig.removedWidgets;
        return 0;
    }

    function getBlockColorSpec(widgetId) {
        void root._colorRevision;
        return BarColorSpecUtils.getBlockColorSpec(currentBarId(), widgetId, BarConfig.removedWidgets);
    }

    function setBlockColorSpec(widgetId, spec) {
        if (!widgetId) return;
        BarConfig.removedWidgets = BarColorSpecUtils.buildUpdatedWidgetColorSpec(currentBarId(), widgetId, spec, BarConfig.removedWidgets);
        BarConfig.saveConfig();
    }

    function setPanelBlocksColorSpec(panelIndex, spec) {
        const pList = BarConfig.panels || [];
        if (panelIndex < 0 || panelIndex >= pList.length) return;
        const widgets = pList[panelIndex] || [];
        if (widgets.length === 0) return;
        BarConfig.removedWidgets = BarColorSpecUtils.buildUpdatedPanelColorSpecs(currentBarId(), widgets, spec, BarConfig.removedWidgets);
        BarConfig.saveConfig();
    }

    function getPanelColorSpec(panelIndex) {
        void root._colorRevision;
        const pList = BarConfig.panels || [];
        if (panelIndex < 0 || panelIndex >= pList.length) return "";
        return BarColorSpecUtils.getPanelUniformColorSpec(currentBarId(), pList[panelIndex] || [], BarConfig.removedWidgets);
    }

    function clearAllBlockColorsForCurrentBar() {
        const prefix = "@color:" + currentBarId() + ":";
        BarConfig.removedWidgets = (BarConfig.removedWidgets || []).filter(item => String(item).indexOf(prefix) !== 0);
        BarConfig.saveConfig();
    }

    function isEditingSecondaryBar() {
        return barState.isEditingSecondary;
    }

    function getActiveTargetSpec() {
        if (root.selectedColorTargetType === "bar") return barState.curBarColor;
        return root.selectedColorTargetType === "panel"
            ? root.getPanelColorSpec(root.selectedColorPanelIndex)
            : root.getBlockColorSpec(root.selectedColorWidgetId);
    }

    function applyColorToActiveTarget(spec) {
        if (root.selectedColorTargetType === "bar") {
            BarConfig.updateBarProp(root.isEditingSecondaryBar() ? "secondaryBarColor" : "barColor", spec);
        } else if (root.selectedColorTargetType === "panel") {
            root.setPanelBlocksColorSpec(root.selectedColorPanelIndex, spec);
        } else {
            root.setBlockColorSpec(root.selectedColorWidgetId, spec);
        }
    }

    function resolveThemeSpec(spec, fallbackColor) {
        void root._colorRevision;
        const fb = fallbackColor !== undefined ? fallbackColor : root.theme.accentPrimary;
        return ColorUtils.resolveThemeSpec(root.theme, spec, fb);
    }

    function getSpecLabel(spec) {
        return BarColorSpecUtils.getSpecLabel(spec, root.themeRoles);
    }

    function getWidgetPanelBadge(widgetId) {
        const pList = BarConfig.panels || [];
        for (let p = 0; p < pList.length; p++) {
            if ((pList[p] || []).indexOf(widgetId) !== -1) return "P" + (p + 1);
        }
        return "Unused";
    }

    function startBlockDrag(widgetId, srcPanelIdx, srcItemIdx, rootX, rootY) {
        root.draggedWidgetId = widgetId;
        root.dragSourcePanelIndex = srcPanelIdx;
        root.dragSourceItemIndex = srcItemIdx;
        root.dragMouseX = rootX;
        root.dragMouseY = rootY;
        root.dragHoverPanelIndex = srcPanelIdx;
        root.dragHoverItemIndex = srcItemIdx;
        root.isDraggingBlock = true;
        updateBlockDragHover(rootX, rootY);
    }

    function updateBlockDragHover(rootX, rootY) {
        root.dragMouseX = rootX;
        root.dragMouseY = rootY;
        if (!root.isDraggingBlock) return;

        for (let p = 0; p < layoutCard.panelRepeater.count; p++) {
            const panelCard = layoutCard.panelRepeater.itemAt(p);
            if (!panelCard) continue;
            const pt = panelCard.mapFromItem(root, rootX, rootY);
            if (pt.x >= -8 && pt.x <= panelCard.width + 8 && pt.y >= -8 && pt.y <= panelCard.height + 8) {
                root.dragHoverPanelIndex = p;
                const blocksRep = panelCard.blocksRepeater;
                if (!blocksRep || blocksRep.count === 0) {
                    root.dragHoverItemIndex = 0;
                    return;
                }
                let foundIdx = blocksRep.count;
                for (let i = 0; i < blocksRep.count; i++) {
                    const cItem = blocksRep.itemAt(i);
                    if (!cItem) continue;
                    const cPt = cItem.mapFromItem(root, rootX, rootY);
                    if (cPt.y <= cItem.height * 0.5) {
                        foundIdx = i;
                        break;
                    }
                }
                root.dragHoverItemIndex = foundIdx;
                return;
            }
        }

        if (layoutCard.poolCard && root.dragSourcePanelIndex >= 0) {
            const poolPt = layoutCard.poolCard.mapFromItem(root, rootX, rootY);
            if (poolPt.x >= -8 && poolPt.x <= layoutCard.poolCard.width + 8 && poolPt.y >= -8 && poolPt.y <= layoutCard.poolCard.height + 8) {
                root.dragHoverPanelIndex = -2;
                root.dragHoverItemIndex = -1;
                return;
            }
        }

        root.dragHoverPanelIndex = -1;
        root.dragHoverItemIndex = -1;
    }

    function finishBlockDrag() {
        if (!root.isDraggingBlock) return;
        const wId = root.draggedWidgetId;
        const targetP = root.dragHoverPanelIndex;
        const targetI = root.dragHoverItemIndex;
        const srcP = root.dragSourcePanelIndex;

        root.isDraggingBlock = false;
        root.dragHoverPanelIndex = -1;
        root.dragHoverItemIndex = -1;

        if (!wId) return;
        if (targetP === -2) {
            BarConfig.moveWidgetToPanelAt(wId, -1, -1);
        } else if (targetP >= 0) {
            if (srcP !== targetP && !BarConfig.canAddWidgetToPanel(wId, targetP)) {
                root.showToast("Already maxed out, please move somewhere else", true);
                return;
            }
            if (!BarConfig.moveWidgetToPanelAt(wId, targetP, targetI)) {
                root.showToast("Already maxed out, please move somewhere else", true);
            }
        }
    }

    Flickable {
        anchors.fill: parent
        contentHeight: mainCol.implicitHeight + 24
        clip: true
        interactive: !root.isDraggingBlock
        boundsBehavior: Flickable.StopAtBounds

        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
            contentItem: Rectangle {
                implicitWidth: 4
                radius: 2
                color: root.theme.bgBorder
            }
        }

        ColumnLayout {
            id: mainCol
            width: parent.width - 10
            spacing: 18

            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    spacing: 3
                    Text {
                        text: "Bar Settings"
                        font.family: root.font
                        font.pixelSize: Style.px(20)
                        font.bold: true
                        color: root.theme.textPrimary
                    }
                }

                Item { Layout.fillWidth: true }

                Process {
                    id: openBackupProc
                    command: ["qs", "ipc", "call", "settings", "open", "backup"]
                    running: false
                }

                ActionButton {
                    visible: root.showHeaderActions
                    iconText: "󰁯"
                    label: "Backup & Restore"
                    onClicked: openBackupProc.running = true
                }

                ActionButton {
                    visible: root.showHeaderActions
                    iconText: "󰦛"
                    label: root.confirmReset ? "Confirm Reset?" : "Reset to Default"
                    danger: true
                    onClicked: {
                        if (!root.confirmReset) {
                            root.confirmReset = true;
                            resetConfirmTimer.restart();
                        } else {
                            resetConfirmTimer.stop();
                            root.confirmReset = false;
                            BarConfig.resetDefaults();
                            root.showToast("Restored default Bar settings");
                        }
                    }
                }
            }

            Connections {
                target: BarConfig
                function onSelectedBarIndexChanged() {
                    subTabContentAnim.restart();
                }
            }

            ParallelAnimation {
                id: subTabContentAnim
                NumberAnimation {
                    target: subTabContentContainer
                    property: "opacity"
                    from: 0.3
                    to: 1.0
                    duration: 210
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: subTabContentTranslate
                    property: "y"
                    from: 6
                    to: 0
                    duration: 210
                    easing.type: Easing.OutCubic
                }
            }

            BarListCard {
                root: settingsRoot
            }

            SubTabBar {
                currentIndex: root.currentSubTab
                tabs: [
                    { idx: 0, icon: "󰕮", label: "Layout & Panels" },
                    { idx: 1, icon: "󰏘", label: "Block Colors" },
                    { idx: 2, icon: "󰒓", label: "General & Options" }
                ]
                onTabSelected: (idx) => {
                    root.currentSubTab = idx;
                    root.subTabContentAnimation.restart();
                }
            }

            ColumnLayout {
                id: subTabContentContainer
                Layout.fillWidth: true
                spacing: 20
                transform: Translate { id: subTabContentTranslate; y: 0 }

                BarLayoutCard {
                    id: layoutCard
                    root: settingsRoot
                }

                Loader {
                    Layout.fillWidth: true
                    active: root.currentSubTab === 0 && barState.curDynamicIsland
                    visible: active
                    sourceComponent: DynamicIslandModulesCard {
                        root: settingsRoot
                    }
                }

                Loader {
                    Layout.fillWidth: true
                    active: root.currentSubTab === 1
                    visible: active
                    sourceComponent: ColumnLayout {
                        spacing: 16
                        ColorTargetCard { root: settingsRoot }
                        ColorAssignCard { root: settingsRoot }
                    }
                }

                Loader {
                    Layout.fillWidth: true
                    active: root.currentSubTab === 2
                    visible: active
                    sourceComponent: BarGeneralTabContent {
                        root: settingsRoot
                    }
                }
            }
        }
    }

    DragGhostCard {
        root: settingsRoot
    }

    Loader {
        anchors.fill: parent
        active: root.addBarModalVisible
        visible: active
        sourceComponent: AddBarConfirmModal {
            root: settingsRoot
        }
    }

}
