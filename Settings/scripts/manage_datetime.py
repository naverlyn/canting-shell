#!/usr/bin/env python3
"""Backend helper for Quickshell Settings -> Date & Time (uses systemd timedatectl)."""

import json
import subprocess
import sys
from datetime import datetime


def _run(cmd, timeout=15):
    try:
        res = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return res.returncode, res.stdout.strip(), res.stderr.strip()
    except Exception as e:
        return 1, "", str(e)


def cmd_status():
    code, out, err = _run(["timedatectl", "show"])
    props = {}
    if code == 0:
        for line in out.splitlines():
            if "=" in line:
                k, v = line.split("=", 1)
                props[k.strip()] = v.strip()

    now_local = datetime.now().astimezone()
    utc_offset = now_local.strftime("%z")
    if len(utc_offset) == 5:
        utc_offset = f"UTC{utc_offset[:3]}:{utc_offset[3:]}"
    tz_abbr = now_local.strftime("%Z")

    return {
        "success": code == 0,
        "timezone": props.get("Timezone", tz_abbr or "UTC"),
        "ntp_enabled": props.get("NTP", "no").lower() == "yes",
        "ntp_synced": props.get("NTPSynchronized", "no").lower() == "yes",
        "local_rtc": props.get("LocalRTC", "no").lower() == "yes",
        "can_ntp": props.get("CanNTP", "yes").lower() == "yes",
        "utc_offset": utc_offset,
        "tz_abbr": tz_abbr,
        "error": err if code != 0 else "",
    }


def cmd_timezones():
    code, out, err = _run(["timedatectl", "list-timezones"])
    if code != 0:
        return {"success": False, "timezones": [], "error": err}
    tzs = [line.strip() for line in out.splitlines() if line.strip()]
    return {"success": True, "timezones": tzs}


def cmd_set_ntp(val):
    flag = "true" if str(val).lower() in ("1", "true", "yes", "on") else "false"
    code, _, err = _run(["timedatectl", "set-ntp", flag])
    if code != 0:
        return {"success": False, "error": err or "Failed to update NTP setting"}
    return {"success": True, "ntp_enabled": flag == "true", "message": "Automatic time sync " + ("enabled" if flag == "true" else "disabled")}


def cmd_set_timezone(tz):
    tz = str(tz).strip()
    if not tz:
        return {"success": False, "error": "Timezone cannot be empty"}
    code, _, err = _run(["timedatectl", "set-timezone", tz])
    if code != 0:
        return {"success": False, "error": err or f"Failed to set timezone to {tz}"}
    return {"success": True, "timezone": tz, "message": f"Timezone set to {tz}"}


def cmd_set_local_rtc(val):
    flag = "1" if str(val).lower() in ("1", "true", "yes", "on") else "0"
    code, _, err = _run(["timedatectl", "set-local-rtc", flag, "--adjust-system-clock"])
    if code != 0:
        return {"success": False, "error": err or "Failed to update hardware clock mode"}
    return {"success": True, "local_rtc": flag == "1", "message": "Hardware clock set to " + ("Local Time" if flag == "1" else "UTC")}


def cmd_set_time(dt_str):
    dt_str = str(dt_str).strip()
    if not dt_str:
        return {"success": False, "error": "Date/time cannot be empty"}
    code, _, err = _run(["timedatectl", "set-time", dt_str])
    if code != 0:
        return {"success": False, "error": err or "Failed to set system time (disable Automatic Time Sync first)"}
    return {"success": True, "message": f"System time set to {dt_str}"}


def main():
    if len(sys.argv) < 2:
        print(json.dumps({"success": False, "error": "No action specified"}))
        sys.exit(1)

    action = sys.argv[1]
    if action == "status":
        print(json.dumps(cmd_status()))
    elif action == "timezones":
        print(json.dumps(cmd_timezones()))
    elif action == "set_ntp" and len(sys.argv) >= 3:
        print(json.dumps(cmd_set_ntp(sys.argv[2])))
    elif action == "set_timezone" and len(sys.argv) >= 3:
        print(json.dumps(cmd_set_timezone(sys.argv[2])))
    elif action == "set_local_rtc" and len(sys.argv) >= 3:
        print(json.dumps(cmd_set_local_rtc(sys.argv[2])))
    elif action == "set_time" and len(sys.argv) >= 3:
        print(json.dumps(cmd_set_time(sys.argv[2])))
    else:
        print(json.dumps({"success": False, "error": f"Unknown action '{action}'"}))
        sys.exit(1)


if __name__ == "__main__":
    main()
