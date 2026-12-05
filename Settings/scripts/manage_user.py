#!/usr/bin/env python3
"""Backend helper for Quickshell Users & Profile settings."""

import grp
import json
import os
import pwd
import re
import shutil
import socket
import subprocess
import sys
from pathlib import Path


def get_available_shells(current_shell=""):
    ignored = {"rbash", "git-shell", "systemd-home-fallback-shell", "nologin", "false"}
    by_name = {}
    etc_shells = Path("/etc/shells")
    if etc_shells.exists():
        for line in etc_shells.read_text(errors="ignore").splitlines():
            s = line.strip()
            if not s or s.startswith("#"):
                continue
            if not (os.path.isfile(s) and os.access(s, os.X_OK)):
                continue
            name = os.path.basename(s)
            if name in ignored and s != current_shell:
                continue
            # Prefer current_shell, else prefer /usr/bin/* over /bin/* symlink duplicates
            if name not in by_name:
                by_name[name] = s
            elif s == current_shell or (by_name[name] != current_shell and s.startswith("/usr/bin/")):
                by_name[name] = s
    if current_shell and os.path.basename(current_shell) not in by_name:
        by_name[os.path.basename(current_shell)] = current_shell
    return sorted(by_name.values(), key=lambda p: (0 if p == current_shell else 1, os.path.basename(p)))


def get_status():
    pw = pwd.getpwuid(os.getuid())
    username = pw.pw_name
    full_name = (pw.pw_gecos.split(",")[0] if pw.pw_gecos else "").strip() or username
    shell = pw.pw_shell
    hostname = socket.gethostname()

    home = Path.home()
    face = home / ".face"
    face_icon = home / ".face.icon"
    avatar_path = ""
    avatar_mtime = 0
    if face.exists():
        avatar_path = str(face)
        avatar_mtime = int(face.stat().st_mtime * 1000)
    elif face_icon.exists():
        avatar_path = str(face_icon)
        avatar_mtime = int(face_icon.stat().st_mtime * 1000)

    groups = [g.gr_name for g in grp.getgrall() if username in g.gr_mem]
    try:
        primary_g = grp.getgrgid(pw.pw_gid).gr_name
        if primary_g not in groups:
            groups.insert(0, primary_g)
    except KeyError:
        pass

    return {
        "ok": True,
        "username": username,
        "fullName": full_name,
        "hostname": hostname,
        "shell": shell,
        "availableShells": get_available_shells(shell),
        "avatarPath": avatar_path,
        "avatarMtime": avatar_mtime,
        "groups": groups[:8],
    }


def set_avatar(src_path, cx=0.5, cy=0.5, zoom=1.0):
    src = Path(src_path).expanduser()
    if not src.is_file():
        return {"ok": False, "error": "Selected file does not exist"}
    home = Path.home()
    dst = home / ".face"
    dst_icon = home / ".face.icon"
    try:
        from PIL import Image, ImageOps
        img = ImageOps.exif_transpose(Image.open(src)).convert("RGBA")
        w, h = img.size
        z = max(1.0, min(4.0, float(zoom)))
        side = min(w, h) / z
        center_x = max(side / 2.0, min(w - side / 2.0, float(cx) * w))
        center_y = max(side / 2.0, min(h - side / 2.0, float(cy) * h))
        left = int(round(center_x - side / 2.0))
        top = int(round(center_y - side / 2.0))
        right = int(round(left + side))
        bottom = int(round(top + side))
        cropped = img.crop((max(0, left), max(0, top), min(w, right), min(h, bottom)))
        cropped = cropped.resize((512, 512), Image.Resampling.LANCZOS)
        cropped.save(dst, format="PNG")
        cropped.save(dst_icon, format="PNG")
        return {"ok": True, "avatarPath": str(dst), "message": "Profile avatar cropped and updated"}
    except ImportError:
        shutil.copy2(src, dst)
        shutil.copy2(src, dst_icon)
        return {"ok": True, "avatarPath": str(dst), "message": "Profile avatar updated"}
    except Exception as exc:
        return {"ok": False, "error": str(exc)}


def remove_avatar():
    home = Path.home()
    for p in (home / ".face", home / ".face.icon"):
        try:
            p.unlink(missing_ok=True)
        except OSError:
            pass
    return {"ok": True, "message": "Profile avatar removed"}


def run_pkexec(cmd, ok_msg):
    try:
        res = subprocess.run(["pkexec"] + cmd, capture_output=True, text=True, timeout=30)
        if res.returncode == 0:
            return {"ok": True, "message": ok_msg}
        err = (res.stderr or res.stdout or "Command failed").strip()
        return {"ok": False, "error": err}
    except Exception as exc:
        return {"ok": False, "error": str(exc)}


def main():
    args = sys.argv[1:]
    cmd = args[0] if args else "status"
    username = pwd.getpwuid(os.getuid()).pw_name

    if cmd == "status":
        print(json.dumps(get_status()))
    elif cmd == "set-avatar" and len(args) >= 2:
        cx = float(args[2]) if len(args) >= 3 else 0.5
        cy = float(args[3]) if len(args) >= 4 else 0.5
        zoom = float(args[4]) if len(args) >= 5 else 1.0
        print(json.dumps(set_avatar(args[1], cx, cy, zoom)))
    elif cmd == "remove-avatar":
        print(json.dumps(remove_avatar()))
    elif cmd == "set-fullname" and len(args) >= 2:
        name = args[1].strip()
        if not name or ":" in name or "," in name:
            print(json.dumps({"ok": False, "error": "Invalid display name"}))
        else:
            print(json.dumps(run_pkexec(["chfn", "-f", name, username], "Display name updated")))
    elif cmd == "set-hostname" and len(args) >= 2:
        hn = args[1].strip()
        if not re.match(r"^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}$", hn):
            print(json.dumps({"ok": False, "error": "Hostname must use letters, digits, or hyphens"}))
        else:
            print(json.dumps(run_pkexec(["hostnamectl", "set-hostname", hn], f"Hostname set to {hn}")))
    elif cmd == "set-shell" and len(args) >= 2:
        sh_path = args[1].strip()
        if sh_path not in get_available_shells(sh_path):
            print(json.dumps({"ok": False, "error": "Shell is not listed in /etc/shells"}))
        else:
            print(json.dumps(run_pkexec(["chsh", "-s", sh_path, username], f"Default shell set to {os.path.basename(sh_path)}")))
    else:
        print(json.dumps({"ok": False, "error": "Usage: manage_user.py [status|set-avatar|remove-avatar|set-fullname|set-hostname|set-shell]"}))


if __name__ == "__main__":
    main()
