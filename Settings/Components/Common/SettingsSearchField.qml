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
    border.color: searchInput.activeFocus ? theme.accentPrimary : theme.bgBorder
    border.width: 1

    Behavior on border.color { ColorAnimation { duration: 150 } }
    Behavior on color { ColorAnimation { duration: 150 } }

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
                visible: searchInput.text.length === 0
            }
        }

        Rectangle {
            id: clearBtn
            visible: searchInput.text.length > 0
            width: 22
            height: 22
            radius: 6
            Layout.alignment: Qt.AlignVCenter
            color: clearHover.hovered ? Style.withAlpha(fieldRoot.theme.textPrimary, 0.08) : "transparent"

            Behavior on color { ColorAnimation { duration: 120 } }

            HoverHandler { id: clearHover }

            Text {
                anchors.centerIn: parent
                text: "󰅖"
                font.family: fieldRoot.font
                font.pixelSize: Style.px(10)
                color: clearHover.hovered ? fieldRoot.theme.textPrimary : fieldRoot.theme.textMuted

                Behavior on color { ColorAnimation { duration: 120 } }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: fieldRoot.clearText()
            }
        }
    }
}
