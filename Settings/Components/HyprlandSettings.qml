/*
 * HyprlandSettings.qml
 *
 * Comprehensive Hyprland Compositor & Variables Configuration for Quickshell Settings.
 * Supports:
 *   - General & Layout (Inner/Outer gaps, Border width, Dwindle vs Master layout, Resize on border, Snapping)
 *   - Window Decoration (Corner rounding, Active/Inactive opacity, Dimming, Blur passes/size, Drop shadows)
 *   - Gestures & Touchpad (Workspace swipe, Fingers, Invert, Distance, Forever loop)
 *   - Misc & Compositor (VRR / Adaptive sync, VFR variable frame rate, DPMS wake, Middle-click paste, Cursors)
 *   - Real-time interactive preview canvas reflecting window gaps, borders, and rounding
 *   - Live hyprctl keyword application with persistence into ~/.config/hypr/UserConfigs/
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import ".."
import "./Common"
import "./Hyprland"

Item {
    id: root
    property var theme
    property string font: Style.font

    /* Sub-tabs: 0: General & Layout, 1: Window Decoration, 2: Window Rules, 3: Gestures & Touchpad, 4: Misc & Compositor */
    property int currentSubTab: 0
    property bool advancedMode: false
    onAdvancedModeChanged: {
        if (!advancedMode && currentSubTab > 1) {
            currentSubTab = 0;
        }
    }

    /* Loading & Script path */
    property bool isLoading: true
    readonly property string scriptPath: Qt.resolvedUrl("../scripts/manage_hyprland.py").toString().replace(/^file:\/\//, "")
    readonly property string rulesScriptPath: Qt.resolvedUrl("../scripts/lua_window_rules.py").toString().replace(/^file:\/\//, "")

    /* ---- General State ---- */
    property int generalGapsIn: 2
    property int generalGapsOut: 4
    property int generalBorderSize: 0
    property string generalLayout: "dwindle"
    property bool generalResizeOnBorder: true
    property bool generalAllowTearing: false
    property bool generalSnapEnabled: false
    property int generalSnapWindowGap: 10

    /* ---- Border Colors State ---- */
    property bool borderThemeSync: true
    property string activeBorderCol1: root.theme ? String(root.theme.accentPrimary) : ""
    property string activeBorderCol2: root.theme ? String(root.theme.accentCyan) : ""
    property int activeBorderAngle: 45
    property string inactiveBorderCol: root.theme ? String(root.theme.bgBorder) : ""

    readonly property var borderColorSwatches: root.theme ? [
        { name: "Primary", color: String(root.theme.accentPrimary) },
        { name: "Cyan",    color: String(root.theme.accentCyan) },
        { name: "Green",   color: String(root.theme.accentGreen) },
        { name: "Orange",  color: String(root.theme.accentOrange) },
        { name: "Red",     color: String(root.theme.accentRed) },
        { name: "Text",    color: String(root.theme.textPrimary) }
    ] : []

    readonly property var inactiveColorSwatches: root.theme ? [
        { name: "Border",   color: String(root.theme.bgBorder) },
        { name: "Selected", color: String(root.theme.bgSelected) },
        { name: "Muted",    color: String(root.theme.textMuted) },
        { name: "Surface",  color: String(root.theme.bgSurface) },
        { name: "Base",     color: String(root.theme.bgBase) }
    ] : []

    function applyBorderColors() {
        if (root.isLoading) return;
        let c1 = root.borderThemeSync ? String(root.theme.accentPrimary) : root.activeBorderCol1;
        let c2 = root.borderThemeSync ? String(root.theme.accentCyan) : root.activeBorderCol2;
        let ang = root.activeBorderAngle;
        let inact = root.borderThemeSync ? String(root.theme.bgBorder) : root.inactiveBorderCol;
        setVarProc.command = ["python3", root.scriptPath, "set_borders", c1, c2, String(ang), inact, root.borderThemeSync ? "true" : "false"];
        setVarProc.running = true;
    }

    /* ---- Window Rules State ---- */
    property var windowRules: []
    property string ruleSearchQuery: ""
    property string ruleCategoryFilter: "all"
    property bool showAllRules: false

    property bool isAddingRule: false
    property string editingRuleName: ""
    property string formRuleType: "window_rule"
    property string formRuleName: ""
    property string formMatchClass: ""
    property string formMatchTitle: ""
    property string formMatchTag: ""
    property string formMatchNamespace: ""
    property bool formEffectFloat: false
    property bool formEffectCenter: false
    property bool formEffectPin: false
    property bool formEffectNoBlur: false
    property bool formEffectNoAnim: false
    property bool formEffectNoFocus: false
    property string formEffectOpacity: ""
    property string formEffectSize: ""
    property string formEffectMove: ""
    property string formEffectWorkspace: ""
    property string formEffectTag: ""
    property bool formLayerBlur: true
    property string formLayerIgnoreAlpha: ""
    property var formExtraMatch: ({})
    property var formExtraEffects: ({})
    property bool formLuaMode: false
    property string formRawLua: ""

    readonly property var filteredWindowRules: {
        if (!root.windowRules || root.windowRules.length === 0) return [];
        const q = root.ruleSearchQuery.toLowerCase().trim();
        const cat = root.ruleCategoryFilter;
        let list = root.windowRules.filter(r => {
            if (cat !== "all" && r.category !== cat) return false;
            if (!q) return true;
            const n = (r.name || "").toLowerCase();
            const m = (r.matchSummary || "").toLowerCase();
            const p = (r.effectPills || []).join(" ").toLowerCase();
            return n.includes(q) || m.includes(q) || p.includes(q);
        });
        if (!q && cat === "all" && !root.showAllRules) {
            return list.slice(0, 20);
        }
        return list;
    }

    function findRuleByName(rName) {
        if (!root.windowRules) return null;
        for (let i = 0; i < root.windowRules.length; i++) {
            if (root.windowRules[i].name === rName) return root.windowRules[i];
        }
        return null;
    }

    function toggleWindowRule(rName, enabledVal) {
        for (let i = 0; i < root.windowRules.length; i++) {
            if (root.windowRules[i].name === rName) {
                root.windowRules[i].enabled = enabledVal;
                break;
            }
        }
        root.windowRules = root.windowRules.slice();
        ruleMutationProc.command = ["python3", root.rulesScriptPath, "toggle", rName, enabledVal ? "true" : "false"];
        ruleMutationProc.running = true;
        root.showToast(rName + (enabledVal ? " enabled" : " disabled"));
    }

    function setRuleOpacity(rName, actVal, inactVal) {
        for (let i = 0; i < root.windowRules.length; i++) {
            if (root.windowRules[i].name === rName) {
                root.windowRules[i].activeOpacity = actVal;
                root.windowRules[i].inactiveOpacity = inactVal;
                break;
            }
        }
        root.windowRules = root.windowRules.slice();
        ruleMutationProc.command = ["python3", root.rulesScriptPath, "set_opacity", rName, String(actVal), String(inactVal)];
        ruleMutationProc.running = true;
        root.showToast(rName + " opacity set to " + Math.round(actVal * 100) + "% / " + Math.round(inactVal * 100) + "%");
    }

    function startAddingRule() {
        root.editingRuleName = "";
        root.formRuleType = "window_rule";
        root.formRuleName = "";
        root.formMatchClass = "";
        root.formMatchTitle = "";
        root.formMatchTag = "";
        root.formMatchNamespace = "";
        root.formEffectFloat = false;
        root.formEffectCenter = false;
        root.formEffectPin = false;
        root.formEffectNoBlur = false;
        root.formEffectNoAnim = false;
        root.formEffectNoFocus = false;
        root.formEffectOpacity = "";
        root.formEffectSize = "";
        root.formEffectMove = "";
        root.formEffectWorkspace = "";
        root.formEffectTag = "";
        root.formLayerBlur = true;
        root.formLayerIgnoreAlpha = "";
        root.formExtraMatch = {};
        root.formExtraEffects = {};
        root.formLuaMode = false;
        root.formRawLua = "";
        root.isAddingRule = true;
    }

    function startEditingRule(ruleItem) {
        if (!ruleItem) return;
        if (root.editingRuleName === ruleItem.name) {
            root.editingRuleName = "";
            root.isAddingRule = false;
            return;
        }
        root.isAddingRule = false;
        root.editingRuleName = ruleItem.name;
        root.formRuleType = ruleItem.ruleType || "window_rule";
        root.formRuleName = ruleItem.name || "";
        const m = ruleItem.match || {};
        root.formMatchClass = m.class !== undefined ? String(m.class) : "";
        root.formMatchTitle = m.title !== undefined ? String(m.title) : "";
        root.formMatchTag = m.tag !== undefined ? String(m.tag) : "";
        root.formMatchNamespace = m.namespace !== undefined ? String(m.namespace) : "";
        const eff = ruleItem.effects || {};
        root.formEffectFloat = Boolean(eff.float);
        root.formEffectCenter = Boolean(eff.center);
        root.formEffectPin = Boolean(eff.pin);
        root.formEffectNoBlur = Boolean(eff.no_blur);
        root.formEffectNoAnim = Boolean(eff.no_anim);
        root.formEffectNoFocus = Boolean(eff.no_focus);
        root.formEffectOpacity = eff.opacity !== undefined ? String(eff.opacity) : "";
        root.formEffectSize = eff.size !== undefined ? String(eff.size) : "";
        root.formEffectMove = eff.move !== undefined ? String(eff.move) : "";
        root.formEffectWorkspace = eff.workspace !== undefined ? String(eff.workspace) : "";
        root.formEffectTag = eff.tag !== undefined ? String(eff.tag) : "";
        root.formLayerBlur = eff.blur !== undefined ? Boolean(eff.blur) : true;
        root.formLayerIgnoreAlpha = eff.ignore_alpha !== undefined ? String(eff.ignore_alpha) : "";

        // Preserve any extra Lua match/effect keys not represented by form inputs
        const handledMatch = { "class": 1, "title": 1, "tag": 1, "namespace": 1 };
        const extraM = {};
        const mKeys = Object.keys(m);
        for (let i = 0; i < mKeys.length; i++) {
            if (!handledMatch[mKeys[i]]) extraM[mKeys[i]] = m[mKeys[i]];
        }
        root.formExtraMatch = extraM;

        const handledEff = {
            "name": 1, "float": 1, "center": 1, "pin": 1, "no_blur": 1, "no_anim": 1,
            "no_focus": 1, "opacity": 1, "size": 1, "move": 1, "workspace": 1, "tag": 1,
            "blur": 1, "ignore_alpha": 1
        };
        const extraE = {};
        const eKeys = Object.keys(eff);
        for (let i = 0; i < eKeys.length; i++) {
            if (!handledEff[eKeys[i]]) extraE[eKeys[i]] = eff[eKeys[i]];
        }
        root.formExtraEffects = extraE;
        root.formLuaMode = false;
        root.formRawLua = ruleItem.rawLua ? String(ruleItem.rawLua) : root.buildLuaFromForm();
    }

    function _fmtLuaVal(v) {
        if (typeof v === "boolean") return v ? "true" : "false";
        if (typeof v === "number") return String(v);
        const s = String(v).trim();
        if (s === "true" || s === "false") return s;
        if (/^-?\d+(\.\d+)?$/.test(s)) return s;
        return '"' + s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
    }

    function buildLuaFromForm() {
        const rName = root.formRuleName.trim() || "custom-rule";
        const rType = root.formRuleType === "layer_rule" ? "layer_rule" : "window_rule";
        let matchObj = Object.assign({}, root.formExtraMatch || {});
        let effObj = Object.assign({}, root.formExtraEffects || {});
        if (rType === "layer_rule") {
            matchObj.namespace = root.formMatchNamespace.trim() || "rofi";
            if (root.formLayerBlur) effObj.blur = true;
            if (root.formLayerIgnoreAlpha.trim() !== "") effObj.ignore_alpha = parseFloat(root.formLayerIgnoreAlpha.trim()) || 0.5;
        } else {
            if (root.formMatchClass.trim() !== "") matchObj.class = root.formMatchClass.trim();
            if (root.formMatchTitle.trim() !== "") matchObj.title = root.formMatchTitle.trim();
            if (root.formMatchTag.trim() !== "") matchObj.tag = root.formMatchTag.trim();
            if (Object.keys(matchObj).length === 0) matchObj.class = ".*";
            if (root.formEffectFloat) effObj.float = true;
            if (root.formEffectCenter) effObj.center = true;
            if (root.formEffectPin) effObj.pin = true;
            if (root.formEffectNoBlur) effObj.no_blur = true;
            if (root.formEffectNoAnim) effObj.no_anim = true;
            if (root.formEffectNoFocus) effObj.no_focus = true;
            if (root.formEffectOpacity.trim() !== "") effObj.opacity = root.formEffectOpacity.trim();
            if (root.formEffectSize.trim() !== "") effObj.size = root.formEffectSize.trim();
            if (root.formEffectMove.trim() !== "") effObj.move = root.formEffectMove.trim();
            if (root.formEffectWorkspace.trim() !== "") effObj.workspace = root.formEffectWorkspace.trim();
            if (root.formEffectTag.trim() !== "") effObj.tag = root.formEffectTag.trim();
        }
        const mParts = Object.keys(matchObj).map(k => k + " = " + root._fmtLuaVal(matchObj[k]));
        const lines = [
            "hl." + rType + "({",
            '    name  = ' + root._fmtLuaVal(rName) + ",",
            "    match = { " + mParts.join(", ") + " },"
        ];
        const eKeys = Object.keys(effObj);
        for (let i = 0; i < eKeys.length; i++) {
            const k = eKeys[i];
            if (k === "name") continue;
            lines.push("    " + k + " = " + root._fmtLuaVal(effObj[k]) + ",");
        }
        lines.push("})");
        return lines.join("\n");
    }

    function saveRuleForm() {
        if (root.formLuaMode) {
            const raw = root.formRawLua.trim();
            if (!raw) return;
            const payload = {
                originalName: root.editingRuleName,
                name: root.formRuleName.trim(),
                enabled: true,
                rawLua: raw
            };
            ruleMutationProc.command = ["python3", root.rulesScriptPath, "save", JSON.stringify(payload)];
            ruleMutationProc.running = true;
            root.isAddingRule = false;
            root.editingRuleName = "";
            root.showToast("Saved Lua rule");
            return;
        }
        const rName = root.formRuleName.trim();
        if (!rName) return;

        let matchObj = Object.assign({}, root.formExtraMatch || {});
        let effectsObj = Object.assign({}, root.formExtraEffects || {});

        if (root.formRuleType === "layer_rule") {
            matchObj.namespace = root.formMatchNamespace.trim() || "rofi";
            if (root.formLayerBlur) effectsObj.blur = true;
            if (root.formLayerIgnoreAlpha.trim() !== "") {
                effectsObj.ignore_alpha = parseFloat(root.formLayerIgnoreAlpha.trim()) || 0.5;
            }
        } else {
            if (root.formMatchClass.trim() !== "") matchObj.class = root.formMatchClass.trim();
            if (root.formMatchTitle.trim() !== "") matchObj.title = root.formMatchTitle.trim();
            if (root.formMatchTag.trim() !== "") matchObj.tag = root.formMatchTag.trim();
            if (Object.keys(matchObj).length === 0) matchObj.class = ".*";

            if (root.formEffectFloat) effectsObj.float = true;
            if (root.formEffectCenter) effectsObj.center = true;
            if (root.formEffectPin) effectsObj.pin = true;
            if (root.formEffectNoBlur) effectsObj.no_blur = true;
            if (root.formEffectNoAnim) effectsObj.no_anim = true;
            if (root.formEffectNoFocus) effectsObj.no_focus = true;
            if (root.formEffectOpacity.trim() !== "") effectsObj.opacity = root.formEffectOpacity.trim();
            if (root.formEffectSize.trim() !== "") effectsObj.size = root.formEffectSize.trim();
            if (root.formEffectMove.trim() !== "") effectsObj.move = root.formEffectMove.trim();
            if (root.formEffectWorkspace.trim() !== "") effectsObj.workspace = root.formEffectWorkspace.trim();
            if (root.formEffectTag.trim() !== "") effectsObj.tag = root.formEffectTag.trim();
        }

        const payload = {
            originalName: root.editingRuleName,
            name: rName,
            ruleType: root.formRuleType,
            enabled: true,
            match: matchObj,
            effects: effectsObj
        };

        ruleMutationProc.command = ["python3", root.rulesScriptPath, "save", JSON.stringify(payload)];
        ruleMutationProc.running = true;
        root.isAddingRule = false;
        root.editingRuleName = "";
        root.showToast("Saved Lua rule: " + rName);
    }

    function deleteWindowRule(rName) {
        if (!rName) return;
        ruleMutationProc.command = ["python3", root.rulesScriptPath, "delete", rName];
        ruleMutationProc.running = true;
        root.editingRuleName = "";
        root.isAddingRule = false;
        root.showToast("Deleted Lua rule: " + rName);
    }

    /* ---- Decoration State ---- */
    property int decorRounding: 10
    property real decorActiveOpacity: 1.0
    property real decorInactiveOpacity: 0.9
    property bool decorDimInactive: true
    property real decorDimStrength: 0.1
    property bool decorBlurEnabled: true
    property string decorBlurVariant: "kawase"
    property int decorBlurSize: 6
    property int decorBlurPasses: 3
    property real decorBlurVibrancy: 0.17
    property real decorBlurBrightness: 0.82
    property real decorBlurContrast: 0.89
    property real decorBlurNoise: 0.01
    property bool decorBlurPopups: true
    property bool decorBlurXray: true
    property bool decorBlurSpecial: false
    property bool decorBlurIgnoreOpacity: true
    property bool decorShadowEnabled: false
    property int decorShadowRange: 3
    property int decorShadowRenderPower: 1

    /* ---- Gestures State ---- */
    property bool gesturesWorkspaceSwipe: true
    property int gesturesWorkspaceSwipeFingers: 3
    property int gesturesWorkspaceSwipeDistance: 300
    property bool gesturesWorkspaceSwipeInvert: true
    property bool gesturesWorkspaceSwipeForever: true

    /* ---- Misc State ---- */
    property int miscVrr: 2
    property bool miscVfr: true
    property bool miscDisableLogo: true
    property bool miscDisableSplash: true
    property bool miscMouseMoveDpms: true
    property bool miscMiddleClickPaste: false
    property int miscNoHardwareCursors: 2


    function showToast(msg, isWarn) {
        Style.notify(msg, isWarn);
    }

    function reloadHyprConfig() {
        if (!loadStateProc.running) {
            loadStateProc.running = true;
        }
    }

    /* Helper: Set variable via manage_hyprland.py */
    function setHyprVar(section, key, val) {
        if (root.isLoading) return;
        setVarProc.command = ["python3", root.scriptPath, "set", section, key, String(val)];
        setVarProc.running = true;
    }

    /* Query process */
    Process {
        id: loadStateProc
        command: ["python3", root.scriptPath, "get"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text);
                    if (data) {
                        root.isLoading = true;
                        if (data.general) {
                            if (data.general.gaps_in !== undefined) root.generalGapsIn = data.general.gaps_in;
                            if (data.general.gaps_out !== undefined) root.generalGapsOut = data.general.gaps_out;
                            if (data.general.border_size !== undefined) root.generalBorderSize = data.general.border_size;
                            if (data.general.layout !== undefined) root.generalLayout = data.general.layout;
                            if (data.general.resize_on_border !== undefined) root.generalResizeOnBorder = data.general.resize_on_border;
                            if (data.general.allow_tearing !== undefined) root.generalAllowTearing = data.general.allow_tearing;
                            if (data.general.snap_enabled !== undefined) root.generalSnapEnabled = data.general.snap_enabled;
                            if (data.general.snap_window_gap !== undefined) root.generalSnapWindowGap = data.general.snap_window_gap;
                            if (data.general.border_theme_sync !== undefined) root.borderThemeSync = data.general.border_theme_sync;
                            if (data.general.active_border_col1 !== undefined) root.activeBorderCol1 = data.general.active_border_col1;
                            if (data.general.active_border_col2 !== undefined) root.activeBorderCol2 = data.general.active_border_col2;
                            if (data.general.active_border_angle !== undefined) root.activeBorderAngle = data.general.active_border_angle;
                            if (data.general.inactive_border_col !== undefined) root.inactiveBorderCol = data.general.inactive_border_col;
                        }
                        if (data.decoration) {
                            if (data.decoration.rounding !== undefined) root.decorRounding = data.decoration.rounding;
                            if (data.decoration.active_opacity !== undefined) root.decorActiveOpacity = data.decoration.active_opacity;
                            if (data.decoration.inactive_opacity !== undefined) root.decorInactiveOpacity = data.decoration.inactive_opacity;
                            if (data.decoration.dim_inactive !== undefined) root.decorDimInactive = data.decoration.dim_inactive;
                            if (data.decoration.dim_strength !== undefined) root.decorDimStrength = data.decoration.dim_strength;
                            if (data.decoration.blur_enabled !== undefined) root.decorBlurEnabled = data.decoration.blur_enabled;
                            if (data.decoration.blur_variant !== undefined) root.decorBlurVariant = String(data.decoration.blur_variant);
                            if (data.decoration.blur_size !== undefined) root.decorBlurSize = data.decoration.blur_size;
                            if (data.decoration.blur_passes !== undefined) root.decorBlurPasses = data.decoration.blur_passes;
                            if (data.decoration.blur_vibrancy !== undefined) root.decorBlurVibrancy = data.decoration.blur_vibrancy;
                            if (data.decoration.blur_brightness !== undefined) root.decorBlurBrightness = data.decoration.blur_brightness;
                            if (data.decoration.blur_contrast !== undefined) root.decorBlurContrast = data.decoration.blur_contrast;
                            if (data.decoration.blur_noise !== undefined) root.decorBlurNoise = data.decoration.blur_noise;
                            if (data.decoration.blur_popups !== undefined) root.decorBlurPopups = data.decoration.blur_popups;
                            if (data.decoration.blur_xray !== undefined) root.decorBlurXray = data.decoration.blur_xray;
                            if (data.decoration.blur_special !== undefined) root.decorBlurSpecial = data.decoration.blur_special;
                            if (data.decoration.blur_ignore_opacity !== undefined) root.decorBlurIgnoreOpacity = data.decoration.blur_ignore_opacity;
                            if (data.decoration.shadow_enabled !== undefined) root.decorShadowEnabled = data.decoration.shadow_enabled;
                            if (data.decoration.shadow_range !== undefined) root.decorShadowRange = data.decoration.shadow_range;
                            if (data.decoration.shadow_render_power !== undefined) root.decorShadowRenderPower = data.decoration.shadow_render_power;
                        }
                        if (data.gestures) {
                            if (data.gestures.workspace_swipe !== undefined) root.gesturesWorkspaceSwipe = data.gestures.workspace_swipe;
                            if (data.gestures.workspace_swipe_fingers !== undefined) root.gesturesWorkspaceSwipeFingers = data.gestures.workspace_swipe_fingers;
                            if (data.gestures.workspace_swipe_distance !== undefined) root.gesturesWorkspaceSwipeDistance = data.gestures.workspace_swipe_distance;
                            if (data.gestures.workspace_swipe_invert !== undefined) root.gesturesWorkspaceSwipeInvert = data.gestures.workspace_swipe_invert;
                            if (data.gestures.workspace_swipe_forever !== undefined) root.gesturesWorkspaceSwipeForever = data.gestures.workspace_swipe_forever;
                        }
                        if (data.misc) {
                            if (data.misc.vrr !== undefined) root.miscVrr = data.misc.vrr;
                            if (data.misc.vfr !== undefined) root.miscVfr = data.misc.vfr;
                            if (data.misc.disable_hyprland_logo !== undefined) root.miscDisableLogo = data.misc.disable_hyprland_logo;
                            if (data.misc.disable_splash_rendering !== undefined) root.miscDisableSplash = data.misc.disable_splash_rendering;
                            if (data.misc.mouse_move_enables_dpms !== undefined) root.miscMouseMoveDpms = data.misc.mouse_move_enables_dpms;
                            if (data.misc.middle_click_paste !== undefined) root.miscMiddleClickPaste = data.misc.middle_click_paste;
                            if (data.misc.no_hardware_cursors !== undefined) root.miscNoHardwareCursors = data.misc.no_hardware_cursors;
                        }
                        root.isLoading = false;
                    }
                } catch (e) {
                    root.isLoading = false;
                }
            }
        }
    }

    Process {
        id: setVarProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const res = JSON.parse(text);
                    if (res && res.status === "ok") {
                        root.showToast(res.key + " updated");
                    }
                } catch (e) {}
            }
        }
    }

    Process {
        id: loadRulesProc
        command: ["python3", root.rulesScriptPath, "list"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const list = JSON.parse(text);
                    if (Array.isArray(list)) {
                        root.windowRules = list;
                    }
                } catch (e) {}
            }
        }
    }

    Process {
        id: ruleMutationProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                loadRulesProc.running = false;
                loadRulesProc.running = true;
            }
        }
    }

    /* ---- Main Scrollable Content ---- */
    SettingsScrollPage {
        contentSpacing: 0
        bottomPadding: 28

        HyprlandPageContent {
            id: hyprlandPageContentInst
            Layout.fillWidth: true
            root: root
        }
    }

    /* ---- Add / Edit Lua Rule Modal (always centered in viewport) ---- */
    HyprlandRuleFormDrawer {
        root: root
    }
}
