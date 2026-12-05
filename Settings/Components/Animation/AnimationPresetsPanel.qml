import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"

ColumnLayout {
    id: self
    required property var root
    Layout.fillWidth: true
    spacing: 10

    // Header & Filters
    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: "Animation Profiles & Presets"
            font.family: root.font
            font.pixelSize: Style.px(14)
            font.bold: true
            color: root.theme.textPrimary
        }

        Text {
            text: "(" + root.filteredPresets.length + " profiles)"
            font.family: root.font
            font.pixelSize: Style.px(11)
            color: root.theme.textMuted
        }

        Item { Layout.fillWidth: true }

        // Search input
        SettingsSearchField {
            Layout.preferredWidth: 190
            implicitHeight: 28
            fontSize: Style.px(11)
            fillColor: root.theme.bgSurface
            theme: root.theme
            font: root.font
            placeholderText: "Search presets..."
            text: root.searchQuery
            onTextEdited: (val) => root.searchQuery = val
        }
    }

    // Sliding Segmented Family Filter Pills
    Rectangle {
        id: animPillTrack
        readonly property int activeIdx: Math.max(0, (root.families || []).indexOf(root.selectedFamily))
        readonly property Item activeItem: animPillRepeater.itemAt(activeIdx)

        height: 28
        implicitWidth: animPillRow.implicitWidth + 6
        radius: 8
        color: root.theme.bgBase
        border.color: root.theme.bgBorder
        border.width: 1
        Layout.alignment: Qt.AlignLeft

        Behavior on color { ColorAnimation { duration: 140 } }
        Behavior on border.color { ColorAnimation { duration: 140 } }

        Rectangle {
            id: animActiveThumb
            y: 3
            height: parent.height - 6
            x: animPillTrack.activeItem ? (animPillRow.x + animPillTrack.activeItem.x) : 3
            width: animPillTrack.activeItem ? animPillTrack.activeItem.width : 0
            visible: width > 0
            radius: 6
            color: root.theme.bgSelected
            border.color: root.theme.accentPrimary
            border.width: 1

            Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 140 } }
            Behavior on border.color { ColorAnimation { duration: 140 } }
        }

        Row {
            id: animPillRow
            x: 3
            y: 3
            height: parent.height - 6
            spacing: 2

            Repeater {
                id: animPillRepeater
                model: root.families

                Rectangle {
                    id: famPill
                    required property var modelData
                    required property int index
                    readonly property bool isSel: root.selectedFamily === modelData

                    height: parent.height
                    implicitWidth: famText.implicitWidth + 16
                    radius: 6
                    color: !isSel && famHover.hovered ? root.theme.bgHover : "transparent"

                    Behavior on color { ColorAnimation { duration: 120 } }

                    HoverHandler { id: famHover }

                    Text {
                        id: famText
                        anchors.centerIn: parent
                        text: famPill.modelData
                        font.family: root.font
                        font.pixelSize: Style.px(10)
                        font.bold: famPill.isSel
                        color: famPill.isSel ? root.theme.accentPrimary : root.theme.textSecondary

                        Behavior on color { ColorAnimation { duration: 120 } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selectedFamily = famPill.modelData
                    }
                }
            }
        }
    }

    Connections {
        target: root
        function onSelectedFamilyChanged() {
            presetsSwitchAnim.restart();
        }
    }

    ParallelAnimation {
        id: presetsSwitchAnim
        NumberAnimation { target: presetsGrid; property: "opacity"; from: 0.25; to: 1.0; duration: 160; easing.type: Easing.OutCubic }
        NumberAnimation { target: presetsSlide; property: "y"; from: 8; to: 0; duration: 180; easing.type: Easing.OutCubic }
    }

    // Presets Grid Layout
    GridLayout {
        id: presetsGrid
        Layout.fillWidth: true
        columns: 2
        rowSpacing: 10
        columnSpacing: 10
        transform: Translate { id: presetsSlide; y: 0 }

        Repeater {
            model: root.filteredPresets

            Rectangle {
                id: presetCard
                required property var modelData
                required property int index

                Layout.fillWidth: true
                height: 84
                radius: 10
                color: modelData.active
                    ? root.theme.bgSelected
                    : (cardMouse.containsMouse ? root.theme.bgHover : root.theme.bgSurface)
                border.color: modelData.active
                    ? root.theme.accentPrimary
                    : (cardMouse.containsMouse ? Qt.rgba(root.theme.accentPrimary.r, root.theme.accentPrimary.g, root.theme.accentPrimary.b, 0.5) : root.theme.bgBorder)
                border.width: modelData.active ? 1.5 : 1

                Behavior on color { ColorAnimation { duration: 140 } }
                Behavior on border.color { ColorAnimation { duration: 140 } }
                Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutQuad } }

                scale: cardMouse.pressed ? 0.98 : 1.0

                // Background card click area
                MouseArea {
                    id: cardMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: presetCard.modelData.active ? Qt.ArrowCursor : Qt.PointingHandCursor
                    onClicked: {
                        if (!presetCard.modelData.active) {
                            root.applyPreset(presetCard.modelData.id, presetCard.modelData.displayName);
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12
                    z: 2

                    // Details column
                    ColumnLayout {
                        spacing: 3
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter

                        RowLayout {
                            spacing: 6

                            Text {
                                text: presetCard.modelData.displayName || presetCard.modelData.name
                                font.family: root.font
                                font.pixelSize: Style.px(13)
                                font.bold: true
                                color: presetCard.modelData.active ? root.theme.accentPrimary : root.theme.textPrimary
                                elide: Text.ElideRight
                            }

                            // Family tag
                            Rectangle {
                                height: 16
                                implicitWidth: famTagText.implicitWidth + 8
                                radius: 4
                                color: Qt.rgba(1, 1, 1, 0.06)

                                Text {
                                    id: famTagText
                                    anchors.centerIn: parent
                                    text: presetCard.modelData.family
                                    font.family: root.font
                                    font.pixelSize: Style.px(9)
                                    font.bold: true
                                    color: root.theme.textSecondary
                                }
                            }
                        }

                        Text {
                            text: presetCard.modelData.description || ""
                            font.family: root.font
                            font.pixelSize: Style.px(10)
                            color: root.theme.textSecondary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        // Bezier and rule count pills
                        Row {
                            spacing: 6

                            Text {
                                text: presetCard.modelData.bezierCount + " beziers • " + presetCard.modelData.animCount + " rules"
                                font.family: root.font
                                font.pixelSize: Style.px(9)
                                color: root.theme.textMuted
                            }
                        }
                    }

                    // Action Buttons (Edit + Delete for Custom + Apply / Active)
                    RowLayout {
                        spacing: 6
                        Layout.alignment: Qt.AlignVCenter

                        // Edit button to modify custom or clone built-in presets
                        MiniIconButton {
                            iconText: "󰏫"
                            onClicked: root.editPreset(presetCard.modelData)
                        }

                        // Delete button for user custom profiles
                        MiniIconButton {
                            visible: Boolean(presetCard.modelData.isCustom)
                            iconText: "󰆴"
                            dangerHover: true
                            onClicked: root.deleteCustomPreset(presetCard.modelData.id)
                        }

                        // Apply / Active Button
                        ActionButton {
                            label: presetCard.modelData.active ? "Active" : "Apply"
                            primary: Boolean(presetCard.modelData.active)
                            btnHeight: 28
                            minWidth: 68
                            onClicked: {
                                if (!presetCard.modelData.active) {
                                    root.applyPreset(presetCard.modelData.id, presetCard.modelData.displayName);
                                }
                            }
                        }
                    }
                }
            }
        }

        // Empty state when filter has no results
        Rectangle {
            Layout.columnSpan: 2
            Layout.fillWidth: true
            height: 90
            radius: 10
            visible: root.filteredPresets.length === 0
            color: root.theme.bgSurface
            border.color: root.theme.bgBorder
            border.width: 1

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 4

                Text {
                    text: "No animation profiles match your filter"
                    font.family: root.font
                    font.pixelSize: Style.px(12)
                    font.bold: true
                    color: root.theme.textPrimary
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: root.selectedFamily === "Custom"
                        ? "Click 'New Animation' above to create your own profile"
                        : "Try selecting 'All' or clearing your search query"
                    font.family: root.font
                    font.pixelSize: Style.px(10)
                    color: root.theme.textSecondary
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }
    }
}
