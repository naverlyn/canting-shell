import QtQuick
import QtQuick.Layouts

// Standardized search input with leading icon, animated focus border, and clear button.
Rectangle {
    id: fieldRoot

    property string text: ""
    property string placeholderText: "Search..."
    property color fillColor: Style.theme.bgBase
    property int fieldRadius: 8
    property int fontSize: Style.px(12)
    property bool showIcon: true
    property var theme: Style.theme
    property string font: Style.font
    readonly property alias input: searchInput
    readonly property alias activeFocusInput: searchInput.activeFocus

    signal textEdited(string value)
    signal accepted()
    signal cleared()

    function focusInput() {
        searchInput.forceActiveFocus();
    }

    function clearText() {
        if (searchInput.text !== "") {
            searchInput.text = "";
            fieldRoot.text = "";
            fieldRoot.textEdited("");
            fieldRoot.cleared();
        }
    }

    implicitHeight: 34
    radius: fieldRadius
    color: fillColor
    border.color: searchInput.activeFocus
        ? theme.accentPrimary
        : (fieldHover.hovered ? Style.withAlpha(theme.accentPrimary, 0.45) : theme.bgBorder)
    border.width: searchInput.activeFocus ? 2 : 1

    Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
    Behavior on border.width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 150 } }

    HoverHandler { id: fieldHover }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 6
        spacing: 8

        Text {
            visible: fieldRoot.showIcon
            text: "󰍉"
            font.family: fieldRoot.font
            font.pixelSize: Style.px(13)
            color: searchInput.activeFocus ? fieldRoot.theme.accentPrimary : fieldRoot.theme.textMuted
            Layout.alignment: Qt.AlignVCenter

            Behavior on color { ColorAnimation { duration: 150 } }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            TextInput {
                id: searchInput
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                color: fieldRoot.theme.textPrimary
                selectionColor: fieldRoot.theme.accentPrimary
                selectedTextColor: fieldRoot.theme.bgBase
                font.family: fieldRoot.font
                font.pixelSize: fieldRoot.fontSize
                clip: true
                text: fieldRoot.text

                onTextChanged: {
                    if (fieldRoot.text !== text) {
                        fieldRoot.text = text;
                        fieldRoot.textEdited(text);
                    }
                }
                onAccepted: fieldRoot.accepted()
            }

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: fieldRoot.placeholderText
                font.family: fieldRoot.font
                font.pixelSize: fieldRoot.fontSize
                color: fieldRoot.theme.textMuted
                elide: Text.ElideRight
                opacity: searchInput.text.length === 0 ? (searchInput.activeFocus ? 0.45 : 0.75) : 0.0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 140 } }
            }
        }

        MiniIconButton {
            id: clearBtn
            iconText: "󰅖"
            opacity: searchInput.text.length > 0 ? 1.0 : 0.0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: 140 } }
            onClicked: fieldRoot.clearText()
        }
    }
}
