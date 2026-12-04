import QtQuick
import QtQuick.Layouts
import "../Common"

SettingsModal {
    id: cropModal
    modalWidth: 380
    modalPadding: 18
    contentSpacing: 14

    property string imagePath: ""
    property real zoom: 1.0
    property real panX: 0.0
    property real panY: 0.0

    signal cropApplied(string path, real cx, real cy, real zoom)

    readonly property int stageSize: 260
    readonly property real imgAspect: (previewImg.implicitWidth > 0 && previewImg.implicitHeight > 0)
        ? (previewImg.implicitWidth / previewImg.implicitHeight)
        : 1.0
    readonly property real baseW: imgAspect >= 1.0 ? stageSize * imgAspect : stageSize
    readonly property real baseH: imgAspect >= 1.0 ? stageSize : stageSize / imgAspect
    readonly property real dispW: baseW * zoom
    readonly property real dispH: baseH * zoom
    readonly property real maxPanX: Math.max(0, (dispW - stageSize) / 2.0)
    readonly property real maxPanY: Math.max(0, (dispH - stageSize) / 2.0)

    function openForImage(path) {
        imagePath = path;
        zoom = 1.0;
        panX = 0.0;
        panY = 0.0;
        open();
    }

    function clampPan() {
        panX = Math.max(-maxPanX, Math.min(maxPanX, panX));
        panY = Math.max(-maxPanY, Math.min(maxPanY, panY));
    }

    onZoomChanged: clampPan()

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Text {
            text: "Crop Profile Avatar"
            font.family: Style.font
            font.pixelSize: Style.px(16)
            font.bold: Style.boldHeadings
            color: Style.theme.textPrimary
        }

        Text {
            text: "Drag to reposition and scroll or slide to zoom"
            font.family: Style.font
            font.pixelSize: Style.px(11)
            color: Style.theme.textSecondary
        }
    }

    // Interactive Crop Stage
    Rectangle {
        Layout.alignment: Qt.AlignHCenter
        width: cropModal.stageSize
        height: cropModal.stageSize
        radius: 12
        color: Style.theme.bgBase
        border.color: Style.theme.bgBorder
        border.width: 1
        clip: true

        Image {
            id: previewImg
            source: cropModal.imagePath !== "" ? ("file://" + cropModal.imagePath) : ""
            width: cropModal.dispW
            height: cropModal.dispH
            x: (cropModal.stageSize - width) / 2.0 + cropModal.panX
            y: (cropModal.stageSize - height) / 2.0 + cropModal.panY
            fillMode: Image.Stretch
            smooth: true
            cache: false
            onStatusChanged: {
                if (status === Image.Ready) cropModal.clampPan();
            }
        }

        // Circular cutout vignette + accent ring
        Canvas {
            id: cutoutOverlay
            anchors.fill: parent
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.save();
                ctx.fillStyle = "rgba(0, 0, 0, 0.56)";
                ctx.fillRect(0, 0, width, height);
                ctx.globalCompositeOperation = "destination-out";
                ctx.beginPath();
                ctx.arc(width / 2, height / 2, (width / 2) - 6, 0, Math.PI * 2);
                ctx.fill();
                ctx.restore();
            }
            Component.onCompleted: requestPaint()
        }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 12
            height: parent.height - 12
            radius: width / 2
            color: "transparent"
            border.color: Style.theme.accentPrimary
            border.width: 2
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property real startX: 0
            property real startY: 0
            property real origPanX: 0
            property real origPanY: 0

            onPressed: (mouse) => {
                startX = mouse.x;
                startY = mouse.y;
                origPanX = cropModal.panX;
                origPanY = cropModal.panY;
            }
            onPositionChanged: (mouse) => {
                if (!pressed) return;
                cropModal.panX = origPanX + (mouse.x - startX);
                cropModal.panY = origPanY + (mouse.y - startY);
                cropModal.clampPan();
            }
            onWheel: (wheel) => {
                const delta = wheel.angleDelta.y > 0 ? 0.15 : -0.15;
                cropModal.zoom = Math.max(1.0, Math.min(3.0, cropModal.zoom + delta));
                cropModal.clampPan();
            }
        }
    }

    // Zoom Slider Row
    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Text {
            text: "Zoom"
            font.family: Style.font
            font.pixelSize: Style.px(12)
            font.bold: Style.boldHeadings
            color: Style.theme.textSecondary
        }

        Rectangle {
            id: zoomTrack
            Layout.fillWidth: true
            height: 6
            radius: 3
            color: Style.theme.bgSelected

            readonly property real frac: (cropModal.zoom - 1.0) / 2.0

            Rectangle {
                height: parent.height
                radius: 3
                width: Math.max(0, Math.min(parent.width, parent.width * zoomTrack.frac))
                color: Style.theme.accentPrimary
            }

            Rectangle {
                width: 15
                height: 15
                radius: 7.5
                color: "#ffffff"
                border.color: Style.theme.accentPrimary
                border.width: 3
                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, Math.min(parent.width - width, parent.width * zoomTrack.frac - width / 2))
            }

            MouseArea {
                anchors.fill: parent
                anchors.topMargin: -8
                anchors.bottomMargin: -8
                cursorShape: Qt.PointingHandCursor
                function updateZoom(mx) {
                    const f = Math.max(0, Math.min(1, mx / zoomTrack.width));
                    cropModal.zoom = Math.round((1.0 + f * 2.0) * 100) / 100;
                }
                onPressed: (m) => updateZoom(m.x)
                onPositionChanged: (m) => { if (pressed) updateZoom(m.x); }
            }
        }

        Text {
            text: cropModal.zoom.toFixed(1) + "×"
            font.family: Style.font
            font.pixelSize: Style.px(11)
            font.bold: true
            color: Style.theme.accentPrimary
            Layout.preferredWidth: 34
            horizontalAlignment: Text.AlignRight
        }
    }

    // Footer Buttons
    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        ActionButton {
            label: "Reset"
            btnHeight: 30
            onClicked: {
                cropModal.zoom = 1.0;
                cropModal.panX = 0.0;
                cropModal.panY = 0.0;
            }
        }

        Item { Layout.fillWidth: true }

        ActionButton {
            label: "Cancel"
            btnHeight: 30
            onClicked: cropModal.close()
        }

        ActionButton {
            label: "Apply Avatar"
            btnHeight: 30
            primary: true
            onClicked: {
                const cx = cropModal.dispW > 0 ? (0.5 - cropModal.panX / cropModal.dispW) : 0.5;
                const cy = cropModal.dispH > 0 ? (0.5 - cropModal.panY / cropModal.dispH) : 0.5;
                cropModal.close();
                cropModal.cropApplied(cropModal.imagePath, cx, cy, cropModal.zoom);
            }
        }
    }
}
