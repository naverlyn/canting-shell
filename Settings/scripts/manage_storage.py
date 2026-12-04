#!/usr/bin/env python3
"""Backend helper for Quickshell Storage & Disks settings."""

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path


def fmt_bytes(n):
    try:
        n = float(n)
    except (TypeError, ValueError):
        return "0 B"
    if n < 0:
        n = 0
    for unit in ("B", "KB", "MB", "GB", "TB"):
        if n < 1024.0 or unit == "TB":
            return f"{n:.1f} {unit}" if unit != "B" else f"{int(n)} B"
        n /= 1024.0
    return f"{n:.1f} TB"


def dir_size(path_obj):
    total = 0
    if not path_obj.exists():
        return 0
    try:
        for root, _, files in os.walk(path_obj):
            for fname in files:
                fpath = os.path.join(root, fname)
                try:
                    if not os.path.islink(fpath):
                        total += os.path.getsize(fpath)
                except OSError:
                    pass
    except OSError:
        pass
    return total


def flatten_lsblk(nodes, parent_tran="", parent_rm=False, parent_model=""):
    out = []
    for node in nodes or []:
        tran = node.get("tran") or parent_tran or ""
        rm = bool(node.get("rm")) or parent_rm
        model = (node.get("model") or parent_model or "").strip()
        item = dict(node)
        item["_tran"] = tran
        item["_rm"] = rm
        item["_model"] = model
        out.append(item)
        if node.get("children"):
            out.extend(flatten_lsblk(node["children"], tran, rm, model))
    return out


def get_status():
    mounts = []
    removable = []

    try:
        res = subprocess.run(
            [
                "lsblk", "-J", "-b", "-o",
                "NAME,KNAME,LABEL,FSTYPE,SIZE,FSUSED,FSAVAIL,FSUSE%,MOUNTPOINT,RM,TRAN,MODEL,TYPE"
            ],
            capture_output=True, text=True, timeout=6
        )
        data = json.loads(res.stdout) if res.returncode == 0 and res.stdout.strip() else {}
        flat = flatten_lsblk(data.get("blockdevices", []))
    except Exception:
        flat = []

    seen_mounts = set()
    for dev in flat:
        dtype = dev.get("type") or ""
        fstype = dev.get("fstype") or ""
        kname = dev.get("kname") or dev.get("name") or ""
        if dtype not in ("part", "lvm", "crypt", "raid0", "raid1", "raid5", "disk"):
            continue
        if kname.startswith(("loop", "zram", "ram")):
            continue
        if fstype in ("swap", ""):
            continue

        mp = dev.get("mountpoint") or ""
        size = int(dev.get("size") or 0)
        used = int(dev.get("fsused") or 0)
        avail = int(dev.get("fsavail") or 0)
        use_pct_raw = str(dev.get("fsuse%") or "0").replace("%", "").strip()
        try:
            use_pct = int(float(use_pct_raw))
        except ValueError:
            use_pct = int(round((used / size) * 100)) if size > 0 else 0

        if mp and os.path.exists(mp):
            try:
                st = os.statvfs(mp)
                size = st.f_blocks * st.f_frsize
                avail = st.f_bavail * st.f_frsize
                used = max(0, size - st.f_bfree * st.f_frsize)
                use_pct = int(round((used / size) * 100)) if size > 0 else 0
            except OSError:
                pass

        label = (dev.get("label") or "").strip()
        is_rm = bool(dev.get("_rm")) or (dev.get("_tran") == "usb")
        device_path = f"/dev/{kname}"

        entry = {
            "device": device_path,
            "name": label or (mp if mp else kname),
            "model": dev.get("_model") or "",
            "fstype": fstype,
            "mountpoint": mp,
            "mounted": bool(mp),
            "removable": is_rm,
            "transport": dev.get("_tran") or "",
            "sizeBytes": size,
            "usedBytes": used,
            "availBytes": avail,
            "sizeText": fmt_bytes(size),
            "usedText": fmt_bytes(used),
            "availText": fmt_bytes(avail),
            "usePercent": max(0, min(100, use_pct)),
        }

        if is_rm:
            removable.append(entry)
        if mp and mp not in seen_mounts:
            seen_mounts.add(mp)
            mounts.append(entry)

    # Sort mounts: root "/" first, then "/home", then by mountpoint
    def mount_sort_key(m):
        mp = m["mountpoint"]
        if mp == "/":
            return (0, mp)
        if mp == "/home":
            return (1, mp)
        if mp.startswith("/boot"):
            return (3, mp)
        return (2, mp)

    mounts.sort(key=mount_sort_key)

    home = Path.home()
    thumb_dir = home / ".cache" / "thumbnails"
    qs_cache_dir = home / ".cache" / "quickshell"
    trash_dir = home / ".local" / "share" / "Trash" / "files"

    caches = [
        {
            "id": "thumbnails",
            "title": "Image Thumbnails",
            "desc": "~/.cache/thumbnails — regenerated automatically when browsing files",
            "sizeBytes": dir_size(thumb_dir),
            "sizeText": fmt_bytes(dir_size(thumb_dir)),
        },
        {
            "id": "quickshell",
            "title": "Quickshell Cache",
            "desc": "~/.cache/quickshell — cached shaders and temporary shell artifacts",
            "sizeBytes": dir_size(qs_cache_dir),
            "sizeText": fmt_bytes(dir_size(qs_cache_dir)),
        },
        {
            "id": "trash",
            "title": "Trash Bin",
            "desc": "~/.local/share/Trash — permanently delete trashed files",
            "sizeBytes": dir_size(trash_dir),
            "sizeText": fmt_bytes(dir_size(trash_dir)),
        },
    ]

    return {"ok": True, "mounts": mounts, "removable": removable, "caches": caches}


def run_udisks(action, device):
    if not device.startswith("/dev/"):
        return {"ok": False, "error": "Invalid device path"}
    cmd_map = {
        "mount": ["udisksctl", "mount", "-b", device],
        "unmount": ["udisksctl", "unmount", "-b", device],
        "eject": ["udisksctl", "power-off", "-b", device],
    }
    if action not in cmd_map:
        return {"ok": False, "error": "Unknown action"}
    try:
        if action == "eject":
            subprocess.run(["udisksctl", "unmount", "-b", device], capture_output=True, text=True, timeout=10)
        res = subprocess.run(cmd_map[action], capture_output=True, text=True, timeout=15)
        if res.returncode == 0:
            return {"ok": True, "message": (res.stdout or "").strip() or f"{action.title()}ed {device}"}
        return {"ok": False, "error": (res.stderr or res.stdout or "udisksctl failed").strip()}
    except Exception as exc:
        return {"ok": False, "error": str(exc)}


def clean_cache(target):
    home = Path.home()
    targets = {
        "thumbnails": [home / ".cache" / "thumbnails"],
        "quickshell": [home / ".cache" / "quickshell"],
        "trash": [home / ".local" / "share" / "Trash" / "files", home / ".local" / "share" / "Trash" / "info"],
    }
    if target not in targets:
        return {"ok": False, "error": "Unknown cache target"}
    freed = 0
    for d in targets[target]:
        if not d.exists():
            continue
        freed += dir_size(d)
        for child in d.iterdir():
            try:
                if child.is_dir() and not child.is_symlink():
                    shutil.rmtree(child, ignore_errors=True)
                else:
                    child.unlink(missing_ok=True)
            except OSError:
                pass
    return {"ok": True, "freedBytes": freed, "freedText": fmt_bytes(freed), "message": f"Freed {fmt_bytes(freed)}"}


def main():
    args = sys.argv[1:]
    cmd = args[0] if args else "status"
    if cmd == "status":
        print(json.dumps(get_status()))
    elif cmd in ("mount", "unmount", "eject") and len(args) >= 2:
        print(json.dumps(run_udisks(cmd, args[1])))
    elif cmd == "clean-cache" and len(args) >= 2:
        print(json.dumps(clean_cache(args[1])))
    else:
        print(json.dumps({"ok": False, "error": "Usage: manage_storage.py [status|mount|unmount|eject|clean-cache]"}))


if __name__ == "__main__":
    main()
