import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../.."
import "../Common"
import ".."

ColumnLayout {
    required property var root
    visible: root.currentSubTab === 1
    Layout.fillWidth: true
    spacing: 16

    /* Corner Rounding Card */
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            spacing: 8
            Text {
                text: "Window Corner Rounding"
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textSecondary
                Layout.minimumWidth: implicitWidth
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: innerCol1.implicitHeight + 8 * 2
            radius: 12
            color: Style.theme.bgSurface
            border.color: Style.theme.bgBorder
            border.width: 1

            ColumnLayout {
                id: innerCol1
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 0
                SettingSliderRow {
                    announce: true
                    title: "Rounding Radius"
                    value: root.decorRounding
                    minVal: 0
                    maxVal: 24
                    unit: "px"
                    presets: [
                        { label: "0px", val: 0 },
                        { label: "6px", val: 6 },
                        { label: "10px", val: 10 },
                        { label: "16px", val: 16 }
                    ]
                    onValueModified: (v) => {
                        root.decorRounding = v;
                        root.setHyprVar("decoration", "rounding", v);
                    }
                }
            }
        }
    }

    /* Opacity & Dimming Card */
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            spacing: 8
            Text {
                text: "Window Opacity & Focus Dimming"
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textSecondary
                Layout.minimumWidth: implicitWidth
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: innerCol2.implicitHeight + 8 * 2
            radius: 12
            color: Style.theme.bgSurface
            border.color: Style.theme.bgBorder
            border.width: 1

            ColumnLayout {
                id: innerCol2
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 0
                SettingSliderRow {
                    announce: true
                    title: "Active Window Opacity"
                    value: root.decorActiveOpacity
                    minVal: 0.50
                    maxVal: 1.00
                    isFloat: true
                    presets: [
                        { label: "85%", val: 0.85 },
                        { label: "90%", val: 0.90 },
                        { label: "95%", val: 0.95 },
                        { label: "100%", val: 1.00 }
                    ]
                    onValueModified: (v) => {
                        root.decorActiveOpacity = v;
                        root.setHyprVar("decoration", "active_opacity", v);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0 }

                SettingSliderRow {
                    announce: true
                    title: "Inactive Window Opacity"
                    value: root.decorInactiveOpacity
                    minVal: 0.50
                    maxVal: 1.00
                    isFloat: true
                    presets: [
                        { label: "75%", val: 0.75 },
                        { label: "80%", val: 0.80 },
                        { label: "90%", val: 0.90 },
                        { label: "100%", val: 1.00 }
                    ]
                    onValueModified: (v) => {
                        root.decorInactiveOpacity = v;
                        root.setHyprVar("decoration", "inactive_opacity", v);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode }

                SettingToggleRow {
                    visible: root.advancedMode
                    announce: true
                    title: "Dim Inactive Windows"
                    checked: root.decorDimInactive
                    onToggled: (val) => {
                        root.decorDimInactive = val;
                        root.setHyprVar("decoration", "dim_inactive", val);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorDimInactive }

                SettingSliderRow {
                    announce: true
                    visible: root.advancedMode && root.decorDimInactive
                    title: "Dim Strength"
                    value: root.decorDimStrength
                    minVal: 0.05
                    maxVal: 0.60
                    isFloat: true
                    presets: [
                        { label: "10%", val: 0.10 },
                        { label: "20%", val: 0.20 },
                        { label: "35%", val: 0.35 }
                    ]
                    onValueModified: (v) => {
                        root.decorDimStrength = v;
                        root.setHyprVar("decoration", "dim_strength", v);
                    }
                }
            }
        }
    }

    /* Background Blur Card */
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            spacing: 8
            Text {
                text: "Window Background Blur"
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textSecondary
                Layout.minimumWidth: implicitWidth
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: innerCol3.implicitHeight + 8 * 2
            radius: 12
            color: Style.theme.bgSurface
            border.color: Style.theme.bgBorder
            border.width: 1

            ColumnLayout {
                id: innerCol3
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 0
                SettingToggleRow {
                    announce: true
                    title: "Enable Window Blur"
                    checked: root.decorBlurEnabled
                    onToggled: (val) => {
                        root.decorBlurEnabled = val;
                        root.setHyprVar("decoration.blur", "enabled", val);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.decorBlurEnabled }

                Item {
                    id: blurVariantRow
                    visible: root.decorBlurEnabled
                    Layout.fillWidth: true
                    height: 44

                    readonly property var variantOptions: [
                        { val: "kawase",       label: "Dual Kawase" },
                        { val: "frost",        label: "Frost" },
                        { val: "acrylic",      label: "Acrylic" },
                        { val: "haze",         label: "Haze" },
                        { val: "aurora",       label: "Aurora" },
                        { val: "prism",        label: "Prism" },
                        { val: "water",        label: "Water" },
                        { val: "ripple",       label: "Ripple" },
                        { val: "drops",        label: "Drops" },
                        { val: "fluid_jar",    label: "Fluid Jar" },
                        { val: "heat_shimmer", label: "Heat Shimmer" }
                    ]
                    readonly property string currentVariantLabel: {
                        const cur = String(root.decorBlurVariant || "kawase").toLowerCase();
                        for (let i = 0; i < variantOptions.length; i++) {
                            if (variantOptions[i].val === cur) return variantOptions[i].label;
                        }
                        return cur;
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12

                        Text {
                            text: "Blur Variant"
                            font.family: Style.font
                            font.pixelSize: Style.px(13)
                            font.bold: Style.boldHeadings
                            font.letterSpacing: Style.letterSpacing
                            font.hintingPreference: Style.fontHintingEnum
                            antialiasing: Style.fontAntialiasing
                            renderType: Style.fontRenderTypeEnum
                            color: Style.theme.textPrimary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            id: blurVarDropdownBtn
                            Layout.preferredWidth: 380
                            implicitWidth: 380
                            height: 32
                            radius: 7
                            color: blurVarPopup.opened
                                ? root.theme.bgSelected
                                : (blurVarHov.hovered ? root.theme.bgHover : root.theme.bgBase)
                            border.color: blurVarPopup.opened ? root.theme.accentPrimary : root.theme.bgBorder
                            border.width: 1
                            Behavior on color { ColorAnimation { duration: 120 } }
                            Behavior on border.color { ColorAnimation { duration: 120 } }

                            HoverHandler { id: blurVarHov }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 8
                                spacing: 6

                                Text {
                                    text: blurVariantRow.currentVariantLabel
                                    font.family: Style.font
                                    font.pixelSize: Style.px(11)
                                    font.bold: blurVarPopup.opened
                                    color: blurVarPopup.opened ? root.theme.accentPrimary : root.theme.textPrimary
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: blurVarPopup.opened ? "󰅃" : "󰅀"
                                    font.family: Style.font
                                    font.pixelSize: Style.px(13)
                                    color: blurVarPopup.opened ? root.theme.accentPrimary : root.theme.textSecondary
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (blurVarPopup.opened) blurVarPopup.close();
                                    else blurVarPopup.open();
                                }
                            }

                            Popup {
                                id: blurVarPopup
                                parent: blurVarDropdownBtn
                                x: 0
                                y: blurVarDropdownBtn.height + 6
                                width: blurVarDropdownBtn.width
                                height: Math.min(280, blurVarCol.implicitHeight + 10)
                                padding: 4
                                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                                enter: Transition {
                                    ParallelAnimation {
                                        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 140; easing.type: Easing.OutCubic }
                                        NumberAnimation { property: "y"; from: blurVarDropdownBtn.height; to: blurVarDropdownBtn.height + 6; duration: 140; easing.type: Easing.OutCubic }
                                    }
                                }
                                exit: Transition {
                                    NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 100 }
                                }

                                background: Rectangle {
                                    radius: 10
                                    color: root.theme.bgSurface
                                    border.color: root.theme.bgBorder
                                    border.width: 1
                                }

                                contentItem: Flickable {
                                    clip: true
                                    contentWidth: width
                                    contentHeight: blurVarCol.implicitHeight
                                    boundsBehavior: Flickable.StopAtBounds

                                    ColumnLayout {
                                        id: blurVarCol
                                        width: parent.width
                                        spacing: 2

                                        Repeater {
                                            model: blurVariantRow.variantOptions
                                            delegate: Rectangle {
                                                required property var modelData
                                                readonly property bool isSel: String(root.decorBlurVariant || "kawase").toLowerCase() === modelData.val
                                                Layout.fillWidth: true
                                                implicitHeight: 30
                                                radius: 6
                                                color: isSel
                                                    ? Style.withAlpha(root.theme.accentPrimary, 0.16)
                                                    : (bvOptHov.hovered ? root.theme.bgHover : "transparent")
                                                Behavior on color { ColorAnimation { duration: 110 } }

                                                HoverHandler { id: bvOptHov }

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.leftMargin: 10
                                                    anchors.rightMargin: 10
                                                    spacing: 6

                                                    Text {
                                                        text: modelData.label
                                                        font.family: Style.font
                                                        font.pixelSize: Style.px(11)
                                                        font.bold: isSel
                                                        color: isSel ? root.theme.accentPrimary : root.theme.textPrimary
                                                        Layout.fillWidth: true
                                                    }

                                                    Text {
                                                        visible: isSel
                                                        text: "󰄬"
                                                        font.family: Style.font
                                                        font.pixelSize: Style.px(12)
                                                        color: root.theme.accentPrimary
                                                    }
                                                }

                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: {
                                                        root.decorBlurVariant = modelData.val;
                                                        root.setHyprVar("decoration.blur", "variant", modelData.val);
                                                        blurVarPopup.close();
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.decorBlurEnabled }

                SettingSliderRow {
                    announce: true
                    visible: root.decorBlurEnabled
                    title: "Blur Size"
                    value: root.decorBlurSize
                    minVal: 1
                    maxVal: 12
                    unit: "px"
                    presets: [
                        { label: "3px", val: 3 },
                        { label: "6px", val: 6 },
                        { label: "9px", val: 9 }
                    ]
                    onValueModified: (v) => {
                        root.decorBlurSize = v;
                        root.setHyprVar("decoration.blur", "size", v);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorBlurEnabled }

                SettingSliderRow {
                    announce: true
                    visible: root.advancedMode && root.decorBlurEnabled
                    title: "Blur Passes"
                    value: root.decorBlurPasses
                    minVal: 1
                    maxVal: 5
                    unit: ""
                    presets: [
                        { label: "2", val: 2 },
                        { label: "3", val: 3 },
                        { label: "4", val: 4 }
                    ]
                    onValueModified: (v) => {
                        root.decorBlurPasses = v;
                        root.setHyprVar("decoration.blur", "passes", v);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorBlurEnabled }

                SettingSliderRow {
                    announce: true
                    visible: root.advancedMode && root.decorBlurEnabled
                    title: "Vibrancy"
                    value: root.decorBlurVibrancy
                    minVal: 0.00
                    maxVal: 1.00
                    isFloat: true
                    presets: [
                        { label: "0%", val: 0.00 },
                        { label: "17%", val: 0.17 },
                        { label: "40%", val: 0.40 }
                    ]
                    onValueModified: (v) => {
                        root.decorBlurVibrancy = v;
                        root.setHyprVar("decoration.blur", "vibrancy", v);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorBlurEnabled }

                SettingSliderRow {
                    announce: true
                    visible: root.advancedMode && root.decorBlurEnabled
                    title: "Brightness"
                    value: root.decorBlurBrightness
                    minVal: 0.20
                    maxVal: 1.50
                    isFloat: true
                    presets: [
                        { label: "60%", val: 0.60 },
                        { label: "82%", val: 0.82 },
                        { label: "100%", val: 1.00 }
                    ]
                    onValueModified: (v) => {
                        root.decorBlurBrightness = v;
                        root.setHyprVar("decoration.blur", "brightness", v);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorBlurEnabled }

                SettingSliderRow {
                    announce: true
                    visible: root.advancedMode && root.decorBlurEnabled
                    title: "Contrast"
                    value: root.decorBlurContrast
                    minVal: 0.40
                    maxVal: 1.60
                    isFloat: true
                    presets: [
                        { label: "80%", val: 0.80 },
                        { label: "89%", val: 0.89 },
                        { label: "110%", val: 1.10 }
                    ]
                    onValueModified: (v) => {
                        root.decorBlurContrast = v;
                        root.setHyprVar("decoration.blur", "contrast", v);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorBlurEnabled }

                SettingSliderRow {
                    announce: true
                    visible: root.advancedMode && root.decorBlurEnabled
                    title: "Noise (Grain)"
                    value: root.decorBlurNoise
                    minVal: 0.00
                    maxVal: 0.20
                    isFloat: true
                    presets: [
                        { label: "0%", val: 0.00 },
                        { label: "1%", val: 0.01 },
                        { label: "5%", val: 0.05 }
                    ]
                    onValueModified: (v) => {
                        root.decorBlurNoise = v;
                        root.setHyprVar("decoration.blur", "noise", v);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorBlurEnabled }

                SettingToggleRow {
                    announce: true
                    visible: root.advancedMode && root.decorBlurEnabled
                    title: "Blur Popups & Menus"
                    checked: root.decorBlurPopups
                    onToggled: (val) => {
                        root.decorBlurPopups = val;
                        root.setHyprVar("decoration.blur", "popups", val);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorBlurEnabled }

                SettingToggleRow {
                    announce: true
                    visible: root.advancedMode && root.decorBlurEnabled
                    title: "X-Ray Mode"
                    checked: root.decorBlurXray
                    onToggled: (val) => {
                        root.decorBlurXray = val;
                        root.setHyprVar("decoration.blur", "xray", val);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorBlurEnabled }

                SettingToggleRow {
                    announce: true
                    visible: root.advancedMode && root.decorBlurEnabled
                    title: "Blur Special Workspace"
                    checked: root.decorBlurSpecial
                    onToggled: (val) => {
                        root.decorBlurSpecial = val;
                        root.setHyprVar("decoration.blur", "special", val);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorBlurEnabled }

                SettingToggleRow {
                    announce: true
                    visible: root.advancedMode && root.decorBlurEnabled
                    title: "Ignore Window Opacity"
                    checked: root.decorBlurIgnoreOpacity
                    onToggled: (val) => {
                        root.decorBlurIgnoreOpacity = val;
                        root.setHyprVar("decoration.blur", "ignore_opacity", val);
                    }
                }
            }
        }
    }

    /* Drop Shadows Card */
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            spacing: 8
            Text {
                text: "Window Drop Shadows"
                font.family: Style.font
                font.pixelSize: Style.px(13)
                font.bold: Style.boldHeadings
                font.letterSpacing: Style.letterSpacing
                font.hintingPreference: Style.fontHintingEnum
                antialiasing: Style.fontAntialiasing
                renderType: Style.fontRenderTypeEnum
                color: Style.theme.textSecondary
                Layout.minimumWidth: implicitWidth
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: innerCol4.implicitHeight + 8 * 2
            radius: 12
            color: Style.theme.bgSurface
            border.color: Style.theme.bgBorder
            border.width: 1

            ColumnLayout {
                id: innerCol4
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 0
                SettingToggleRow {
                    announce: true
                    title: "Enable Window Shadows"
                    checked: root.decorShadowEnabled
                    onToggled: (val) => {
                        root.decorShadowEnabled = val;
                        root.setHyprVar("decoration.shadow", "enabled", val);
                    }
                }

                RowDivider { sideMargin: 0; alpha: 1.0; visible: root.advancedMode && root.decorShadowEnabled }

                SettingSliderRow {
                    announce: true
                    visible: root.advancedMode && root.decorShadowEnabled
                    title: "Shadow Range"
                    value: root.decorShadowRange
                    minVal: 1
                    maxVal: 20
                    unit: "px"
                    presets: [
                        { label: "3px", val: 3 },
                        { label: "6px", val: 6 },
                        { label: "12px", val: 12 }
                    ]
                    onValueModified: (v) => {
                        root.decorShadowRange = v;
                        root.setHyprVar("decoration.shadow", "range", v);
                    }
                }
            }
        }
    }
}
