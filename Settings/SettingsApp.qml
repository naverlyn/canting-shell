import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "../ThemeSwitcher"
import "./Components"
import "./Components/Common"

Scope {
    id: root
    property var theme: Theme
    property string font: (root.theme && root.theme.fontFamily) ? root.theme.fontFamily : "Lato Nerd Font"
    
    // UI state: 0..23 existing, 24: Storage & Disks, 25: Ethernet & VPN, 26: Users & Profile, 27: System Updates, 28: Screenshots & Recording
    property int currentTab: 0
    property var tabs: ["Wi-Fi", "Bluetooth", "Sound", "Notifications", "Power", "Mouse", "Keyboard", "Applications", "Display", "Appearance", "Bar Settings", "About", "Lock Screen", "Animations", "Hyprland Settings", "Wallpaper", "On-Screen Display", "Control Center", "Backup & Restore", "App Launcher", "Autostart", "Clipboard", "Fonts", "Date & Time", "Storage & Disks", "Ethernet & VPN", "Users & Profile", "System Updates", "Screenshots & Recording"]
    property var tabIcons: ["󰖩", "󰂯", "󰕾", "󰂚", "󰐥", "󰍽", "󰌌", "󰵆", "󰍹", "󰏘", "󰮲", "", "󰌾", "󰑈", "", "󰸉", "󰍹", "󰕮", "󰁯", "󰀻", "󰐊", "󰅌", "󰛖", "󰥔", "󰋊", "󰈀", "󰀄", "󰚰", "󰄄"]

    property var sections: [
        {
            category: "System",
            items: [
                { id: "wifi", name: "Wi-Fi", icon: "󰖩", pageIndex: 0 },
                { id: "network", name: "Ethernet & VPN", icon: "󰈀", pageIndex: 25 },
                { id: "bluetooth", name: "Bluetooth", icon: "󰂯", pageIndex: 1 },
                { id: "sound", name: "Sound", icon: "󰕾", pageIndex: 2 },
                { id: "power", name: "Power", icon: "󰐥", pageIndex: 4 },
                { id: "storage", name: "Storage & Disks", icon: "󰋊", pageIndex: 24 },
                { id: "datetime", name: "Date & Time", icon: "󰥔", pageIndex: 23 },
                { id: "users", name: "Users & Profile", icon: "󰀄", pageIndex: 26 },
                { id: "updates", name: "System Updates", icon: "󰚰", pageIndex: 27 }
            ]
        },
        {
            category: "Hardware",
            items: [
                { id: "display", name: "Display", icon: "󰍹", pageIndex: 8 },
                { id: "mouse", name: "Mouse & Touchpad", icon: "󰍽", pageIndex: 5 },
                { id: "keyboard", name: "Keyboard", icon: "󰌌", pageIndex: 6 },
                { id: "apps", name: "Applications", icon: "󰵆", pageIndex: 7 }
            ]
        },
        {
            category: "Hyprland",
            items: [
                { id: "hyprland", name: "Hyprland Settings", icon: "", pageIndex: 14 },
                { id: "animations", name: "Animations", icon: "󰑈", pageIndex: 13 },
                { id: "autostart", name: "Autostart", icon: "󰐊", pageIndex: 20 }
            ]
        },
        {
            category: "Quickshell",
            items: [
                { id: "lockscreen", name: "Lock Screen", icon: "󰌾", pageIndex: 12 },
                { id: "bar", name: "Bar Settings", icon: "󰮲", pageIndex: 10 },
                { id: "applauncher", name: "App Launcher", icon: "󰀻", pageIndex: 19 },
                { id: "clipboard", name: "Clipboard", icon: "󰅌", pageIndex: 21 },
                { id: "controlcenter", name: "Control Center", icon: "󰕮", pageIndex: 17 },
                { id: "appearance", name: "Appearance", icon: "󰏘", pageIndex: 9 },
                { id: "fonts", name: "Fonts", icon: "󰛖", pageIndex: 22 },
                { id: "wallpaper", name: "Wallpaper", icon: "󰸉", pageIndex: 15 },
                { id: "notifications", name: "Notifications", icon: "󰂚", pageIndex: 3 },
                { id: "osd", name: "On-Screen Display", icon: "󰍹", pageIndex: 16 },
                { id: "screenshots", name: "Screenshots & Recording", icon: "󰄄", pageIndex: 28 },
                { id: "backup", name: "Backup & Restore", icon: "󰁯", pageIndex: 18 }
            ]
        },
        {
            category: "About",
            items: [
                { id: "about", name: "About", icon: "", pageIndex: 11 }
            ]
        }
    ]

    onCurrentTabChanged: {
        if (root.theme) {
            root.theme.previewIndex = -1;
            root.theme.previewAccent = "";
            root.theme.previewFontFamily = "";
            root.theme.previewMonoFont = "";
        }
    }

    property bool windowActive: false
    property bool windowMounted: false

    function openSettings() {
        closeTimer.stop();
        root.windowMounted = true;
        Qt.callLater(() => {
            root.windowActive = true;
            if (settingsWinLoader.item && settingsWinLoader.item.winCardRef) {
                settingsWinLoader.item.winCardRef.forceActiveFocus();
            }
        });
    }

    function closeSettings() {
        root.windowActive = false;
        closeTimer.restart();
    }

    Timer {
        id: closeTimer
        interval: 180
        repeat: false
        onTriggered: {
            root.windowMounted = false;
            Qt.callLater(() => gc());
        }
    }

    IpcHandler {
        target: "settings"
        function toggle() {
            if (root.windowMounted && root.windowActive) {
                root.closeSettings();
            } else {
                root.openSettings();
            }
        }
        function open(tabName: string) {
            if (tabName !== undefined && tabName !== "") {
                let target = String(tabName).toLowerCase().trim();
                for (let s = 0; s < root.sections.length; s++) {
                    for (let i = 0; i < root.sections[s].items.length; i++) {
                        let item = root.sections[s].items[i];
                        if (item.name.toLowerCase().includes(target) || (item.id && item.id.toLowerCase() === target)) {
                            root.currentTab = item.pageIndex;
                            root.openSettings();
                            return;
                        }
                    }
                }
            }
            root.openSettings();
        }
    }

    Loader {
        id: settingsWinLoader
        active: root.windowMounted
        sourceComponent: Component {
    PanelWindow {
        id: settingsWindow
        property alias winCardRef: winCard
        visible: true
        focusable: true
        color: "transparent"

        Component.onDestruction: {
            if (root.theme) {
                root.theme.previewIndex = -1;
                root.theme.previewAccent = "";
                root.theme.previewFontFamily = "";
                root.theme.previewMonoFont = "";
            }
        }

        onVisibleChanged: {
            if (!visible && root.theme) {
                root.theme.previewIndex = -1;
                root.theme.previewAccent = "";
                root.theme.previewFontFamily = "";
                root.theme.previewMonoFont = "";
            }
            if (visible) {
                winCard.forceActiveFocus();
            }
        }

        Shortcut {
            sequence: "Escape"
            context: Qt.WindowShortcut
            enabled: settingsWindow.visible
            onActivated: root.closeSettings()
        }

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        WlrLayershell.namespace: "quickshell-settings"

        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        mask: Region {
            item: winHitRegion
        }

        Item {
            id: winHitRegion
            x: Math.max(0, winCard.x - 6)
            y: Math.max(0, winCard.y - 6)
            width: winCard.width + 12
            height: winCard.height + 12
        }

        // Floating Draggable & Resizable Window Card
        Rectangle {
            id: winCard
            readonly property bool isSettingsWinCard: true
            width: 1180
            height: 760
            x: Math.max(10, (settingsWindow.width - width) / 2)
            y: Math.max(10, (settingsWindow.height - height) / 2)
            radius: 14
            color: root.theme.bgBase
            border.color: root.theme.bgBorder
            border.width: 1
            opacity: root.windowActive ? 1.0 : 0.0
            scale: root.windowActive ? 1.0 : 0.96

            Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

            focus: true
            Keys.onEscapePressed: (event) => {
                root.closeSettings();
                event.accepted = true;
            }

            readonly property int minWidth: 880
            readonly property int minHeight: 560
            property int sidebarWidth: 240

            // Absorb clicks on background
            MouseArea { anchors.fill: parent }

            // Drag Header Area
            MouseArea {
                id: dragHeader
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 48
                cursorShape: Qt.OpenHandCursor
                property point dragStart

                onPressed: (mouse) => {
                    dragStart = Qt.point(mouse.x, mouse.y);
                    cursorShape = Qt.ClosedHandCursor;
                }
                onReleased: cursorShape = Qt.OpenHandCursor
                onPositionChanged: (mouse) => {
                    if (pressed) {
                        let dx = mouse.x - dragStart.x;
                        let dy = mouse.y - dragStart.y;
                        winCard.x = Math.max(0, Math.min(settingsWindow.width - winCard.width, winCard.x + dx));
                        winCard.y = Math.max(0, Math.min(settingsWindow.height - winCard.height, winCard.y + dy));
                    }
                }
            }

            RowLayout {
                anchors.fill: parent
                spacing: 0

                // Sidebar
                // Sidebar
                SettingsSidebar {
                    id: sidebarRect
                    hostApp: root
                    hostWindow: settingsWindow
                    winCard: winCard
                }

                // Main Content Area with Close Button & Smooth Tab Animations
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    // Close Button in Top Right
                    Rectangle {
                        z: 99
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: 10
                        anchors.rightMargin: 14
                        width: 32
                        height: 32
                        radius: 16
                        color: closeMouse.containsMouse ? Style.withAlpha(root.theme.accentRed, 0.14) : "transparent"

                        Behavior on color { ColorAnimation { duration: 150 } }

                        Text {
                            anchors.centerIn: parent
                            text: "󰅖"
                            font.family: root.font
                            font.pixelSize: Style.px(15)
                            color: closeMouse.containsMouse ? root.theme.accentRed : root.theme.textMuted

                            Behavior on color { ColorAnimation { duration: 150 } }
                        }

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.closeSettings()
                        }
                    }


                    // 0: Wi-Fi
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 0
                        pageComponent: WifiSettings { theme: root.theme; font: root.font }
                    }

                    // 1: Bluetooth
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 1
                        pageComponent: BluetoothSettings { theme: root.theme; font: root.font }
                    }

                    // 2: Sound
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 2
                        pageComponent: SoundSettings { theme: root.theme; font: root.font }
                    }

                    // 3: Notifications
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 3
                        pageComponent: NotificationSettings { theme: root.theme; font: root.font }
                    }

                    // 4: Power
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 4
                        pageComponent: PowerSettings { theme: root.theme; font: root.font }
                    }

                    // 5: Mouse & Touchpad
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 5
                        pageComponent: MouseSettings { theme: root.theme; font: root.font }
                    }

                    // 6: Keyboard
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 6
                        pageComponent: KeyboardSettings { theme: root.theme; font: root.font }
                    }

                    // 7: Default Applications
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 7
                        pageComponent: DefaultAppsSettings { theme: root.theme; font: root.font }
                    }

                    // 8: Display
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 8
                        pageComponent: DisplaySettings { theme: root.theme; font: root.font }
                    }

                    // 9: Appearance
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 9
                        pageComponent: AppearanceSettings { theme: root.theme; font: root.font }
                    }

                    // 10: Bar Settings
                    SettingsPageContainer {
                        id: barSettingsPageLoader
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 10
                        pageComponent: BarSettings { theme: root.theme; font: root.font }
                    }

                    // 11: About
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 11
                        pageComponent: AboutSettings { theme: root.theme; font: root.font }
                    }

                    // 12: Lock Screen
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 12
                        pageComponent: LockscreenSettings { theme: root.theme; font: root.font }
                    }

                    // 13: Animations
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 13
                        pageComponent: AnimationSettings { theme: root.theme; font: root.font }
                    }

                    // 14: Hyprland Settings
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 14
                        pageComponent: HyprlandSettings { theme: root.theme; font: root.font }
                    }

                    // 15: Wallpaper
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 15
                        pageComponent: WallpaperSettings { theme: root.theme; font: root.font }
                    }

                    // 16: On-Screen Display (OSD)
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 16
                        pageComponent: OSDSettings { theme: root.theme; font: root.font }
                    }

                    // 17: Control Center
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 17
                        pageComponent: ControlCenterSettings { theme: root.theme; font: root.font }
                    }

                    // 18: Backup & Restore
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 18
                        pageComponent: BackupRestoreSettings { theme: root.theme; font: root.font }
                    }

                    // 19: App Launcher
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 19
                        pageComponent: AppLauncherSettings { theme: root.theme; font: root.font }
                    }

                    // 20: Autostart Applications & Daemons
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 20
                        pageComponent: AutostartSettings { theme: root.theme; font: root.font }
                    }

                    // 21: Clipboard Manager
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 21
                        pageComponent: ClipboardSettings { theme: root.theme; font: root.font }
                    }

                    // 22: Fonts & Typography
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 22
                        pageComponent: FontSettings { theme: root.theme; font: root.font }
                    }

                    // 23: Date & Time
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 23
                        pageComponent: DateTimeSettings { theme: root.theme; font: root.font }
                    }

                    // 24: Storage & Disks
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 24
                        pageComponent: StorageSettings { theme: root.theme; font: root.font }
                    }

                    // 25: Ethernet & VPN
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 25
                        pageComponent: NetworkSettings { theme: root.theme; font: root.font }
                    }

                    // 26: Users & Profile
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 26
                        pageComponent: UserSettings { theme: root.theme; font: root.font }
                    }

                    // 27: System Updates
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 27
                        pageComponent: UpdatesSettings { theme: root.theme; font: root.font }
                    }

                    // 28: Screenshots & Recording
                    SettingsPageContainer {
                        hostApp: root
                        hostWindow: settingsWindow
                        pageIndex: 28
                        pageComponent: ScreenshotSettings { theme: root.theme; font: root.font }
                    }

                    Connections {
                        target: Style
                        function onToast(msg) {
                            globalToastBanner.show(msg, false);
                        }
                        function onToastStatus(msg, warn) {
                            globalToastBanner.show(msg, warn);
                        }
                    }

                    ToastBanner {
                        id: globalToastBanner
                        anchors.bottomMargin: 28
                        durationMs: 2600
                    }
                }
            }

            // 8-Direction Window Resize Handles
            SettingsResizeHandles {
                winCard: winCard
            }
        }
    }
        }
    }
}
