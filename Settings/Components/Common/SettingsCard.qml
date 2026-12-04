import QtQuick
import QtQuick.Layouts

// Standard surface card used across Settings pages.
Rectangle {
    id: cardRoot

    property int padding: Style.cardPadding
    property int horizontalPadding: padding
    property int verticalPadding: padding
    property int contentSpacing: Style.rowSpacing
    default property alias content: cardLayout.data

    Layout.fillWidth: true
    implicitHeight: cardLayout.implicitHeight + verticalPadding * 2
    radius: Style.cardRadius
    color: Style.theme.bgSurface
    border.color: Style.theme.bgBorder
    border.width: 1

    data: [
        ColumnLayout {
            id: cardLayout
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: cardRoot.horizontalPadding
            anchors.rightMargin: cardRoot.horizontalPadding
            anchors.topMargin: cardRoot.verticalPadding
            spacing: cardRoot.contentSpacing
        }
    ]
}
