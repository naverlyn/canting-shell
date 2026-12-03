import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../../notifications/NotificationPresentation.js" as NotificationPresentation

// Compact lockscreen notification pill / banner view (extracted from NotificationModule.qml).
Rectangle {
    id: pillRoot

    required property var moduleRoot

    function triggerBadgePop() {
        badgePopAnim.restart();
    }

    function triggerTextPop() {
        compactTextPopAnim.restart();
    }

    radius: Math.max(8, Math.round(14 * moduleRoot.scaleFactor))
    color: moduleRoot.showCard
        ? Qt.rgba(moduleRoot.theme.bgSurface.r, moduleRoot.theme.bgSurface.g, moduleRoot.theme.bgSurface.b, 0.82)
        : "transparent"
    border.width: moduleRoot.showCard ? 1 : 0
    border.color: moduleRoot.theme.bgBorder
    clip: true

    RowLayout {
        anchors.fill: parent
        anchors.margins: Math.max(5, Math.round(10 * moduleRoot.scaleFactor))
        spacing: Math.max(5, Math.round(10 * moduleRoot.scaleFactor))

        Rectangle {
            id: compactIconBox
            readonly property var tInfo: moduleRoot.topItem
                ? NotificationPresentation.resolveIconInfo(moduleRoot.topItem.rawItem, moduleRoot.resolveNotifAccent(moduleRoot.topItem), Quickshell, DesktopEntries)
                : ({ themeSrc: "", fileSrc: "", fallbackThemeSrc: "", glyph: "", color: moduleRoot.moduleAccent })
            readonly property bool hasAvatar: !moduleRoot.isDnd && moduleRoot.topItem !== null && compactAvatarImg.status === Image.Ready
            readonly property bool hasRealIcon: hasAvatar || compactThemeIcon.visible || compactFileIcon.visible

            width: Math.max(20, Math.round(40 * moduleRoot.scaleFactor))
            height: width
            radius: Math.max(4, Math.round(8 * moduleRoot.scaleFactor))
            color: hasRealIcon ? "transparent" : Qt.rgba(1, 1, 1, 0.08)

            Image {
                id: compactAvatarImg
                anchors.fill: parent
                source: (!moduleRoot.isDnd && moduleRoot.topItem && moduleRoot.topItem.notifImage) ? moduleRoot.topItem.notifImage : ""
                sourceSize: Qt.size(72, 72)
                cache: false
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                visible: source !== "" && status === Image.Ready
            }

            IconImage {
                id: compactThemeIcon
                anchors.centerIn: parent
                implicitSize: Math.max(12, Math.round(parent.width * 0.75))
                source: (!compactIconBox.hasAvatar && compactIconBox.tInfo.themeSrc) ? compactIconBox.tInfo.themeSrc : ""
                visible: !moduleRoot.isDnd && !compactIconBox.hasAvatar && source !== "" && status === Image.Ready
            }

            Image {
                id: compactFileIcon
                anchors.centerIn: parent
                width: Math.max(12, Math.round(parent.width * 0.75))
                height: width
                sourceSize: Qt.size(64, 64)
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                source: (!compactIconBox.hasAvatar && !compactThemeIcon.visible && compactIconBox.tInfo.fileSrc) ? compactIconBox.tInfo.fileSrc : ""
                visible: !moduleRoot.isDnd && !compactIconBox.hasAvatar && source !== "" && status === Image.Ready
            }

            Text {
                anchors.centerIn: parent
                visible: !compactIconBox.hasRealIcon
                text: moduleRoot.isDnd ? "󰂛" : (moduleRoot.topItem ? moduleRoot.resolveNotifGlyph(moduleRoot.topItem) : "󰂚")
                font.family: moduleRoot.font
                font.pixelSize: Math.max(10, Math.round(18 * moduleRoot.scaleFactor))
                color: moduleRoot.isDnd ? moduleRoot.theme.accentOrange : (moduleRoot.topItem ? moduleRoot.resolveNotifAccent(moduleRoot.topItem) : moduleRoot.moduleAccent)
            }

            Rectangle {
                id: compactUnreadBadge
                visible: moduleRoot.totalCount > 0
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: -2
                width: Math.max(10, Math.round(16 * moduleRoot.scaleFactor))
                height: width
                radius: width / 2
                color: moduleRoot.moduleAccent

                SequentialAnimation {
                    id: badgePopAnim
                    NumberAnimation { target: compactUnreadBadge; property: "scale"; to: 1.25; duration: 130; easing.type: Easing.OutCubic }
                    NumberAnimation { target: compactUnreadBadge; property: "scale"; to: 1.0; duration: 180; easing.type: Easing.OutBack }
                }

                Text {
                    anchors.centerIn: parent
                    text: moduleRoot.totalCount > 9 ? "9+" : String(moduleRoot.totalCount)
                    font.family: moduleRoot.font
                    font.pixelSize: Math.max(6, Math.round(9 * moduleRoot.scaleFactor))
                    font.bold: true
                    color: moduleRoot.theme.bgBase
                }
            }
        }

        ColumnLayout {
            id: compactTextCol
            Layout.fillWidth: true
            spacing: 2

            ParallelAnimation {
                id: compactTextPopAnim
                NumberAnimation { target: compactTextCol; property: "opacity"; from: 0.25; to: 1.0; duration: 220; easing.type: Easing.OutCubic }
                NumberAnimation { target: compactTextCol; property: "Layout.topMargin"; from: 4; to: 0; duration: 220; easing.type: Easing.OutCubic }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    Layout.fillWidth: true
                    text: {
                        if (moduleRoot.isDnd && !moduleRoot.topItem) return "Do Not Disturb";
                        if (!moduleRoot.topItem) return "No Notifications";
                        if (!moduleRoot.showContent) return moduleRoot.topItem.notifAppName;
                        return moduleRoot.topItem.notifSummary || moduleRoot.topItem.notifAppName;
                    }
                    font.family: moduleRoot.font
                    font.pixelSize: Math.max(8, Math.round(12 * moduleRoot.scaleFactor))
                    font.bold: true
                    color: moduleRoot.theme.textPrimary
                    elide: Text.ElideRight
                }

                Text {
                    visible: moduleRoot.topItem !== null
                    text: moduleRoot.topItem ? moduleRoot.topItem.notifTime : ""
                    font.family: moduleRoot.font
                    font.pixelSize: Math.max(6, Math.round(10 * moduleRoot.scaleFactor))
                    color: moduleRoot.theme.textMuted
                }
            }

            Text {
                Layout.fillWidth: true
                text: {
                    if (!moduleRoot.topItem) return moduleRoot.isDnd ? "Alerts silenced on lock screen" : "You're all caught up";
                    if (!moduleRoot.showContent) {
                        return moduleRoot.totalCount === 1 ? "1 unread notification" : (moduleRoot.totalCount + " unread notifications");
                    }
                    return moduleRoot.topItem.notifBody || moduleRoot.topItem.notifAppName;
                }
                font.family: moduleRoot.font
                font.pixelSize: Math.max(7, Math.round(11 * moduleRoot.scaleFactor))
                color: moduleRoot.theme.textSecondary
                elide: Text.ElideRight
            }
        }

        Rectangle {
            visible: moduleRoot.liveHistory.length > 0
            width: Math.max(16, Math.round(24 * moduleRoot.scaleFactor))
            height: width
            radius: width / 2
            color: clearCompactHover.hovered ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
            HoverHandler { id: clearCompactHover }

            Text {
                anchors.centerIn: parent
                text: "󰅖"
                font.family: moduleRoot.font
                font.pixelSize: Math.max(8, Math.round(11 * moduleRoot.scaleFactor))
                color: clearCompactHover.hovered ? moduleRoot.theme.accentRed : moduleRoot.theme.textMuted
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: moduleRoot.clearAll()
            }
        }
    }
}
