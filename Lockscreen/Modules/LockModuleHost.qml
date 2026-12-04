import QtQuick
import ".."
import "../../ThemeSwitcher"

Item {
    id: hostRoot

    property var theme: Theme
    property string font: (hostRoot.moduleData && hostRoot.moduleData.fontFamily && hostRoot.moduleData.fontFamily !== "$font" && hostRoot.moduleData.fontFamily !== "")
        ? hostRoot.moduleData.fontFamily
        : ((hostRoot.theme && hostRoot.theme.lockscreenFont)
            ? hostRoot.theme.lockscreenFont
            : ((hostRoot.theme && hostRoot.theme.monoFont) ? hostRoot.theme.monoFont : "JetBrainsMono Nerd Font"))
    property var moduleData: ({})
    property bool previewMode: false
    property bool editorMode: false
    property real scaleFactor: 1.0

    readonly property string modType: (moduleData && moduleData.type) ? moduleData.type : ""

    implicitWidth: loader.item ? loader.item.implicitWidth : 0
    implicitHeight: loader.item ? loader.item.implicitHeight : 0

    Loader {
        id: loader
        anchors.fill: parent
        active: hostRoot.visible && Boolean(hostRoot.moduleData && hostRoot.moduleData.enabled !== false && (hostRoot.editorMode || hostRoot.previewMode || (hostRoot.modType !== "auth" && hostRoot.modType !== "password")))

        sourceComponent: {
            switch(hostRoot.modType) {
                case "clock": return clockComp;
                case "auth": return authComp;
                case "user": return userComp;
                case "password": return passwordComp;
                case "statusInfo": return statusInfoComp;
                case "media": return mediaComp;
                case "notifications":
                case "notification": return notificationsComp;
                case "weather": return weatherComp;
                case "cpu": return cpuComp;
                case "memory": return memoryComp;
                case "disk": return diskComp;
                case "battery": return batteryComp;
                case "systemInfo": return systemInfoComp;
                case "uptime": return uptimeComp;
                case "layout": return layoutComp;
                case "customText": return customTextComp;
                default: return fallbackComp;
            }
        }
    }

    Component {
        id: clockComp
        ClockModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: userComp
        UserProfileModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: passwordComp
        PasswordModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: mediaComp
        MediaModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: notificationsComp
        NotificationModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: weatherComp
        WeatherModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: cpuComp
        CpuModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: memoryComp
        MemoryModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: diskComp
        DiskModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: batteryComp
        BatteryModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: systemInfoComp
        SystemInfoModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: uptimeComp
        UptimeModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: layoutComp
        LayoutModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: customTextComp
        CustomTextModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: authComp
        AuthModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: statusInfoComp
        StatusInfoModule {
            theme: hostRoot.theme
            font: hostRoot.font
            moduleData: hostRoot.moduleData
            previewMode: hostRoot.previewMode
            scaleFactor: hostRoot.scaleFactor
        }
    }

    Component {
        id: fallbackComp
        Text {
            text: hostRoot.moduleData ? (hostRoot.moduleData.name || hostRoot.modType) : ""
            font.family: hostRoot.font
            font.pixelSize: Math.max(9, Math.round(13 * hostRoot.scaleFactor))
            color: hostRoot.theme.textPrimary
        }
    }
}
