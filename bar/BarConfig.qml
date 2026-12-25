pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "BarConfigDefaults.js" as Defaults
import "BarConfigPanelOps.js" as PanelOps
import "BarConfigPersistence.js" as Persistence

Singleton {
  id: root

  readonly property string configPath: Qt.resolvedUrl("../configs/bar_config.json").toString().replace(/^file:\/\//, "")

  // Master Visibility & Layout
  property bool barVisible: true
  property string position: "top" // "top" | "bottom"
  property int barHeight: 32
  property bool floating: false
  property bool dashed: false
  property bool dynamicIsland: false
  property real barOpacity: 0.85
  property int pillRadius: 10
  property int barRadius: 12
  property int barMargin: 6
  property real pillOpacity: 1.0
  property bool hidePill: false
  property bool scaleWidgets: true
  property bool allMonitors: true
  property string displayTarget: "all" // "all" | "primary" | "secondary" | monitor name
  property string secondaryPosition: "bottom" // "top" | "bottom" | "left" | "right"
  property bool secondaryFloating: false
  property bool secondaryDashed: false
  property bool secondaryDynamicIsland: false

  // Dynamic Island (Experimental) Options
  property string islandPosition: "center" // "left" | "center" | "right"
  property string islandIdleMode: "widgets" // "widgets" | "minimal"
  property bool islandLiveActivity: true
  property string islandLayoutMode: "tabs" // "tabs" | "split"
  property var islandModules: ["mpris", "calendar", "notifications", "weather", "quickControls", "systemStats"]
  property string islandDefaultModule: "auto" // "auto" | module id
  property var islandSplitModules: ["mpris", "calendar"]
  property int islandHoverDelay: 120
  property int islandCloseDelay: 220
  property int islandExpandedWidth: 400
  property string islandNotificationMode: "island" // "island" | "both" | "off"
  property bool islandOsdEnabled: false
  property var islandControlTiles: [] // [] = sync with Control Center, otherwise custom ordered tile IDs
  property var islandAppShortcuts: [] // Ordered desktop entry IDs for App Shortcuts module

  // Bar Drop Shadow Options (Dynamic Island, Dashed & Floating)
  property bool barDropShadow: false
  property string barDropShadowTarget: "all" // "all" | "island"
  property int barDropShadowBlur: 16
  property real barDropShadowOpacity: 0.45
  property int barDropShadowOffsetY: 4
  property string barDropShadowColorMode: "dark" // "dark" | "accent" | "adaptive"

  readonly property var islandModuleDefinitions: [
    { id: "mpris",         name: "MPRIS Media",    label: "Media",         icon: "󰎆", desc: "Album art, live audio visualizer, seekbar & playback controls" },
    { id: "calendar",      name: "Calendar",       label: "Calendar",      icon: "󰃭", desc: "Interactive monthly calendar with clock & date header" },
    { id: "notifications", name: "Notifications",  label: "Notifications", icon: "󰂚", desc: "Recent notification history, unread count & Do Not Disturb toggle" },
    { id: "weather",       name: "Weather",        label: "Weather",       icon: "󰖐", desc: "Current temperature, conditions & location weather summary" },
    { id: "quickControls", name: "Quick Controls", label: "Controls",      icon: "󰕰", desc: "Control Center quick toggle tiles (Wi-Fi, DND, Night Light, Screenshot, etc.)" },
    { id: "appShortcuts",  name: "App Shortcuts",  label: "Quick Launch",  icon: "󰀻", desc: "Pin favorite apps for instant launch from the Dynamic Island" },
    { id: "systemStats",   name: "System Monitor", label: "System",        icon: "󰻠", desc: "Live CPU, RAM, GPU, temperature & network speed overview" }
  ]

  function getIslandModuleMeta(modId) {
    for (let i = 0; i < islandModuleDefinitions.length; i++) {
      if (islandModuleDefinitions[i].id === modId) return islandModuleDefinitions[i];
    }
    return { id: modId, name: modId, label: modId, icon: "󰄲", desc: "" };
  }
  property string secondaryMode: "custom" // "blank" | "custom" | "mirror"
  property bool blankOnSecondary: false
  readonly property var defaultSecondaryPanels: [
    ["workspaces"],
    ["windowTitle"],
    ["weather", "clock"]
  ]
  property var secondaryPanels: [
    ["workspaces"],
    ["windowTitle"],
    ["weather", "clock"]
  ]
  property string activeEditingDisplay: "primary" // "primary" | "secondary"
  onActiveEditingDisplayChanged: {
    root.panelsRevision++;
    root.panelsUpdated();
  }
  property bool innerCorners: true
  property bool fluidCards: false
  property bool barBorder: true
  property int barBorderWidth: 1
  property string barBorderColor: ""
  property bool screenBorder: false
  property int screenBorderThickness: 4
  property string screenBorderColor: ""
  property bool screenBorderCorners: true
  property bool screenBorderShadow: true
  property int screenBorderShadowSize: 12
  property real screenBorderShadowOpacity: 0.35
  property real screenFrameOpacity: 1.0

  // Active details popups tracking across bars
  property var activePopupsList: []
  readonly property bool isHoveringBarPills: activePopupsList && activePopupsList.length > 0

  function notifyPopupActive(p) {
    if (!activePopupsList) activePopupsList = [];
    if (activePopupsList.indexOf(p) === -1) {
      const copy = activePopupsList.slice();
      copy.push(p);
      activePopupsList = copy;
    }
  }

  function notifyPopupInactive(p) {
    if (!activePopupsList) return;
    const idx = activePopupsList.indexOf(p);
    if (idx !== -1) {
      const copy = activePopupsList.slice();
      copy.splice(idx, 1);
      activePopupsList = copy;
    }
  }

  // Panel capacity limit
  readonly property int maxPanelWidgets: 12
  signal configWarning(string message)
  signal panelsUpdated()
  property int panelsRevision: 0

  // Defaults for building block sections
  readonly property var defaultLeftWidgets: ["appGrid", "globalMenu", "cpu", "temp", "memory", "disk", "network"]
  readonly property var defaultCenterWidgets: ["windowTitle"]
  readonly property var defaultRightWidgets: ["tray", "clock", "workspaces", "weather", "idleInhibitor", "controlCenter"]

  // Multi-Bar Configurations array
  // Each bar object: { id, name, enabled, position ("top"|"bottom"|"left"|"right"), barHeight, floating, barOpacity, pillRadius, pillOpacity, hidePill, allMonitors, displayTarget, secondaryMode, blankOnSecondary, secondaryPanels, innerCorners, panels }
  property var bars: [Defaults.createBarInstance()]

  property var barIds: ["bar_1"]

  function _syncBarIds() {
    const list = root.bars || [];
    const next = [];
    for (let i = 0; i < list.length; i++) {
      const b = list[i];
      next.push((b && b.id !== undefined && b.id !== null) ? String(b.id) : ("bar_" + (i + 1)));
    }
    const cur = root.barIds || [];
    let changed = (next.length !== cur.length);
    if (!changed) {
      for (let j = 0; j < next.length; j++) {
        if (next[j] !== cur[j]) { changed = true; break; }
      }
    }
    if (changed) root.barIds = next;
  }

  onBarsChanged: root._syncBarIds()

  // Currently selected bar index in Bar Settings UI
  property int selectedBarIndex: 0
  onSelectedBarIndexChanged: {
    const tgt = (root.currentBar ? (root.currentBar.displayTarget || (root.currentBar.allMonitors ? "all" : "primary")) : "primary");
    if (tgt === "secondary") {
      root.activeEditingDisplay = "secondary";
    } else if (tgt === "primary") {
      root.activeEditingDisplay = "primary";
    }
  }

  readonly property var currentBar: {
    const idx = Math.max(0, Math.min((root.bars ? root.bars.length : 1) - 1, root.selectedBarIndex));
    return (root.bars && root.bars.length > 0) ? root.bars[idx] : Defaults.createBarInstance();
  }

  // Active section widget arrays (synced with selectedBarIndex and activeEditingDisplay for BarSettings editing)
  readonly property var panels: {
    void root.panelsRevision;
    if (!currentBar) return [defaultLeftWidgets, defaultCenterWidgets, defaultRightWidgets];
    const tgt = (currentBar.displayTarget || (currentBar.allMonitors ? "all" : "primary"));
    if (tgt === "all" && root.activeEditingDisplay === "secondary") {
      return (currentBar.secondaryPanels && currentBar.secondaryPanels.length > 0)
        ? currentBar.secondaryPanels
        : root.defaultSecondaryPanels;
    }
    return currentBar.panels;
  }

  // Legacy aliases synced with panels for compatibility
  readonly property var leftWidgets: panels.length > 0 ? panels[0] : []
  readonly property var centerWidgets: panels.length > 1 ? panels[1] : []
  readonly property var rightWidgets: panels.length > 2 ? panels[2] : []

  // Explicit list of panels removed from the bar
  property var removedWidgets: ["battery", "volume", "media"]

  // Left Section Widgets
  property bool showAppGrid: true
  property string appGridIcon: "󰀻"

  function isAppGridImage(val) {
    var s = String(val || "").trim().toLowerCase();
    return s.endsWith(".png") || s.startsWith("file://") || s.startsWith("/");
  }

  function normalizeAppGridIcon(val) {
    var s = String(val || "").trim();
    if (!s) return "󰀻";
    if (s.startsWith("~/")) {
      var home = Quickshell.env("HOME") || "";
      if (home) s = home + s.slice(1);
    }
    return s;
  }

  function appGridImageSource(val) {
    var s = normalizeAppGridIcon(val);
    if (s.startsWith("file://")) return s;
    if (s.startsWith("/")) return "file://" + s;
    return s;
  }
  property bool showCpu: true
  property bool showMemory: true
  property bool showTemp: true
  property bool showDisk: true
  property bool showNetwork: true

  // Network Speed Sub-options
  property bool showNetDown: true
  property bool showNetUp: true
  property bool netCompact: false

  // Center Section Widget
  property bool showWindowTitle: true

  // Right & Extra Section Widgets
  property bool showWorkspaces: true
  property bool showWeather: true
  property string weatherLocation: ""
  property bool showTime: true
  property bool use24Hour: true
  property bool showSeconds: true
  property bool showDate: true
  property bool showYear: true
  property bool showTray: true
  property bool showControlCenter: true
  property bool showBattery: true
  property bool showVolume: true
  property bool showMedia: true
  property bool showIdleInhibitor: true
  property bool showGlobalMenu: true
  property bool showGlobalMenuIcon: false

  // Module Customization Options
  property string activeStyle: "pill" // "pill" | "underline" | "both"
  property string workspaceStyle: "index" // "index" | "roman" | "dot"
  property bool workspaceScrollSwitch: true
  property string taskSwitcherMode: "icon_desc" // "icon" | "icon_desc" | "desc"
  property string taskSwitcherScope: "all" // "all" | "workspace"
  property int taskSwitcherMaxLabelWidth: 140
  property string weatherUnit: "m" // "m" (metric °C) | "u" (imperial °F)
  property string weatherMode: "compact" // "compact" | "full"
  property int weatherIntervalMinutes: 15
  property bool batteryShowPercentage: true
  property int batteryLowThreshold: 20
  property bool hwShowIcons: true
  property bool hwAlertEnabled: true
  property int hwAlertThreshold: 85
  property int hwPollInterval: 2

  // GPU Monitor Options
  property bool gpuShowTemp: false

  // Wi-Fi & Bluetooth Pill Options
  property string wifiBtMode: "both" // "both" | "wifi" | "bt"
  property bool wifiBtShowLabels: false

  // Brightness Pill Options
  property bool brightnessShowPercentage: true
  property int brightnessStep: 5

  // Pinned Apps Bar Module Options
  property var pinnedApps: []

  function setPinnedApps(list) {
    root.pinnedApps = Array.isArray(list) ? list.slice() : [];
    root.panelsRevision++;
    saveConfig();
  }

  // Hyprland Switcher Options
  property bool hyprLayoutShowLabel: true

  // Media Player Popup Options
  property string mediaPopupStyle: "full" // "full" | "compact"
  property bool mediaShowAlbumArt: true
  property bool mediaShowSeekbar: true

  // Custom Script Pill Options
  property string customScriptCommand: "echo '{\"text\": \"Ready\", \"tooltip\": \"Custom Script Module\"}'"
  property string customScriptIcon: "󰆍"
  property int customScriptInterval: 10
  property string customScriptOnClick: ""
  property string customScriptOnRightClick: ""
  property int customScriptMaxLength: 28
  property bool customScriptHideWhenEmpty: false
  property bool customScriptShowPopup: true
  property int customScriptRevision: 0

  // Cava Visualizer Options
  property bool showCava: true
  property string cavaMode: "compact" // "compact" (8 bars) | "medium" (16 bars) | "wide" (24 bars)
  property int cavaBars: 8
  property int cavaFramerate: 30
  property string cavaStyle: "bars" // "bars" | "glyphs" | "line"
  property bool cavaStereo: false
  property bool cavaAutoHide: false
  property bool cavaShowIcon: false

  function setCavaMode(mode) {
    if (mode !== "compact" && mode !== "medium" && mode !== "wide") mode = "compact";
    root.cavaMode = mode;
    if (mode === "compact") {
      root.cavaBars = 8;
    } else if (mode === "medium") {
      root.cavaBars = 16;
    } else if (mode === "wide") {
      root.cavaBars = 24;
    }
    root.panelsRevision++;
    saveConfig();
  }

  // Metadata for all supported widgets
  readonly property var widgetDefinitions: [
    { id: "workspaces",     name: "Workspaces",          icon: "󰮲", category: "layout",   desc: "Workspace switcher pills with active indicators" },
    { id: "windowTitle",    name: "Active Window Title", icon: "🗔", category: "layout",   desc: "Title of the currently focused window" },
    { id: "taskSwitcher",   name: "Task Switcher",       icon: "󰖯", category: "layout",   desc: "Open window switcher with icon-only, icon + title, or title-only modes" },
    { id: "globalMenu",     name: "Global Menu",         icon: "󰍜", category: "layout",   desc: "macOS-style application menu bar (File, Edit, View, Help)" },
    { id: "clock",          name: "Clock & Calendar",    icon: "", category: "media",    desc: "Time pill with interactive calendar popup on hover" },
    { id: "weather",        name: "Weather Info",        icon: "󰖐", category: "media",    desc: "Live weather conditions and temperature readout" },
    { id: "appGrid",        name: "Applications",        icon: root.isAppGridImage(root.appGridIcon) ? "󰀻" : (root.appGridIcon || "󰀻"), category: "actions", desc: "Quick access button for the app launcher grid" },
    { id: "cpu",            name: "CPU Monitor",         icon: "󰻠", category: "hardware", desc: "Live processor usage pill with details popup" },
    { id: "gpu",            name: "GPU Monitor",         icon: "󰢮", category: "hardware", desc: "Live GPU utilization, VRAM, and temperature pill with details popup" },
    { id: "temp",           name: "CPU Temperature",     icon: "󰔏", category: "hardware", desc: "Thermal sensor status pill with details popup" },
    { id: "memory",         name: "Memory (RAM)",        icon: "", category: "hardware", desc: "Live memory utilization pill with details popup" },
    { id: "disk",           name: "Disk Usage",          icon: "", category: "hardware", desc: "Root partition storage utilization pill" },
    { id: "network",        name: "Network Speed",       icon: "󰓅", category: "hardware", desc: "Live network upload & download speed monitor with details popup" },
    { id: "wifi",           name: "Wi-Fi",               icon: "󰖩", category: "controls", desc: "Wi-Fi status pill with expandable network selector popup" },
    { id: "bluetooth",      name: "Bluetooth",           icon: "󰂯", category: "controls", desc: "Bluetooth status pill with expandable device manager popup" },
    { id: "brightness",     name: "Screen Brightness",   icon: "󰃠", category: "controls", desc: "Backlight & Night Light control pill (scroll to adjust, click for slider)" },
    { id: "battery",        name: "Battery Status",      icon: "󰁹", category: "controls", desc: "Live battery percentage and charging indicator pill" },
    { id: "volume",         name: "Audio Volume",        icon: "󰕾", category: "controls", desc: "PipeWire output volume pill (scroll to adjust, click to mute)" },
    { id: "media",          name: "Media Player",        icon: "󰎆", category: "media",    desc: "Active MPRIS media track pill with playback controls" },
    { id: "cava",           name: "Cava Visualizer",     icon: "󰝛", category: "media",    desc: "Live audio spectrum equalizer visualizer pill" },
    { id: "hyprLayout",     name: "Hyprland Switcher",   icon: "󰕰", category: "layout",   desc: "Switch Dwindle, Master, Monocle, and window states (Float, Pseudo, Split)" },
    { id: "customScript",   name: "Custom Script",       icon: "󰆍", category: "media",    desc: "User-defined shell script output pill with custom icon, interval, and click actions" },
    { id: "idleInhibitor",  name: "Idle Inhibitor",      icon: "", category: "controls", desc: "Caffeine toggle to prevent screen idle and sleep" },
    { id: "tray",           name: "System Tray",         icon: "󰖩", category: "controls", desc: "Status indicators and tray context menus" },
    { id: "notifications",  name: "Notifications",       icon: "󰂚", category: "actions",  desc: "Notification center popup & Do Not Disturb indicator" },
    { id: "controlCenter",  name: "Control Center",      icon: "", category: "actions",  desc: "Quick settings toggle for audio, network, and buttons" },
    { id: "vpn",            name: "VPN",                 icon: "󰦝", category: "controls", desc: "Tailscale & NetworkManager VPN status and quick toggle pill" },
    { id: "keyboardLayout", name: "Keyboard Layout",     icon: "󰌌", category: "controls", desc: "Active Hyprland keyboard layout indicator and switcher" },
    { id: "powerMenu",      name: "Power Menu",          icon: "", category: "actions",  desc: "Quick button to open the power, lock, and session menu" },
    { id: "clipboard",      name: "Clipboard",           icon: "󰅌", category: "actions",  desc: "Quick button to open the clipboard history manager" },
    { id: "overview",       name: "Overview",            icon: "󰕮", category: "actions",  desc: "Quick button to toggle the workspace & window overview" },
    { id: "keybinds",       name: "Keybinds",            icon: "󰘳", category: "actions",  desc: "Quick button to open the Hyprland keybinds cheatsheet" },
    { id: "pinnedApps",     name: "Pinned Apps",         icon: "󰐃", category: "actions",  desc: "Pin favorite apps on the bar for one-click launch or window focus" },
    { id: "separator",      name: "Separator",           icon: "󰇙", category: "layout",   desc: "Splits a panel into separate pills (can be added multiple times)" },
    { id: "spacer",         name: "Spacer",              icon: "󰡎", category: "layout",   desc: "Adds blank space inside a pill without splitting it (can be added multiple times)" }
  ]

  function isSeparatorWidget(widgetId) {
    const s = String(widgetId || "");
    return s === "separator" || s.indexOf("separator_") === 0;
  }

  function isSpacerWidget(widgetId) {
    const s = String(widgetId || "");
    return s === "spacer" || s.indexOf("spacer_") === 0;
  }

  function isMultiInstanceWidget(widgetId) {
    return isSeparatorWidget(widgetId) || isSpacerWidget(widgetId);
  }

  // Helper to update a property on the currently selected bar (or specific barIndex)
  function updateBarProp(propName, val, barIdx) {
    const idx = barIdx !== undefined ? barIdx : Math.max(0, Math.min(root.bars.length - 1, root.selectedBarIndex));
    let bList = root.bars.map((b, i) => {
      if (i !== idx) return b;
      let copy = Object.assign({}, b);
      copy.panels = (b.panels || []).map(p => (p || []).slice());
      if (b.secondaryPanels) {
        copy.secondaryPanels = b.secondaryPanels.map(p => (p || []).slice());
      }
      copy[propName] = propName === "barOpacity" ? Number(val) : val;
      // Enforce Top-only exclusivity for Dynamic Island style
      if (propName === "dynamicIsland" && Boolean(val)) {
        copy.position = "top";
        copy.floating = false;
        copy.dashed = false;
        if (b.barDropShadow === undefined || (!Boolean(b.dynamicIsland) && !Boolean(b.barDropShadow))) {
          copy.barDropShadow = true;
        }
      } else if (propName === "secondaryDynamicIsland" && Boolean(val)) {
        copy.secondaryPosition = "top";
        copy.secondaryFloating = false;
        copy.secondaryDashed = false;
      } else if (propName === "position" && String(val) !== "top" && Boolean(copy.dynamicIsland)) {
        copy.dynamicIsland = false;
        copy.dashed = true;
      } else if (propName === "secondaryPosition" && String(val) !== "top" && Boolean(copy.secondaryDynamicIsland)) {
        copy.secondaryDynamicIsland = false;
        copy.secondaryDashed = true;
      }
      return copy;
    });
    root.bars = bList;
    if (idx === 0) {
      if (propName === "screenBorder") root.screenBorder = Boolean(val);
      else if (propName === "screenBorderThickness") root.screenBorderThickness = Math.max(1, Math.min(32, Math.round(Number(val))));
      else if (propName === "screenBorderColor") root.screenBorderColor = String(val);
      else if (propName === "screenBorderCorners") root.screenBorderCorners = Boolean(val);
      else if (propName === "screenBorderShadow") root.screenBorderShadow = Boolean(val);
      else if (propName === "screenBorderShadowSize") root.screenBorderShadowSize = Math.max(1, Math.min(64, Math.round(Number(val))));
      else if (bList[0]) Defaults.syncPrimaryBarToRoot(root, bList[0]);
    }
    root.panelsRevision++;
    saveConfig();
  }

  // Add a new Bar instance (up to 4 bars: Top, Bottom, Left, Right)
  function addBar(preferredPosition, targetDisplay) {
    if (root.bars.length >= 4) return;
    let usedPositions = root.bars.map(b => b.position);
    let order = ["bottom", "left", "right", "top"];
    let nextPos = preferredPosition || "bottom";
    if (!preferredPosition) {
      for (let i = 0; i < order.length; i++) {
        if (usedPositions.indexOf(order[i]) === -1) {
          nextPos = order[i];
          break;
        }
      }
    }
    let newIdx = root.bars.length + 1;
    let hasMulti = (Quickshell.screens && Quickshell.screens.length > 1);
    let fallbackTarget = hasMulti ? (root.bars.length === 1 ? "secondary" : "all") : "primary";
    let finalTarget = targetDisplay || fallbackTarget;
    let isAll = (finalTarget === "all");
    let newBar = Defaults.createBarInstance({
      id: "bar_" + Date.now(),
      name: "Bar " + newIdx,
      position: nextPos,
      barOpacity: root.barOpacity,
      pillRadius: root.pillRadius,
      barRadius: root.barRadius,
      barMargin: root.barMargin,
      pillOpacity: root.pillOpacity,
      hidePill: root.hidePill,
      scaleWidgets: root.scaleWidgets,
      allMonitors: isAll,
      displayTarget: finalTarget,
      secondaryPosition: nextPos,
      secondaryPanels: root.defaultSecondaryPanels.map(p => p.slice()),
      innerCorners: root.innerCorners,
      fluidCards: root.fluidCards,
      barBorder: root.barBorder,
      barBorderWidth: root.barBorderWidth,
      barBorderColor: root.barBorderColor,
      panels: [
        ["workspaces"],
        ["clock"],
        ["volume", "battery"]
      ]
    });
    let bList = root.bars.slice();
    bList.push(newBar);
    root.bars = bList;
    root.selectedBarIndex = bList.length - 1;
    root.activeEditingDisplay = (finalTarget === "secondary") ? "secondary" : "primary";
    root.panelsRevision++;
    saveConfig();
  }

  // Remove a Bar instance by index (minimum 1 bar kept)
  function removeBarAt(barIdx) {
    if (root.bars.length <= 1 || barIdx < 0 || barIdx >= root.bars.length) return;
    const removedBar = root.bars[barIdx];
    const removedId = (removedBar && removedBar.id) ? String(removedBar.id) : "";
    let bList = root.bars.slice();
    bList.splice(barIdx, 1);
    root.bars = bList;
    if (removedId !== "") {
      const cPref = "@color:" + removedId + ":";
      const hPref = "@hidden:" + removedId + ":";
      root.removedWidgets = (root.removedWidgets || []).filter(item => {
        const s = String(item);
        return !s.startsWith(cPref) && !s.startsWith(hPref);
      });
    }
    root.selectedBarIndex = Math.max(0, Math.min(bList.length - 1, root.selectedBarIndex));
    if (bList.length > 0) {
      Defaults.syncPrimaryBarToRoot(root, bList[0]);
    }
    root.panelsRevision++;
    root.panelsUpdated();
    saveConfig();
  }

  // Helper to get human-friendly panel title based on panel index, total count, and bar orientation
  function getPanelTitle(panelIndex) {
    const n = root.panels ? root.panels.length : 0;
    const pos = root.currentBar ? root.currentBar.position : root.position;
    const isVert = (pos === "left" || pos === "right");
    const startLabel = isVert ? "Top" : "Left";
    const endLabel = isVert ? "Bottom" : "Right";
    const midStartLabel = isVert ? "Upper-Mid" : "Mid-Left";
    const midEndLabel = isVert ? "Lower-Mid" : "Mid-Right";

    if (n === 1) return "Panel 1 (Full)";
    if (n === 2) return panelIndex === 0 ? ("Panel 1 (" + startLabel + ")") : ("Panel 2 (" + endLabel + ")");
    if (n === 3) {
      if (panelIndex === 0) return "Panel 1 (" + startLabel + ")";
      if (panelIndex === 1) return "Panel 2 (Center)";
      return "Panel 3 (" + endLabel + ")";
    }
    if (n === 4) {
      if (panelIndex === 0) return "Panel 1 (" + startLabel + ")";
      if (panelIndex === 1) return "Panel 2 (" + midStartLabel + ")";
      if (panelIndex === 2) return "Panel 3 (" + midEndLabel + ")";
      return "Panel 4 (" + endLabel + ")";
    }
    if (panelIndex === 0) return "Panel 1 (" + startLabel + ")";
    if (panelIndex === n - 1) return "Panel " + n + " (" + endLabel + ")";
    return "Panel " + (panelIndex + 1);
  }

  // Computed list of unassigned widgets for the currently selected bar
  readonly property var unassignedWidgets: {
    void root.panelsRevision;
    let pList = root.panels || [];
    let assigned = {};
    for (let p = 0; p < pList.length; p++) {
      let arr = pList[p] || [];
      for (let j = 0; j < arr.length; j++) {
        assigned[arr[j]] = true;
      }
    }
    let out = [];
    for (let i = 0; i < widgetDefinitions.length; i++) {
      let w = widgetDefinitions[i];
      if (w.id === "separator" || w.id === "spacer" || !assigned[w.id]) {
        out.push(w);
      }
    }
    return out;
  }

  function getWidgetMeta(widgetId) {
    const lookupId = root.isSeparatorWidget(widgetId)
      ? "separator"
      : (root.isSpacerWidget(widgetId) ? "spacer" : widgetId);
    for (let i = 0; i < widgetDefinitions.length; i++) {
      if (widgetDefinitions[i].id === lookupId) {
        if (lookupId !== widgetId) {
          return {
            id: widgetId,
            name: widgetDefinitions[i].name,
            icon: widgetDefinitions[i].icon,
            desc: widgetDefinitions[i].desc
          };
        }
        return widgetDefinitions[i];
      }
    }
    return { id: widgetId, name: widgetId, icon: "󰄲", desc: "" };
  }

  // Layout & visibility operations live in BarConfigPanelOps.js
  function getWidgetPanelIndex(widgetId) { return PanelOps.getWidgetPanelIndex(root, widgetId); }
  function getWidgetSection(widgetId) { return PanelOps.getWidgetSection(root, widgetId); }
  function _setCurrentBarPanels(newPanels) { return PanelOps._setCurrentBarPanels(root, newPanels); }
  function isSecondaryWidgetActive(widgetId) { return PanelOps.isSecondaryWidgetActive(root, widgetId); }
  function toggleSecondaryWidget(widgetId) { return PanelOps.toggleSecondaryWidget(root, widgetId); }
  function applySecondaryPreset(presetName) { return PanelOps.applySecondaryPreset(root, presetName); }
  function addBlankPanel() { return PanelOps.addBlankPanel(root); }
  function removePanelAt(panelIndex) { return PanelOps.removePanelAt(root, panelIndex); }
  function setPanelCount(targetCount) { return PanelOps.setPanelCount(root, targetCount); }
  function canAddWidgetToPanel(widgetId, targetPanelIndex) { return PanelOps.canAddWidgetToPanel(root, widgetId, targetPanelIndex); }
  function setWidgetPanel(widgetId, targetPanelIndex) { return PanelOps.setWidgetPanel(root, widgetId, targetPanelIndex); }
  function setWidgetSection(widgetId, targetSection) { return PanelOps.setWidgetSection(root, widgetId, targetSection); }
  function addWidgetToPanel(widgetId, panelIndex) { return PanelOps.addWidgetToPanel(root, widgetId, panelIndex); }
  function addWidgetToSection(widgetId, targetSection) { return PanelOps.addWidgetToSection(root, widgetId, targetSection); }
  function removeWidgetFromBar(widgetId) { return PanelOps.removeWidgetFromBar(root, widgetId); }
  function moveWidgetUp(widgetId) { return PanelOps.moveWidgetUp(root, widgetId); }
  function moveWidgetDown(widgetId) { return PanelOps.moveWidgetDown(root, widgetId); }
  function moveWidgetSectionLeft(widgetId) { return PanelOps.moveWidgetSectionLeft(root, widgetId); }
  function moveWidgetSectionRight(widgetId) { return PanelOps.moveWidgetSectionRight(root, widgetId); }
  function moveWidgetToPanelAt(widgetId, targetPanelIndex, targetItemIndex) { return PanelOps.moveWidgetToPanelAt(root, widgetId, targetPanelIndex, targetItemIndex); }
  function _resolveBarId(barId) { return PanelOps._resolveBarId(root, barId); }
  function isWidgetVisible(widgetId, barId) { return PanelOps.isWidgetVisible(root, widgetId, barId); }
  function setWidgetVisible(widgetId, val, barId, skipSave) { return PanelOps.setWidgetVisible(root, widgetId, val, barId, skipSave); }
  function isWidgetInAnyBar(widgetId) { return PanelOps.isWidgetInAnyBar(root, widgetId); }

  // Dynamic Island helper queries
  // Treat the display at (0, 0) as primary; fall back to screen index 0.
  function primaryScreenIndex() {
    const screens = Quickshell.screens || [];
    for (let i = 0; i < screens.length; i++) {
      if (screens[i] && screens[i].x === 0 && screens[i].y === 0) return i;
    }
    return 0;
  }

  function isPrimaryScreenIndex(screenIndex) {
    return screenIndex === primaryScreenIndex();
  }

  function _getDynamicIslandBarForScreen(screenName, screenIndex) {
    void root.panelsRevision;
    const list = root.bars || [];
    const screens = Quickshell.screens || [];
    let sIdx = (screenIndex !== undefined && screenIndex >= 0) ? screenIndex : 0;
    if (screenIndex === undefined && screenName) {
      for (let s = 0; s < screens.length; s++) {
        if (screens[s] && screens[s].name === screenName) { sIdx = s; break; }
      }
    }
    const isPrim = root.isPrimaryScreenIndex(sIdx);
    const sName = screenName || ((screens[sIdx] && screens[sIdx].name) ? String(screens[sIdx].name) : ("screen_" + sIdx));
    for (let i = 0; i < list.length; i++) {
      const b = list[i];
      if (!b || b.enabled === false) continue;
      const tgt = b.displayTarget || (b.allMonitors ? "all" : "primary");
      if (tgt === "primary" && !isPrim) continue;
      if (tgt === "secondary" && isPrim) continue;
      if (tgt !== "all" && tgt !== "primary" && tgt !== "secondary" && tgt !== sName) continue;
      if (tgt === "all" && !isPrim && (b.secondaryMode === "none" || b.secondaryMode === "blank" || b.blankOnSecondary)) continue;
      const effPos = (!isPrim && tgt === "all" && b.secondaryPosition) ? String(b.secondaryPosition) : String(b.position || "top");
      const effDI = (!isPrim && tgt === "all" && b.secondaryDynamicIsland !== undefined) ? Boolean(b.secondaryDynamicIsland) : Boolean(b.dynamicIsland);
      if (effDI && effPos === "top") return b;
    }
    return null;
  }

  function isDynamicIslandActiveOnScreen(screenName, screenIndex) {
    return root._getDynamicIslandBarForScreen(screenName, screenIndex) !== null;
  }

  function shouldSuppressToastOnScreen(screenName, screenIndex) {
    if (!root.barVisible) return false;
    const b = root._getDynamicIslandBarForScreen(screenName, screenIndex);
    if (!b) return false;
    const mode = b.islandNotificationMode !== undefined ? String(b.islandNotificationMode) : "island";
    return mode === "island";
  }

  function shouldSuppressOsdOnScreen(screenName, screenIndex) {
    if (!root.barVisible) return false;
    const b = root._getDynamicIslandBarForScreen(screenName, screenIndex);
    if (!b) return false;
    return Boolean(b.islandOsdEnabled);
  }

  readonly property bool hasDynamicIslandMediaActive: {
    void root.panelsRevision;
    const list = root.bars || [];
    for (let i = 0; i < list.length; i++) {
      const b = list[i];
      if (!b || b.enabled === false) continue;
      const primDI = Boolean(b.dynamicIsland) && String(b.position || "top") === "top";
      const secDI = Boolean(b.secondaryDynamicIsland) && String(b.secondaryPosition || "top") === "top";
      if (!primDI && !secDI) continue;
      const mods = Array.isArray(b.islandModules) ? b.islandModules : ["mpris"];
      if (b.islandLiveActivity !== false || mods.indexOf("mpris") !== -1) return true;
    }
    return false;
  }

  readonly property bool hasDynamicIslandSystemActive: {
    void root.panelsRevision;
    const list = root.bars || [];
    for (let i = 0; i < list.length; i++) {
      const b = list[i];
      if (!b || b.enabled === false) continue;
      const primDI = Boolean(b.dynamicIsland) && String(b.position || "top") === "top";
      const secDI = Boolean(b.secondaryDynamicIsland) && String(b.secondaryPosition || "top") === "top";
      if (!primDI && !secDI) continue;
      const mods = Array.isArray(b.islandModules) ? b.islandModules : [];
      if (mods.indexOf("systemStats") !== -1) return true;
    }
    return false;
  }

  // Counter to guarantee real-time reactivity when widget visibility changes
  property int widgetVisibilityChangeCounter: 0
  readonly property bool hasSecondaryScreen: Boolean(Quickshell.screens && Quickshell.screens.length > 1)

  property bool _loaded: false
  property string _lastSavedJson: ""
  property bool _savePending: false

  Timer {
    id: saveDebounceTimer
    interval: 150
    repeat: false
    onTriggered: root._flushSaveConfig()
  }

  function saveConfig() {
    if (!root._loaded) return;
    saveDebounceTimer.restart();
  }

  function _flushSaveConfig() {
    if (saveProcess.running) {
      root._savePending = true;
      return;
    }
    root._savePending = false;

    const data = Persistence.buildSaveData(root);
    const jsonStr = JSON.stringify(data, null, 2);
    root._lastSavedJson = jsonStr;
    saveProcess.command = [
      "python3", "-c",
      "import os, sys; p = sys.argv[1]; tmp = p + '.tmp'; open(tmp, 'w').write(sys.argv[2] + '\\n'); os.replace(tmp, p)",
      root.configPath,
      jsonStr
    ];
    saveProcess.running = true;
  }

  function applyConfig(cfg) { Persistence.applyConfig(root, cfg); }
  function resetDefaults() { Persistence.resetDefaults(root); }

  FileView {
    id: configFile
    path: root.configPath
    watchChanges: true
    onFileChanged: configFile.reload()
    onTextChanged: {
      const raw = configFile.text();
      if (!raw) {
        root._loaded = true;
        return;
      }
      if (root._lastSavedJson !== "" && raw.trim() === root._lastSavedJson.trim()) {
        root._loaded = true;
        return;
      }
      try {
        const parsed = JSON.parse(raw);
        root.applyConfig(parsed);
      } catch (e) {
        console.error("Failed to parse bar_config.json:", e);
      } finally {
        root._loaded = true;
      }
    }
  }

  function setInnerCorners(val) {
    root.innerCorners = Boolean(val);
    root.saveConfig();
  }

  function setScreenBorder(val) {
    root.screenBorder = Boolean(val);
    root.saveConfig();
  }

  function setScreenBorderThickness(val) {
    root.screenBorderThickness = Math.max(1, Math.min(32, Math.round(Number(val))));
    root.saveConfig();
  }

  function setScreenBorderColor(val) {
    root.screenBorderColor = String(val);
    root.saveConfig();
  }

  function setScreenBorderCorners(val) {
    root.screenBorderCorners = Boolean(val);
    root.saveConfig();
  }

  function setScreenBorderShadow(val) {
    root.screenBorderShadow = Boolean(val);
    root.saveConfig();
  }

  function setScreenBorderShadowSize(val) {
    root.screenBorderShadowSize = Math.max(1, Math.min(64, Math.round(Number(val))));
    root.saveConfig();
  }

  function setScreenFrameOpacity(val) {
    root.screenFrameOpacity = Math.max(0.0, Math.min(1.0, Number(val)));
    root.saveConfig();
  }

  function setGlobalDisplayTarget(val) {
    const tgt = String(val || "primary");
    const bList = (root.bars || []).map(b => {
      const copy = Object.assign({}, b);
      copy.displayTarget = tgt;
      copy.allMonitors = (tgt === "all");
      return copy;
    });
    root.bars = bList;
    if (bList[0]) Defaults.syncPrimaryBarToRoot(root, bList[0]);
    root.panelsRevision++;
    saveConfig();
  }

  Process {
    id: saveProcess
    command: []
    running: false
    onExited: {
      if (root._savePending) {
        root._savePending = false;
        root._flushSaveConfig();
      }
    }
  }

  Component.onCompleted: {
    if (!root._loaded) {
      const raw = configFile.text();
      if (raw) {
        try {
          const parsed = JSON.parse(raw);
          root.applyConfig(parsed);
        } catch (e) {
          console.error("Failed to parse bar_config.json on startup:", e);
        }
      }
      root._loaded = true;
    }
  }
}
