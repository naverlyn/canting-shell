pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "../utils"
import "ThemeColorUtils.js" as ThemeColorUtils

Singleton {
    id: root

    property int currentIndex: 0
    property int previewIndex: -1
    property bool wallpaperFeatureEnabled: true
    property bool wallpaperMode: false
    property var wallpaperTheme: ({})
    property var wallpaperThemes: ({})
    property string activeWallpaperKey: ""
    readonly property string configFormat: HyprlandEnv.configFormat // "conf" or "lua"
    readonly property bool configFormatReady: HyprlandEnv.ready
    property bool themesReady: false

    // Shared motion duration tokens
    readonly property int animFast: 120
    readonly property int animNormal: 160
    readonly property int animSlow: 220

    function tryLoadTheme() {
        if (root.configFormatReady && root.themesReady)
            loadProc.running = true;
    }
    Timer {
        id: kittyDebounceTimer
        interval: 120
        repeat: false
        onTriggered: {
            if (root.previewIndex >= 0 && root.previewIndex < root.themes.length) {
                root.applyKittyTheme(root.themes[root.previewIndex]);
            } else {
                root.applyKittyTheme(root.current);
            }
        }
    }

    onPreviewIndexChanged: {
        kittyDebounceTimer.restart();
    }
    readonly property var current: {
        if (previewIndex >= 0 && previewIndex < themes.length)
            return themes[previewIndex];
        if (wallpaperMode && wallpaperTheme && wallpaperTheme.bgBase)
            return wallpaperTheme;
        return themes[currentIndex];
    }
    readonly property int count: themes.length
    readonly property string currentName: current.name
    readonly property string currentFamily: current.family
    readonly property bool isDark: !isLightColor(current.bgBase)
    readonly property var currentValidation: validateThemePalette(current)

    function isLightColor(hex) { return ThemeColorUtils.isLightColor(hex); }
    function normalizeHex(hex) { return ThemeColorUtils.normalizeHex(hex); }
    function isValidHex(hex) { return ThemeColorUtils.isValidHex(hex); }
    function contrastRatio(c1, c2) { return ThemeColorUtils.contrastRatio(c1, c2); }
    function validateThemePalette(t) { return ThemeColorUtils.validateThemePalette(t); }

    function applySystemColorScheme(dark) {
        var scheme = dark ? "prefer-dark" : "prefer-light";
        var modeStr = dark ? "Dark" : "Light";
        colorSchemeProc.command = ["sh", "-c",
            'mkdir -p "$HOME/.cache" && printf "%s\\n" "$1" > "$HOME/.cache/.theme_mode"; ' +
            'gsettings set org.gnome.desktop.interface color-scheme "$2" 2>/dev/null || true',
            "sh", modeStr, scheme
        ];
        colorSchemeProc.running = true;
    }

    property int lastDarkIndex: -1
    property int lastLightIndex: -1

    function hexToHsl(hex) { return ThemeColorUtils.hexToHsl(hex); }
    function hslToHex(h, l, s) { return ThemeColorUtils.hslToHex(h, l, s); }
    function adjustAccentForMode(hex, toLight) { return ThemeColorUtils.adjustAccentForMode(hex, toLight); }
    function transformWallpaperPalette(pal, toDark) { return ThemeColorUtils.transformWallpaperPalette(pal, toDark); }

    function findCounterpartThemeIndex(targetDark) {
        var cur = root.themes[root.currentIndex];
        var curFam = cur ? (cur.family || "") : "";
        var curName = cur ? (cur.name || "") : "";

        // 1. Direct name pair in same family (e.g., "WhatsApp Dark" <-> "WhatsApp Light", "Dark" <-> "Light")
        var swappedName = targetDark
            ? curName.replace(/Light/i, "Dark").replace(/^Latte$/i, "Mocha").replace(/^9009$/, "8008")
            : curName.replace(/Dark/i, "Light").replace(/^(Mocha|Macchiato|Frappe)$/i, "Latte").replace(/^(Night|Storm|Moon)$/i, "Light").replace(/^8008$/, "9009");

        if (swappedName !== curName) {
            for (var i = 0; i < root.themes.length; i++) {
                var t = root.themes[i];
                if (t.family === curFam && t.name.toLowerCase() === swappedName.toLowerCase() && (!root.isLightColor(t.bgBase) === targetDark)) {
                    return i;
                }
            }
        }

        // 2. Previously used theme of target darkness in the same family
        var prevIdx = targetDark ? root.lastDarkIndex : root.lastLightIndex;
        if (prevIdx >= 0 && prevIdx < root.themes.length) {
            var prevT = root.themes[prevIdx];
            if (prevT && prevT.family === curFam && (!root.isLightColor(prevT.bgBase) === targetDark)) {
                return prevIdx;
            }
        }

        // 3. Any theme in the same family matching target darkness
        for (var j = 0; j < root.themes.length; j++) {
            var famT = root.themes[j];
            if (famT.family === curFam && (!root.isLightColor(famT.bgBase) === targetDark)) {
                return j;
            }
        }

        // 4. Previously used theme of target darkness across any family
        if (prevIdx >= 0 && prevIdx < root.themes.length) {
            var anyPrevT = root.themes[prevIdx];
            if (anyPrevT && (!root.isLightColor(anyPrevT.bgBase) === targetDark)) {
                return prevIdx;
            }
        }

        // 5. Fallback to first matching theme in list
        for (var k = 0; k < root.themes.length; k++) {
            if (!root.isLightColor(root.themes[k].bgBase) === targetDark) {
                return k;
            }
        }
        return 0;
    }

    function toggleDarkLight() {
        var targetDark = !root.isDark;
        root.previewIndex = -1;
        root.previewAccent = "";

        if (root.wallpaperMode && root.wallpaperTheme && root.wallpaperTheme.bgBase) {
            var nextPal = root.transformWallpaperPalette(root.wallpaperTheme, targetDark);
            root.wallpaperTheme = nextPal;
            root.applyTheme(nextPal);
            var harmonizePy = Qt.resolvedUrl("wallpaper-theme/harmonize_palette.py").toString().replace(/^file:\/\//, "");
            var wpJson = Qt.resolvedUrl("wallpaper-theme.json").toString().replace(/^file:\/\//, "");
            var modeArg = targetDark ? "dark" : "light";
            var modeStr = targetDark ? "Dark" : "Light";
            harmonizeModeProc.command = ["sh", "-c",
                'mkdir -p "$HOME/.cache" && printf "%s\\n" "$1" > "$HOME/.cache/.theme_mode"; ' +
                'python3 "$2" "$3" --mode "$4" 2>/dev/null || true',
                "sh", modeStr, harmonizePy, wpJson, modeArg
            ];
            harmonizeModeProc.running = true;
            return;
        }

        var nextIdx = root.findCounterpartThemeIndex(targetDark);
        root.setTheme(nextIdx);
    }

    // Reactive color properties - same API as before
    readonly property color bgBase:       current.bgBase
    readonly property color bgSurface:    current.bgSurface
    readonly property color bgHover:      current.bgHover
    readonly property color bgSelected:   current.bgSelected
    readonly property color bgBorder:     current.bgBorder
    readonly property color bgOverlay:    "#88000000"
    readonly property color bgPlayer:     "#2c2c2c"
    readonly property color bgTransparent: "#4b545454"

    readonly property color textPrimary:   current.textPrimary
    readonly property color textSecondary: current.textSecondary
    readonly property color textMuted:     current.textMuted

    property string previewAccent: ""
    property string customAccent: ""

    onCurrentIndexChanged: {
        customAccent = "";
        previewAccent = "";
        if (currentIndex >= 0 && currentIndex < themes.length && themes[currentIndex]) {
            if (isLightColor(themes[currentIndex].bgBase)) {
                lastLightIndex = currentIndex;
            } else {
                lastDarkIndex = currentIndex;
            }
        }
    }

    readonly property color accentPrimary: {
        if (previewAccent !== "") return previewAccent;
        if (previewIndex < 0 && customAccent !== "") return customAccent;
        return current.accentPrimary;
    }
    readonly property color accentCyan:    current.accentCyan
    readonly property color accentGreen:   current.accentGreen
    readonly property color accentOrange:  current.accentOrange
    readonly property color accentRed:     current.accentRed

    function setAccent(colorStr) {
        if (customAccent === colorStr) {
            customAccent = "";
        } else {
            customAccent = colorStr;
        }
        applyHyprlandBorders(current);
        applyHyprlockTheme(current);
    }

    // Semantic aliases
    readonly property color urgencyLow:      textMuted
    readonly property color urgencyNormal:   accentPrimary
    readonly property color urgencyCritical: accentRed
    readonly property color batteryGood:     accentGreen
    readonly property color batteryWarning:  accentOrange
    readonly property color batteryCritical: accentRed

    // Global Typography & Font Configuration
    readonly property string fontsConfigPath: Qt.resolvedUrl("../configs/fonts_config.json").toString().replace(/^file:\/\//, "")
    property bool _fontsLoaded: false

    property string savedFontFamily: "Lato Nerd Font"
    property string savedMonoFont: "JetBrainsMono Nerd Font"
    property string savedLockscreenFont: "JetBrainsMono Nerd Font"
    property string previewFontFamily: ""
    property string previewMonoFont: ""
    property string previewLockscreenFont: ""

    readonly property string fontFamily: previewFontFamily !== "" ? previewFontFamily : (savedFontFamily || "Lato Nerd Font")
    readonly property string monoFont: previewMonoFont !== "" ? previewMonoFont : (savedMonoFont || "JetBrainsMono Nerd Font")
    readonly property string lockscreenFont: previewLockscreenFont !== "" ? previewLockscreenFont : (savedLockscreenFont || monoFont || "JetBrainsMono Nerd Font")

    property real fontScale: 1.0
    property string fontWeight: "normal" // "light", "normal", "medium", "demibold", "bold"
    property bool boldHeadings: true
    property real letterSpacing: 0.0
    property string fontHinting: "default" // "default", "none", "vertical", "full"
    property bool fontAntialiasing: true
    property string fontRenderType: "qt" // "qt" or "native"

    readonly property int fontWeightEnum: {
        switch (root.fontWeight) {
            case "light": return Font.Light;
            case "medium": return Font.Medium;
            case "demibold": return Font.DemiBold;
            case "bold": return Font.Bold;
            default: return Font.Normal;
        }
    }

    readonly property int fontHintingEnum: {
        switch (root.fontHinting) {
            case "none": return Font.PreferNoHinting;
            case "vertical": return Font.PreferVerticalHinting;
            case "full": return Font.PreferFullHinting;
            default: return Font.PreferDefaultHinting;
        }
    }

    readonly property int fontRenderTypeEnum: root.fontRenderType === "native" ? Text.NativeRendering : Text.QtRendering

    function scaledPx(basePx) {
        return Math.max(8, Math.round((Number(basePx) || 12) * root.fontScale));
    }

    function syncApplicationFont() {
        try {
            if (Qt.application && Qt.application.font) {
                Qt.application.font.family = root.fontFamily;
                Qt.application.font.weight = root.fontWeightEnum;
                Qt.application.font.letterSpacing = root.letterSpacing;
                Qt.application.font.hintingPreference = root.fontHintingEnum;
            }
        } catch (e) {}
    }

    onFontFamilyChanged: root.syncApplicationFont()
    onFontWeightEnumChanged: root.syncApplicationFont()
    onLetterSpacingChanged: root.syncApplicationFont()
    onFontHintingEnumChanged: root.syncApplicationFont()

    function setFontFamily(fam) {
        const clean = String(fam || "").trim();
        if (!clean) return;
        root.previewFontFamily = "";
        if (root.savedFontFamily !== clean) {
            root.savedFontFamily = clean;
            root.saveFontsConfig();
        }
    }

    function setMonoFont(fam) {
        const clean = String(fam || "").trim();
        if (!clean) return;
        root.previewMonoFont = "";
        if (root.savedMonoFont !== clean) {
            root.savedMonoFont = clean;
            root.saveFontsConfig();
        }
    }

    function setLockscreenFont(fam) {
        const clean = String(fam || "").trim();
        if (!clean) return;
        root.previewLockscreenFont = "";
        if (root.savedLockscreenFont !== clean) {
            root.savedLockscreenFont = clean;
            root.saveFontsConfig();
        }
    }

    function setFontPairing(primaryFam, monoFam, lockFam) {
        const pClean = String(primaryFam || "").trim();
        const mClean = String(monoFam || "").trim();
        const lClean = String(lockFam !== undefined ? lockFam : (monoFam || "")).trim();
        root.previewFontFamily = "";
        root.previewMonoFont = "";
        root.previewLockscreenFont = "";
        let changed = false;
        if (pClean && root.savedFontFamily !== pClean) {
            root.savedFontFamily = pClean;
            changed = true;
        }
        if (mClean && root.savedMonoFont !== mClean) {
            root.savedMonoFont = mClean;
            changed = true;
        }
        if (lClean && root.savedLockscreenFont !== lClean) {
            root.savedLockscreenFont = lClean;
            changed = true;
        }
        if (changed) root.saveFontsConfig();
    }

    function setFontScale(val) {
        const clamped = Math.round(Math.max(0.85, Math.min(1.25, Number(val) || 1.0)) * 100) / 100;
        if (Math.abs(root.fontScale - clamped) > 0.001) {
            root.fontScale = clamped;
            fontsSaveDebounce.restart();
        }
    }

    function setFontWeight(w) {
        const clean = String(w || "normal").toLowerCase();
        if (["light", "normal", "medium", "demibold", "bold"].indexOf(clean) !== -1) {
            if (root.fontWeight !== clean) {
                root.fontWeight = clean;
                root.saveFontsConfig();
            }
        }
    }

    function setBoldHeadings(val) {
        const b = Boolean(val);
        if (root.boldHeadings !== b) {
            root.boldHeadings = b;
            root.saveFontsConfig();
        }
    }

    function setLetterSpacing(val) {
        const clamped = Math.round(Math.max(-0.5, Math.min(2.0, Number(val) || 0.0)) * 10) / 10;
        if (Math.abs(root.letterSpacing - clamped) > 0.01) {
            root.letterSpacing = clamped;
            fontsSaveDebounce.restart();
        }
    }

    function setFontHinting(h) {
        const clean = String(h || "default").toLowerCase();
        if (["default", "none", "vertical", "full"].indexOf(clean) !== -1) {
            if (root.fontHinting !== clean) {
                root.fontHinting = clean;
                root.saveFontsConfig();
            }
        }
    }

    function setFontAntialiasing(val) {
        const b = Boolean(val);
        if (root.fontAntialiasing !== b) {
            root.fontAntialiasing = b;
            root.saveFontsConfig();
        }
    }

    function setFontRenderType(rt) {
        const clean = String(rt || "qt").toLowerCase() === "native" ? "native" : "qt";
        if (root.fontRenderType !== clean) {
            root.fontRenderType = clean;
            root.saveFontsConfig();
        }
    }

    function resetFontsToDefault() {
        root.previewFontFamily = "";
        root.previewMonoFont = "";
        root.previewLockscreenFont = "";
        root.savedFontFamily = "Lato Nerd Font";
        root.savedMonoFont = "JetBrainsMono Nerd Font";
        root.savedLockscreenFont = "JetBrainsMono Nerd Font";
        root.fontScale = 1.0;
        root.fontWeight = "normal";
        root.boldHeadings = true;
        root.letterSpacing = 0.0;
        root.fontHinting = "default";
        root.fontAntialiasing = true;
        root.fontRenderType = "qt";
        root.saveFontsConfig();
    }

    function applyFontsConfig(cfg) {
        if (!cfg) return;
        if (cfg.fontFamily && String(cfg.fontFamily).trim() !== "")
            root.savedFontFamily = String(cfg.fontFamily).trim();
        if (cfg.monoFont && String(cfg.monoFont).trim() !== "")
            root.savedMonoFont = String(cfg.monoFont).trim();
        if (cfg.lockscreenFont && String(cfg.lockscreenFont).trim() !== "")
            root.savedLockscreenFont = String(cfg.lockscreenFont).trim();
        else if (cfg.monoFont && String(cfg.monoFont).trim() !== "" && root.savedLockscreenFont === "JetBrainsMono Nerd Font")
            root.savedLockscreenFont = String(cfg.monoFont).trim();
        if (cfg.fontScale !== undefined)
            root.fontScale = Math.round(Math.max(0.85, Math.min(1.25, Number(cfg.fontScale) || 1.0)) * 100) / 100;
        if (cfg.fontWeight !== undefined && ["light", "normal", "medium", "demibold", "bold"].indexOf(String(cfg.fontWeight)) !== -1)
            root.fontWeight = String(cfg.fontWeight);
        if (cfg.boldHeadings !== undefined)
            root.boldHeadings = Boolean(cfg.boldHeadings);
        if (cfg.letterSpacing !== undefined)
            root.letterSpacing = Math.round(Math.max(-0.5, Math.min(2.0, Number(cfg.letterSpacing) || 0.0)) * 10) / 10;
        if (cfg.fontHinting !== undefined && ["default", "none", "vertical", "full"].indexOf(String(cfg.fontHinting)) !== -1)
            root.fontHinting = String(cfg.fontHinting);
        if (cfg.fontAntialiasing !== undefined)
            root.fontAntialiasing = Boolean(cfg.fontAntialiasing);
        if (cfg.fontRenderType !== undefined)
            root.fontRenderType = String(cfg.fontRenderType) === "native" ? "native" : "qt";
    }

    Timer {
        id: fontsSaveDebounce
        interval: 250
        repeat: false
        onTriggered: root.saveFontsConfig()
    }

    function saveFontsConfig() {
        if (!root._fontsLoaded) return;
        const data = {
            fontFamily: root.savedFontFamily,
            monoFont: root.savedMonoFont,
            lockscreenFont: root.savedLockscreenFont,
            fontScale: root.fontScale,
            fontWeight: root.fontWeight,
            boldHeadings: root.boldHeadings,
            letterSpacing: root.letterSpacing,
            fontHinting: root.fontHinting,
            fontAntialiasing: root.fontAntialiasing,
            fontRenderType: root.fontRenderType
        };
        const jsonStr = JSON.stringify(data, null, 2);
        saveFontsProc.command = [
            "python3", "-c",
            "import os, sys; p = sys.argv[1]; tmp = p + '.tmp'; open(tmp, 'w', encoding='utf-8').write(sys.argv[2] + '\\n'); os.replace(tmp, p)",
            root.fontsConfigPath,
            jsonStr
        ];
        saveFontsProc.running = true;
    }

    Process { id: saveFontsProc; running: false }

    FileView {
        id: fontsConfigFile
        path: root.fontsConfigPath
        watchChanges: true
        onFileChanged: reload()
        onTextChanged: {
            const raw = fontsConfigFile.text();
            if (!raw) {
                root._fontsLoaded = true;
                return;
            }
            try {
                root.applyFontsConfig(JSON.parse(raw));
            } catch (e) {
                console.error("Failed to parse fonts_config.json:", e);
            } finally {
                root._fontsLoaded = true;
            }
        }
    }

    Component.onCompleted: {
        try {
            const raw = fontsConfigFile.text();
            if (raw && raw.trim().length > 0) {
                root.applyFontsConfig(JSON.parse(raw));
            }
        } catch (e) {}
        root._fontsLoaded = true;
        root.syncApplicationFont();
    }

    function hexToRgba(hex) { return ThemeColorUtils.hexToRgba(hex); }
    function stripHex(hex) { return ThemeColorUtils.stripHex(hex); }

    readonly property string applyThemeScript: Qt.resolvedUrl("scripts/apply_theme.sh").toString().replace(/^file:\/\//, "")

    function applyHyprlockTheme(t) {
        if (!t || !t.bgBase) return;
        var hyprlockConf = ThemeColorUtils.buildHyprlockConf(t, root.accentPrimary);
        hyprlockThemeProc.command = ["bash", root.applyThemeScript, "hyprlock", hyprlockConf];
        hyprlockThemeProc.running = true;
    }

    function applyHyprlandBorders(t) {
        var activeColor1 = hexToRgba(root.accentPrimary);
        var activeColor2 = hexToRgba(t.accentCyan);
        var angle = "45";
        var inactive = hexToRgba(t.bgBorder);
        hyprlandProc.command = ["bash", root.applyThemeScript, "borders", root.configFormat, activeColor1, activeColor2, angle, inactive];
        hyprlandProc.running = true;
    }

    function applyTheme(t) {
        applyKittyTheme(t);
        applySystemColorScheme(!isLightColor(t.bgBase));
        applyHyprlandBorders(t);
        applyHyprlockTheme(t);
    }

    readonly property string themeConfPath: Qt.resolvedUrl("../configs/theme.conf").toString().replace(/^file:\/\//, "")

    function setTheme(index) {
        if (index >= 0 && index < themes.length) {
            const target = themes[index];
            if (target && target.family === "Wallpaper") {
                setWallpaperTheme(target.display || target.key || "");
                return;
            }
            wallpaperMode = false;
            customAccent = "";
            previewAccent = "";
            currentIndex = index;
            saveProc.command = ["sh", "-c", 'printf "%s" "$1" > "$2"', "sh", String(index), root.themeConfPath];
            saveProc.running = true;
            applyTheme(target);
        }
    }

    function setWallpaperTheme(key) {
        if (!wallpaperFeatureEnabled)
            return;
        const map = root.wallpaperThemes || {};
        const k = String(key || "").trim();
        let chosen = (k !== "" && map[k] && map[k].bgBase) ? map[k] : null;
        let resolvedKey = k;
        if (!chosen) {
            const keys = Object.keys(map);
            if (keys.length > 0 && map[keys[0]] && map[keys[0]].bgBase) {
                resolvedKey = keys[0];
                chosen = map[resolvedKey];
            } else if (root.wallpaperTheme && root.wallpaperTheme.bgBase) {
                resolvedKey = root.wallpaperTheme.display || "";
                chosen = root.wallpaperTheme;
            }
        }
        wallpaperMode = true;
        activeWallpaperKey = resolvedKey;
        if (chosen) wallpaperTheme = chosen;
        customAccent = "";
        previewAccent = "";
        const persisted = resolvedKey !== "" ? ("wallpaper:" + resolvedKey) : "wallpaper";
        saveProc.command = ["sh", "-c", 'printf "%s" "$1" > "$2"', "sh", persisted, root.themeConfPath];
        saveProc.running = true;
        if (wallpaperTheme && wallpaperTheme.bgBase)
            applyTheme(wallpaperTheme);
    }

    function setWallpaperMode() {
        setWallpaperTheme(root.activeWallpaperKey || (root.wallpaperTheme && root.wallpaperTheme.display) || "");
    }

    // Regenerate the wallpaper palette from a given image, then switch to wallpaper
    // mode. set.sh writes wallpaper-theme.json, which the FileView below live-reloads
    // and applies. Without an image this is equivalent to setWallpaperMode().
    function setWallpaperFromImage(img) {
        if (!wallpaperFeatureEnabled)
            return;
        if (img && img.length > 0) {
            generateProc.command = ["sh", Qt.resolvedUrl("wallpaper-theme/set.sh").toString().replace(/^file:\/\//, ""), img];
            generateProc.running = true;
        }
        setWallpaperMode();
    }

    function applyKittyTheme(t) {
        var kitty = ThemeColorUtils.buildKittyColors(t, root.accentPrimary);
        kittyProc.command = ["bash", root.applyThemeScript, "kitty", kitty.conf, kitty.args];
        kittyProc.running = true;
    }

    Process { id: saveProc; running: false }
    Process { id: generateProc; running: false }
    Process { id: harmonizeModeProc; running: false }
    Process { id: kittyProc; running: false }
    Process { id: colorSchemeProc; running: false }
    Process { id: hyprlandProc; running: false }
    Process { id: hyprlockThemeProc; running: false }

    // Which hyprland.* is active - hyprland.lua wins exclusively if present, per
    // Hyprland's own startup precedence (see monitor-manager/MonitorService.qml for the twin check).
    Connections {
        target: HyprlandEnv
        function onReadyChanged() {
            if (HyprlandEnv.ready) root.tryLoadTheme();
        }
    }

    Process {
        id: loadProc
        command: ["sh", "-c", 'cat "$1" 2>/dev/null', "sh", root.themeConfPath]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim();
                const isWallpaperConf = (raw === "wallpaper" || raw.indexOf("wallpaper:") === 0);
                if (isWallpaperConf && root.wallpaperFeatureEnabled) {
                    const wpKey = raw.indexOf("wallpaper:") === 0 ? raw.slice("wallpaper:".length).trim() : "";
                    root.wallpaperMode = true;
                    if (wpKey !== "") root.activeWallpaperKey = wpKey;
                    const chosen = (wpKey !== "" && root.wallpaperThemes && root.wallpaperThemes[wpKey] && root.wallpaperThemes[wpKey].bgBase)
                        ? root.wallpaperThemes[wpKey]
                        : root.wallpaperTheme;
                    if (chosen && chosen.bgBase) {
                        root.wallpaperTheme = chosen;
                        root.applyTheme(chosen);
                    } else {
                        // wallpaper-theme.json missing/empty yet - show a visible
                        // default until a wallpaper hook regenerates it (the FileView
                        // re-applies once wallpaperTheme populates).
                        root.applyTheme(root.themes[0]);
                    }
                    return;
                }
                const idx = parseInt(raw);
                if (!isNaN(idx) && idx >= 0 && idx < root.themes.length) {
                    root.wallpaperMode = false;
                    root.currentIndex = idx;
                    root.applyTheme(root.themes[idx]);
                } else if (isWallpaperConf) {
                    // Persisted wallpaper choice but the feature is disabled -
                    // fall back to the curated default.
                    root.wallpaperMode = false;
                    root.applyTheme(root.themes[root.currentIndex]);
                }
            }
        }
    }

    // Live-reloads the wallpaper-generated palette. When in wallpaper mode, a new
    // wallpaper (and a fresh wallpaper-theme.json) repaints the shell instantly.
    FileView {
        id: wallpaperThemeFile
        path: Qt.resolvedUrl("wallpaper-theme.json").toString().replace(/^file:\/\//, "")
        watchChanges: true

        // True only for live, on-disk rewrites (set.sh executed) - not the initial
        // load at startup. A fresh palette means a new wallpaper was set, so we
        // switch the switcher into wallpaper mode rather than just repainting.
        property bool liveChange: false
        onFileChanged: { liveChange = true; reload(); }

        onTextChanged: {
            const raw = wallpaperThemeFile.text();
            if (!raw) return;
            try {
                const parsed = JSON.parse(raw);
                root.wallpaperTheme = parsed;
                if (parsed && parsed.display) root.activeWallpaperKey = String(parsed.display);
                root._rebuildThemes();
                if (wallpaperThemeFile.liveChange && root.wallpaperTheme.bgBase)
                    root.setWallpaperTheme(root.activeWallpaperKey);
                else if (root.wallpaperMode && root.wallpaperTheme.bgBase)
                    root.applyTheme(root.wallpaperTheme);
            } catch (e) {
                console.error("Failed to parse wallpaper-theme.json:", e);
            } finally {
                wallpaperThemeFile.liveChange = false;
            }
        }
    }

    // Live-reloads per-monitor wallpaper themes map (supports 2+ monitors with distinct wallpapers)
    FileView {
        id: wallpaperThemesFile
        path: Qt.resolvedUrl("wallpaper-themes.json").toString().replace(/^file:\/\//, "")
        watchChanges: true
        onFileChanged: reload()
        onTextChanged: {
            const raw = wallpaperThemesFile.text();
            if (!raw) return;
            try {
                const parsed = JSON.parse(raw);
                if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
                    root.wallpaperThemes = parsed;
                    if (root.wallpaperMode && root.activeWallpaperKey && parsed[root.activeWallpaperKey] && parsed[root.activeWallpaperKey].bgBase) {
                        root.wallpaperTheme = parsed[root.activeWallpaperKey];
                        root.applyTheme(root.wallpaperTheme);
                    }
                    root._rebuildThemes();
                }
            } catch (e) {
                console.error("Failed to parse wallpaper-themes.json:", e);
            }
        }
    }

    property var _builtinThemes: [
        {
            name: "Night", family: "Tokyo Night",
            bgBase: "#1a1b26", bgSurface: "#24283b", bgHover: "#1e2235",
            bgSelected: "#283457", bgBorder: "#32364a",
            textPrimary: "#c0caf5", textSecondary: "#a9b1d6", textMuted: "#565f89",
            accentPrimary: "#7aa2f7", accentCyan: "#7dcfff",
            accentGreen: "#9ece6a", accentOrange: "#ff9e64", accentRed: "#f7768e"
        }
    ]
    property var customThemes: []
    property var savedAccents: []

    function addSavedAccent(hex) {
        const clean = normalizeHex(hex);
        if (!clean || !isValidHex(clean)) return;
        const lower = clean.toLowerCase();
        const list = (root.savedAccents || []).filter(c => String(c).toLowerCase() !== lower);
        list.push(lower);
        while (list.length > 12) list.shift();
        root.savedAccents = list;
        savedAccentsStore.scheduleSave();
    }

    function removeSavedAccent(hex) {
        if (!hex) return;
        const lower = String(hex).toLowerCase().substring(0, 7);
        root.savedAccents = (root.savedAccents || []).filter(c => String(c).toLowerCase().substring(0, 7) !== lower);
        savedAccentsStore.scheduleSave();
        if (root.customAccent && String(root.customAccent).toLowerCase().substring(0, 7) === lower) {
            root.setAccent("");
        }
    }

    JsonConfigStore {
        id: savedAccentsStore
        path: Qt.resolvedUrl("custom_accents.json").toString().replace(/^file:\/\//, "")
        serializeFn: () => root.savedAccents
        onConfigLoaded: (parsed) => {
            if (Array.isArray(parsed)) {
                root.savedAccents = parsed.filter(c => typeof c === "string" && root.isValidHex(c));
            }
        }
    }

    function _buildWallpaperThemeEntries() {
        const out = [];
        const map = root.wallpaperThemes || {};
        const keys = Object.keys(map);
        for (let i = 0; i < keys.length; i++) {
            const k = keys[i];
            const entry = map[k];
            if (entry && entry.bgBase) {
                out.push(Object.assign({}, entry, {
                    key: k,
                    display: entry.display || k,
                    family: "Wallpaper",
                    name: entry.name || ("Wallpaper (" + k + ")")
                }));
            }
        }
        if (out.length === 0 && root.wallpaperTheme && root.wallpaperTheme.bgBase) {
            const k = root.wallpaperTheme.display || "all";
            out.push(Object.assign({}, root.wallpaperTheme, {
                key: k,
                display: k,
                family: "Wallpaper",
                name: root.wallpaperTheme.name || "Wallpaper"
            }));
        }
        return out;
    }

    function _rebuildThemes() {
        const activeName = (!root.wallpaperMode && root.currentIndex >= 0 && root.currentIndex < root.themes.length && root.themes[root.currentIndex])
            ? root.themes[root.currentIndex].name
            : "";
        const wpEntries = root.wallpaperFeatureEnabled ? root._buildWallpaperThemeEntries() : [];
        const merged = (root.customThemes || []).concat(root._builtinThemes || []).concat(wpEntries);
        root.themes = merged;
        if (activeName !== "") {
            const idx = merged.findIndex(t => t && t.family !== "Wallpaper" && t.name === activeName);
            if (idx >= 0) root.currentIndex = idx;
        }
    }

    function saveCustomTheme(themeObj, previousName) {
        if (!themeObj || !themeObj.name) return;
        const cleanName = String(themeObj.name).trim();
        if (cleanName === "") return;
        const entry = Object.assign({}, themeObj, { name: cleanName, family: "Custom" });
        const list = (root.customThemes || []).slice();
        const matchName = (previousName && previousName !== "") ? previousName : cleanName;
        const existingIdx = list.findIndex(t => t && t.name.toLowerCase() === matchName.toLowerCase());
        if (existingIdx >= 0) {
            list[existingIdx] = entry;
        } else {
            list.unshift(entry);
        }
        root.customThemes = list;
        customThemesStore.scheduleSave();
        root._rebuildThemes();
        const newIdx = root.themes.findIndex(t => t && t.name === cleanName && t.family === "Custom");
        if (newIdx >= 0) {
            root.setTheme(newIdx);
        }
    }

    function deleteCustomTheme(themeName) {
        if (!themeName) return;
        const wasActive = !root.wallpaperMode && root.themes[root.currentIndex]
            && root.themes[root.currentIndex].name === themeName
            && root.themes[root.currentIndex].family === "Custom";
        root.customThemes = (root.customThemes || []).filter(t => !(t && t.name === themeName));
        customThemesStore.scheduleSave();
        root._rebuildThemes();
        if (wasActive && root.themes.length > 0) {
            root.setTheme(0);
        }
    }

    JsonConfigStore {
        id: customThemesStore
        path: Qt.resolvedUrl("custom_themes.json").toString().replace(/^file:\/\//, "")
        serializeFn: () => root.customThemes
        onConfigLoaded: (parsed) => {
            if (Array.isArray(parsed)) {
                root.customThemes = parsed.filter(t => t && typeof t.name === "string");
                root._rebuildThemes();
            }
        }
    }

    FileView {
        id: themesFile
        path: Qt.resolvedUrl("themes.json").toString().replace(/^file:\/\//, "")
        watchChanges: true
        onFileChanged: reload()
        onTextChanged: {
            const raw = themesFile.text();
            if (!raw) return;
            try {
                root._builtinThemes = JSON.parse(raw);
                root._rebuildThemes();
                root.themesReady = true;
                root.tryLoadTheme();
            } catch (e) {
                console.error("Failed to parse themes.json:", e);
            }
        }
    }

    property var themes: [
        {
            name: "Night", family: "Tokyo Night",
            bgBase: "#1a1b26", bgSurface: "#24283b", bgHover: "#1e2235",
            bgSelected: "#283457", bgBorder: "#32364a",
            textPrimary: "#c0caf5", textSecondary: "#a9b1d6", textMuted: "#565f89",
            accentPrimary: "#7aa2f7", accentCyan: "#7dcfff",
            accentGreen: "#9ece6a", accentOrange: "#ff9e64", accentRed: "#f7768e"
        }
    ]
}
