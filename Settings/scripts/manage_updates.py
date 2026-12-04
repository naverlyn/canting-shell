#!/usr/bin/env python3
"""Backend helper for Quickshell System Updates (Arch + AUR) settings."""

import datetime
import json
import shutil
import subprocess
import sys


def parse_update_lines(output, source):
    items = []
    for line in (output or "").splitlines():
        line = line.strip()
        if not line:
            continue
        parts = line.split()
        if len(parts) >= 4 and parts[2] == "->":
            items.append({
                "name": parts[0],
                "oldVer": parts[1],
                "newVer": parts[3],
                "source": source,
            })
        elif len(parts) >= 2:
            items.append({
                "name": parts[0],
                "oldVer": parts[1],
                "newVer": parts[-1],
                "source": source,
            })
    return items


def check_updates():
    repo_updates = []
    aur_updates = []
    aur_helper = "yay" if shutil.which("yay") else ("paru" if shutil.which("paru") else "")

    if shutil.which("checkupdates"):
        try:
            res = subprocess.run(["checkupdates"], capture_output=True, text=True, timeout=25)
            # checkupdates returns 0 (updates found) or 2 (no updates)
            if res.returncode == 0:
                repo_updates = parse_update_lines(res.stdout, "repo")
        except Exception:
            pass

    if aur_helper:
        try:
            res = subprocess.run([aur_helper, "-Qua"], capture_output=True, text=True, timeout=25)
            if res.returncode == 0:
                aur_updates = parse_update_lines(res.stdout, "aur")
        except Exception:
            pass

    all_updates = repo_updates + aur_updates
    all_updates.sort(key=lambda x: x["name"].lower())

    return {
        "ok": True,
        "repoCount": len(repo_updates),
        "aurCount": len(aur_updates),
        "totalCount": len(all_updates),
        "aurHelper": aur_helper,
        "lastChecked": datetime.datetime.now().strftime("%H:%M"),
        "packages": all_updates,
    }


def main():
    args = sys.argv[1:]
    cmd = args[0] if args else "check"
    if cmd == "check":
        print(json.dumps(check_updates()))
    else:
        print(json.dumps({"ok": False, "error": "Usage: manage_updates.py [check]"}))


if __name__ == "__main__":
    main()
