import Quickshell
import ".."
import QtQuick
import QtQuick.Layouts
import "../../Settings/Components/Common"

        RowLayout {
  id: headerRoot
  required property var hostRoot
  required property var searchInputRef
          Layout.fillWidth: true
          Layout.preferredHeight: 28
          spacing: 10

          // Title / Back toggle
          RowLayout {
            spacing: hostRoot.browsingFolders ? 8 : 0
            Behavior on spacing { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

            Item {
              Layout.preferredWidth: hostRoot.browsingFolders ? backBtn.implicitWidth : 0
              Layout.preferredHeight: 28
              Layout.alignment: Qt.AlignVCenter
              opacity: hostRoot.browsingFolders ? 1.0 : 0.0
              visible: Layout.preferredWidth > 0.5 || opacity > 0.01
              clip: true

              Behavior on Layout.preferredWidth { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
              Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

              ActionButton {
                id: backBtn
                anchors.verticalCenter: parent.verticalCenter
                iconText: "󰁍"
                btnHeight: 28
                enabled: hostRoot.browsingFolders
                Accessible.role: Accessible.Button
                Accessible.name: "Back to wallpapers"
                onClicked: {
                  hostRoot.browsingFolders = false;
                  searchInputRef.forceActiveFocus();
                }
              }
            }

            Text {
              text: hostRoot.browsingFolders ? "Browse Folders" : "Wallpapers"
              color: hostRoot.theme.accentPrimary
              font.pixelSize: 15
              font.family: hostRoot.font
              font.bold: true
              Layout.alignment: Qt.AlignVCenter

              Behavior on color { ColorAnimation { duration: 150 } }
            }
          }

          Item { Layout.fillWidth: true }

          // Status info
          Text {
            opacity: hostRoot.browsingFolders ? 0.0 : 1.0
            visible: opacity > 0.01
            text: WallpaperService.generatingTheme
              ? "Generating wallust palette..."
              : hostRoot.filteredWallpapers.length + " images"
            color: WallpaperService.generatingTheme ? hostRoot.theme.accentPrimary : hostRoot.theme.textMuted
            font.pixelSize: 11
            font.family: hostRoot.font
            Layout.alignment: Qt.AlignVCenter

            Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
          }

          // Header action button (Folders toggle, hidden while browsing since Back is shown)
          Item {
            Layout.preferredWidth: hostRoot.browsingFolders ? 0 : 24
            Layout.preferredHeight: 24
            Layout.alignment: Qt.AlignVCenter
            opacity: hostRoot.browsingFolders ? 0.0 : 1.0
            visible: Layout.preferredWidth > 0.5 || opacity > 0.01
            clip: true

            Behavior on Layout.preferredWidth { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

            MiniIconButton {
              anchors.centerIn: parent
              iconText: "+"
              btnEnabled: !hostRoot.browsingFolders
              Accessible.role: Accessible.Button
              Accessible.name: "Open built-in folder browser"
              onClicked: {
                hostRoot.browsingFolders = true;
                WallpaperService.loadBrowseEntries();
              }
            }
          }
          
          // Refresh button
          MiniIconButton {
            iconText: "󰑐"
            Accessible.role: Accessible.Button
            Accessible.name: "Refresh wallpaper list"
            onClicked: WallpaperService.rescan()
          }
        }
