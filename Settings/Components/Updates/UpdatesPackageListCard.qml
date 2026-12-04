import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../Common"

ColumnLayout {
    id: pkgSection
    required property var pageRoot
    Layout.fillWidth: true
    spacing: 8

    property string searchQuery: ""

    readonly property var filteredPackages: {
        const q = searchQuery.trim().toLowerCase();
        const list = pageRoot.packages || [];
        if (!q) return list;
        return list.filter(p => (p.name || "").toLowerCase().indexOf(q) !== -1 || (p.source || "").toLowerCase().indexOf(q) !== -1);
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4

        Text {
            text: "Pending Packages"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Item { Layout.fillWidth: true }

        Text {
            text: pkgSection.filteredPackages.length + " packages"
            font.family: Style.font
            font.pixelSize: Style.px(11)
            color: Style.theme.textMuted
        }
    }

    SettingsCard {
        contentPadding: 12
        contentSpacing: 10

        SettingsSearchField {
            visible: (pageRoot.packages || []).length > 0
            Layout.fillWidth: true
            placeholderText: "Filter pending packages (e.g. linux, mesa, aur)..."
            text: pkgSection.searchQuery
            onTextEdited: (val) => pkgSection.searchQuery = val
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: pkgSection.filteredPackages.length === 0 ? 64 : Math.min(340, pkgSection.filteredPackages.length * 44 + 12)
            radius: 10
            color: Style.theme.bgBase
            border.color: Style.theme.bgBorder
            border.width: 1
            clip: true

            ListView {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 4
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: pkgSection.filteredPackages

                ScrollBar.vertical: ScrollBar {
                    id: pkgScroll
                    policy: ScrollBar.AsNeeded
                    visible: size < 1.0
                    width: 6
                    background: Item {}
                    contentItem: Rectangle {
                        implicitWidth: 3
                        radius: 2
                        color: pkgScroll.pressed ? Style.theme.accentPrimary : Style.theme.bgBorder
                        opacity: (pkgScroll.active || pkgScroll.hovered || pkgScroll.pressed) ? 0.85 : 0.0
                        Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    }
                }

                delegate: Rectangle {
                    id: pkgRow
                    required property var modelData
                    width: ListView.view.width
                    height: 40
                    radius: 7
                    color: pkgHov.hovered ? Style.theme.bgHover : "transparent"
                    Behavior on color { ColorAnimation { duration: 120 } }
                    HoverHandler { id: pkgHov }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 10

                        Text {
                            text: pkgRow.modelData.name
                            font.family: Style.font
                            font.pixelSize: Style.px(12)
                            font.bold: true
                            color: Style.theme.textPrimary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: pkgRow.modelData.source === "aur" ? "AUR" : "Repo"
                            font.family: Style.monoFont
                            font.pixelSize: Style.px(10)
                            color: pkgRow.modelData.source === "aur" ? Style.theme.accentOrange : Style.theme.textMuted
                        }

                        Text {
                            text: pkgRow.modelData.oldVer + " → " + pkgRow.modelData.newVer
                            font.family: Style.monoFont
                            font.pixelSize: Style.px(11)
                            color: Style.theme.textSecondary
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: pkgSection.filteredPackages.length === 0
                text: pageRoot.checking
                    ? "Scanning package databases..."
                    : (pageRoot.totalCount === 0 ? "No pending updates." : "No packages match your filter.")
                font.family: Style.font
                font.pixelSize: Style.px(12)
                color: Style.theme.textMuted
            }
        }
    }
}
