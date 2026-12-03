import QtQuick

// Shared hover/pin state machine for bar widgets that host content inside SharedInfoPopup.
Item {
    id: provider

    visible: false
    width: 0
    height: 0

    property Item target: null
    property var barItem: null
    property var hostRoot: null
    property bool hovered: false
    property bool pinned: false
    property bool effectiveHovered: false
    readonly property bool isSharedCardHovered: Boolean(
        barItem && barItem.activeInfoProvider === provider && barItem.sharedInfoPopup && barItem.sharedInfoPopup.cardHovered
    )
    readonly property bool isDetailsActive: effectiveHovered || pinned || isSharedCardHovered

    property var theme: hostRoot ? hostRoot.theme : ({})
    property string font: hostRoot ? hostRoot.font : "Lato Nerd Font"
    property string title: ""
    property string icon: ""
    property color accent: (theme && theme.accentPrimary) ? theme.accentPrimary : "#7aa2f7"
    property bool hideHeader: true
    property int preferredWidth: 264
    property int preferredHeight: 0
    property var rows: []
    property Component contentComponent: null

    signal activated()

    Timer {
        id: closeTimer
        interval: 150
        onTriggered: {
            if (!provider.hovered && !provider.isSharedCardHovered) {
                provider.effectiveHovered = false;
                if (provider.barItem && provider.barItem.activeInfoProvider === provider && !provider.pinned) {
                    provider.barItem.activeInfoProvider = null;
                }
            }
        }
    }

    onHoveredChanged: {
        if (hovered) {
            if (barItem && barItem.activeInfoProvider && barItem.activeInfoProvider !== provider && barItem.activeInfoProvider.pinned)
                return;
            closeTimer.stop();
            effectiveHovered = true;
            if (barItem) barItem.activeInfoProvider = provider;
            provider.activated();
        } else if (!isSharedCardHovered) {
            closeTimer.restart();
        }
    }

    onIsSharedCardHoveredChanged: {
        if (isSharedCardHovered) {
            closeTimer.stop();
            effectiveHovered = true;
        } else if (!hovered) {
            closeTimer.restart();
        }
    }

    onPinnedChanged: {
        if (pinned) {
            if (barItem) {
                const other = barItem.activeInfoProvider;
                if (other && other !== provider && other.target && other.target.isPinned !== undefined) {
                    other.target.isPinned = false;
                }
                barItem.activeInfoProvider = provider;
            }
            provider.activated();
        } else if (!hovered && !isSharedCardHovered && barItem && barItem.activeInfoProvider === provider) {
            barItem.activeInfoProvider = null;
        }
    }

    Component.onDestruction: {
        if (barItem && barItem.activeInfoProvider === provider) {
            barItem.activeInfoProvider = null;
        }
    }
}
