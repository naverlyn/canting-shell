import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

// Standard scrollable Settings page container with consistent ScrollBar and ColumnLayout.
Flickable {
    id: pageFlickable

    property int contentSpacing: Style.sectionSpacing
    property int bottomPadding: 24
    property int rightPadding: 0
    property bool showScrollBar: true
    default property alias content: contentCol.data
    readonly property alias contentColumn: contentCol

    anchors.fill: parent
    contentWidth: width
    contentHeight: contentCol.implicitHeight + bottomPadding
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    ScrollBar.vertical: ScrollBar {
        id: vScroll
        policy: pageFlickable.showScrollBar ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
        visible: pageFlickable.showScrollBar && size < 1.0
        width: 6
        background: Item {}
        contentItem: Rectangle {
            implicitWidth: 4
            radius: 2
            color: vScroll.pressed ? Style.theme.accentPrimary : Style.theme.bgBorder
            opacity: (vScroll.active || vScroll.hovered || vScroll.pressed) ? 0.85 : 0.0
            Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }

    flickableData: [
        ColumnLayout {
            id: contentCol
            width: pageFlickable.width - pageFlickable.rightPadding
            spacing: pageFlickable.contentSpacing
        }
    ]
}
