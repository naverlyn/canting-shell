#!/usr/bin/env python3
"""Backend helper for Quickshell Network & VPN settings."""

import json
import shutil
import subprocess
import sys


def run_cmd(cmd, timeout=6):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    except Exception:
        return None


def get_device_details(dev_name):
    res = run_cmd(["nmcli", "-t", "-f", "IP4.ADDRESS,IP4.GATEWAY,IP4.DNS,GENERAL.HWADDR", "device", "show", dev_name])
    info = {"ip": "", "gateway": "", "dns": [], "mac": ""}
    if not res or res.returncode != 0:
        return info
    for line in res.stdout.splitlines():
        if ":" not in line:
            continue
        key, val = line.split(":", 1)
        val = val.strip()
        if not val or val == "--":
            continue
        if key.startswith("IP4.ADDRESS") and not info["ip"]:
            info["ip"] = val.split("/")[0]
        elif key.startswith("IP4.GATEWAY") and not info["gateway"]:
            info["gateway"] = val
        elif key.startswith("IP4.DNS"):
            if val not in info["dns"]:
                info["dns"].append(val)
        elif key == "GENERAL.HWADDR" and not info["mac"]:
            info["mac"] = val
    return info


def get_interfaces():
    interfaces = []
    if not shutil.which("nmcli"):
        return interfaces
    res = run_cmd(["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device"])
    if not res or res.returncode != 0:
        return interfaces
    for line in res.stdout.splitlines():
        parts = line.split(":")
        if len(parts) < 4:
            continue
        dev, dtype, state, conn = parts[0], parts[1], parts[2], parts[3]
        if dtype not in ("ethernet", "wifi", "wireguard", "tun"):
            continue
        if dev == "lo" or dev.startswith(("veth", "docker", "br-", "virbr")):
            continue
        details = get_device_details(dev) if state == "connected" else {"ip": "", "gateway": "", "dns": [], "mac": ""}
        interfaces.append({
            "device": dev,
            "type": dtype,
            "state": state,
            "connected": state == "connected",
            "connection": conn if conn != "--" else "",
            "ip": details["ip"],
            "gateway": details["gateway"],
            "dns": ", ".join(details["dns"][:2]),
            "mac": details["mac"],
        })
    interfaces.sort(key=lambda x: (0 if x["connected"] else 1, 0 if x["type"] == "ethernet" else 1, x["device"]))
    return interfaces


def get_vpns():
    vpns = []
    if not shutil.which("nmcli"):
        return vpns
    res = run_cmd(["nmcli", "-t", "-f", "NAME,UUID,TYPE,ACTIVE", "connection", "show"])
    if not res or res.returncode != 0:
        return vpns
    for line in res.stdout.splitlines():
        parts = line.split(":")
        if len(parts) < 4:
            continue
        name, uuid, ctype, active = parts[0], parts[1], parts[2], parts[3]
        if ctype not in ("vpn", "wireguard"):
            continue
        vpns.append({
            "name": name,
            "uuid": uuid,
            "type": "WireGuard" if ctype == "wireguard" else "VPN",
            "active": active.lower() == "yes",
        })
    vpns.sort(key=lambda x: (0 if x["active"] else 1, x["name"].lower()))
    return vpns


def get_tailscale():
    if not shutil.which("tailscale"):
        return {"installed": False, "running": False, "state": "Not installed", "ip": "", "hostname": "", "peers": 0}
    res = run_cmd(["tailscale", "status", "--json"], timeout=4)
    if not res or not res.stdout.strip():
        return {"installed": True, "running": False, "state": "Stopped", "ip": "", "hostname": "", "peers": 0}
    try:
        data = json.loads(res.stdout)
        state = data.get("BackendState") or "Stopped"
        self_node = data.get("Self") or {}
        ips = self_node.get("TailscaleIPs") or []
        peers = data.get("Peer") or {}
        online_peers = sum(1 for p in peers.values() if isinstance(p, dict) and p.get("Online"))
        return {
            "installed": True,
            "running": state == "Running",
            "state": state,
            "ip": ips[0] if ips else "",
            "hostname": (self_node.get("HostName") or "").strip(),
            "peers": online_peers,
        }
    except Exception:
        return {"installed": True, "running": False, "state": "Stopped", "ip": "", "hostname": "", "peers": 0}


def toggle_vpn(uuid, action):
    if action not in ("up", "down"):
        return {"ok": False, "error": "Invalid action"}
    res = run_cmd(["nmcli", "connection", action, "uuid", uuid], timeout=15)
    if res and res.returncode == 0:
        return {"ok": True, "message": (res.stdout or f"VPN {action}").strip()}
    err = ((res.stderr or res.stdout) if res else "nmcli failed").strip()
    return {"ok": False, "error": err or "Failed to toggle VPN"}


def toggle_tailscale(action):
    if action not in ("up", "down"):
        return {"ok": False, "error": "Invalid action"}
    res = run_cmd(["tailscale", action], timeout=12)
    if res and res.returncode == 0:
        return {"ok": True, "message": f"Tailscale {action}"}
    # Fallback via pkexec if operator permissions are not set
    if shutil.which("pkexec"):
        res2 = run_cmd(["pkexec", "tailscale", action], timeout=20)
        if res2 and res2.returncode == 0:
            return {"ok": True, "message": f"Tailscale {action}"}
        err = ((res2.stderr or res2.stdout) if res2 else "tailscale failed").strip()
        return {"ok": False, "error": err or "Failed to toggle Tailscale"}
    err = ((res.stderr or res.stdout) if res else "tailscale failed").strip()
    return {"ok": False, "error": err or "Failed to toggle Tailscale"}


def main():
    args = sys.argv[1:]
    cmd = args[0] if args else "status"
    if cmd == "status":
        print(json.dumps({
            "ok": True,
            "interfaces": get_interfaces(),
            "vpns": get_vpns(),
            "tailscale": get_tailscale(),
        }))
    elif cmd == "toggle-vpn" and len(args) >= 3:
        print(json.dumps(toggle_vpn(args[1], args[2])))
    elif cmd == "toggle-tailscale" and len(args) >= 2:
        print(json.dumps(toggle_tailscale(args[1])))
    else:
        print(json.dumps({"ok": False, "error": "Usage: manage_network.py [status|toggle-vpn|toggle-tailscale]"}))


if __name__ == "__main__":
    main()
