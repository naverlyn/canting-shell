import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../Lockscreen"
import "./Common"
import "./Users"

Item {
    id: root
    property var theme: Style.theme
    property string font: Style.font

    property string username: ""
    property string fullName: ""
    property string hostname: ""
    property string shell: ""
    property var availableShells: []
    property string avatarPath: ""
    property real avatarMtime: 0
    property var groups: []
    property bool busy: false

    readonly property string scriptPath: Qt.resolvedUrl("../scripts/manage_user.py").toString().replace(/^file:\/\//, "")

    function refresh() {
        if (statusProc.running) return;
        statusProc.command = ["python3", root.scriptPath, "status"];
        statusProc.running = true;
    }

    function openAvatarPicker() {
        avatarPicker.openPicker("");
    }

    function setAvatarCropped(path, cx, cy, zoom) {
        if (actionProc.running || !path) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "set-avatar", path, String(cx), String(cy), String(zoom)];
        actionProc.running = true;
    }

    function removeAvatar() {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "remove-avatar"];
        actionProc.running = true;
    }

    function setFullName(name) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "set-fullname", name.trim()];
        actionProc.running = true;
    }

    function changePassword() {
        const cmd = "passwd; echo; read -n 1 -s -r -p 'Press any key to close...'";
        Quickshell.execDetached(["kitty", "--title", "Change Password", "-e", "bash", "-c", cmd]);
    }

    function setShell(shPath) {
        if (actionProc.running) return;
        root.busy = true;
        actionProc.command = ["python3", root.scriptPath, "set-shell", shPath];
        actionProc.running = true;
    }

    onVisibleChanged: {
        if (visible) refresh();
    }

    Component.onCompleted: refresh()

    Process {
        id: statusProc
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text.trim() || "{}");
                    if (data.ok) {
                        root.username = data.username || "";
                        root.fullName = data.fullName || "";
                        root.hostname = data.hostname || "";
                        root.shell = data.shell || "";
                        root.availableShells = data.availableShells || [];
                        root.avatarPath = data.avatarPath || "";
                        root.avatarMtime = data.avatarMtime || 0;
                        root.groups = data.groups || [];
                        // Sync live with Lock Screen
                        LockscreenConfig.faceIconPath = root.avatarPath;
                    }
                } catch (e) {}
            }
        }
    }

    Process {
        id: actionProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.busy = false;
                try {
                    const data = JSON.parse(text.trim() || "{}");
                    if (data.ok) Style.notify(data.message || "Profile updated");
                    else Style.notify(data.error || "Update failed", true);
                } catch (e) {}
                root.refresh();
            }
        }
    }

    SettingsScrollPage {
        contentSpacing: 16
        showScrollBar: false

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: "Users & Profile"
                    font.family: Style.font
                    font.pixelSize: Style.px(20)
                    font.bold: Style.boldHeadings
                    color: Style.theme.textPrimary
                }

                Text {
                    text: "Avatar synced to Lock Screen, display name, account password, and login shell"
                    font.family: Style.font
                    font.pixelSize: Style.px(12)
                    color: Style.theme.textSecondary
                }
            }

            Item { Layout.fillWidth: true }
        }

        UserProfileHeroCard { pageRoot: root }
        UserIdentityCard { pageRoot: root }
    }

    FilePickerModal {
        id: avatarPicker
        root: root
        title: "Choose Profile Avatar"
        extensions: [".png", ".jpg", ".jpeg", ".webp"]
        showThumbnails: true
        onFileSelected: (path) => avatarCropModal.openForImage(path)
    }

    UserAvatarCropModal {
        id: avatarCropModal
        onCropApplied: (path, cx, cy, zoom) => root.setAvatarCropped(path, cx, cy, zoom)
    }
}
