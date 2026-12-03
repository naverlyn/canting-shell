import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../Common"

// Expandable searchable IANA timezone selector card (Font Browser visual style).
ColumnLayout {
    id: tzSection
    required property var pageRoot

    property bool pickerOpen: false
    property string searchQuery: ""

    readonly property var filteredZones: {
        const list = tzSection.pageRoot.allTimezones || [];
        const q = searchQuery.trim().toLowerCase();
        if (!q) return list;
        return list.filter(z => z.toLowerCase().includes(q));
    }

    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 8

        Text {
            text: "Time Zone"
            font.family: Style.font
            font.pixelSize: Style.px(13)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
            Layout.fillWidth: true
        }

        Text {
            visible: tzSection.pickerOpen
            text: tzSection.filteredZones.length + " matching zones"
            font.family: Style.font
            font.pixelSize: Style.px(11)
            color: Style.theme.textMuted
        }
    }

    SettingsCard {
        padding: 12
        contentSpacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                spacing: 2

                Text {
                    text: "Current Time Zone"
                    font.family: Style.font
                    font.pixelSize: Style.px(13)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                }

                Text {
                    text: (tzSection.pageRoot.timezone || "Unknown") + (tzSection.pageRoot.utcOffset ? (" (" + tzSection.pageRoot.utcOffset + ")") : "")
                    font.family: Style.monoFont
                    font.pixelSize: Style.px(11)
                    color: Style.theme.textSecondary
                }
            }

            Item { Layout.fillWidth: true }

            ActionButton {
                label: tzSection.pickerOpen ? "Close" : "Change Time Zone"
                btnHeight: 32
                onClicked: {
                    tzSection.pickerOpen = !tzSection.pickerOpen;
                    if (tzSection.pickerOpen) {
                        tzSection.pageRoot.ensureTimezonesLoaded();
                        tzSearchInput.forceActiveFocus();
                    }
                }
            }
        }

        AnimatedSection {
            expanded: tzSection.pickerOpen

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10

                RowDivider { sideMargin: 0 }

            // Search Bar
            Rectangle {
                Layout.fillWidth: true
                height: 34
                radius: 8
                color: Style.theme.bgBase
                border.color: tzSearchInput.activeFocus ? Style.theme.accentPrimary : Style.theme.bgBorder
                border.width: tzSearchInput.activeFocus ? 1.5 : 1
                Behavior on border.color { ColorAnimation { duration: Style.animFast } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: "󰍉"
                        font.family: Style.font
                        font.pixelSize: Style.px(13)
                        color: tzSearchInput.activeFocus ? Style.theme.accentPrimary : Style.theme.textMuted
                    }

                    TextInput {
                        id: tzSearchInput
                        Layout.fillWidth: true
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Style.font
                        font.pixelSize: Style.px(12)
                        color: Style.theme.textPrimary
                        clip: true
                        selectByMouse: true
                        text: tzSection.searchQuery
                        onTextChanged: tzSection.searchQuery = text

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            visible: !parent.text && !parent.activeFocus
                            text: "Search timezones (e.g. Asia/Jakarta, America/New_York, UTC)..."
                            font.family: Style.font
                            font.pixelSize: Style.px(12)
                            color: Style.theme.textMuted
                        }
                    }

                    MiniIconButton {
                        visible: tzSearchInput.text.length > 0
                        iconText: "✕"
                        onClicked: tzSearchInput.text = ""
                    }
                }
            }

            // Virtualized Timezone List Well
            Rectangle {
                Layout.fillWidth: true
                height: 240
                radius: 10
                color: Style.theme.bgBase
                border.color: Style.theme.bgBorder
                border.width: 1
                clip: true

                ListView {
                    id: tzListView
                    anchors.fill: parent
                    anchors.margins: 6
                    model: tzSection.filteredZones
                    spacing: 3
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        id: tzScroll
                        policy: ScrollBar.AsNeeded
                        visible: size < 1.0
                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2
                            color: Style.theme.bgBorder
                        }
                    }

                    delegate: Rectangle {
                        id: tzRow
                        required property string modelData
                        readonly property bool isCurrent: modelData === tzSection.pageRoot.timezone

                        width: tzListView.width - (tzScroll.visible ? 8 : 0)
                        height: 34
                        radius: 8
                        color: isCurrent
                            ? Style.withAlpha(Style.theme.accentPrimary, 0.14)
                            : (tzRowHover.hovered ? Style.theme.bgHover : Style.theme.bgSurface)
                        border.color: isCurrent
                            ? Style.theme.accentPrimary
                            : (tzRowHover.hovered ? Style.theme.bgBorder : "transparent")
                        border.width: 1

                        Behavior on color { ColorAnimation { duration: Style.animFast } }
                        Behavior on border.color { ColorAnimation { duration: Style.animFast } }
                        HoverHandler { id: tzRowHover }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8

                            Text {
                                Layout.fillWidth: true
                                text: tzRow.modelData
                                font.family: Style.monoFont
                                font.pixelSize: Style.px(12)
                                font.bold: tzRow.isCurrent
                                color: tzRow.isCurrent ? Style.theme.accentPrimary : Style.theme.textPrimary
                                elide: Text.ElideRight
                            }

                            Text {
                                visible: tzRow.isCurrent
                                text: "Active"
                                font.family: Style.font
                                font.pixelSize: Style.px(11)
                                font.bold: true
                                color: Style.theme.accentPrimary
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                tzSection.pageRoot.setTimezone(tzRow.modelData);
                                tzSection.pickerOpen = false;
                            }
                        }
                    }
                }
            }
            }
        }
    }
}
