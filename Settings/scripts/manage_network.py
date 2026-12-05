#!/usr/bin/env python3
"""Backend helper for Quickshell Network & VPN settings."""

import json
import os
import re
import shutil
import subprocess
import sys


def run_cmd(cmd, timeout=6):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    except Exception:
        return None


def get_link_speed(dev_name):
    try:
        with open(f"/sys/class/net/{dev_name}/speed", "r", encoding="utf-8") as f:
            val = int(f.read().strip())
            if val > 0:
                return f"{val} Mb/s"
    except Exception:
        pass
    return ""


def get_device_details(dev_name):
    res = run_cmd([
        "nmcli", "-t", "-f",
        "IP4.ADDRESS,IP4.GATEWAY,IP4.DNS,GENERAL.HWADDR,WIRED-PROPERTIES.CARRIER",
        "device", "show", dev_name,
    ])
    info = {"ip": "", "gateway": "", "dns": [], "mac": "", "carrier": False}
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
        elif key == "WIRED-PROPERTIES.CARRIER":
            info["carrier"] = val.lower() == "on"
    return info


def get_ethernet_profiles():
    profiles = []
    res = run_cmd(["nmcli", "-t", "-f", "NAME,UUID,TYPE,DEVICE", "connection", "show"])
    if not res or res.returncode != 0:
        return profiles
    for line in res.stdout.splitlines():
        parts = line.split(":")
        if len(parts) < 4:
            continue
        name, uuid, ctype, dev = parts[0], parts[1], parts[2], parts[3]
        if ctype != "802-3-ethernet":
            continue
        p = {
            "name": name,
            "uuid": uuid,
            "device": dev if dev != "--" else "",
            "autoconnect": True,
            "ipv4_method": "auto",
            "ipv4_address": "",
            "ipv4_gateway": "",
            "ipv4_dns": "",
            "ignore_auto_dns": False,
        }
        dres = run_cmd([
            "nmcli", "-t", "-f",
            "connection.interface-name,connection.autoconnect,ipv4.method,ipv4.addresses,ipv4.gateway,ipv4.dns,ipv4.ignore-auto-dns",
            "connection", "show", uuid,
        ])
        if dres and dres.returncode == 0:
            for dline in dres.stdout.splitlines():
                if ":" not in dline:
                    continue
                k, v = dline.split(":", 1)
                v = v.strip()
                if k == "connection.interface-name" and v and not p["device"]:
                    p["device"] = v
                elif k == "connection.autoconnect":
                    p["autoconnect"] = v.lower() == "yes"
                elif k == "ipv4.method" and v:
                    p["ipv4_method"] = v
                elif k == "ipv4.addresses" and v:
                    p["ipv4_address"] = v
                elif k == "ipv4.gateway" and v:
                    p["ipv4_gateway"] = v
                elif k == "ipv4.dns" and v:
                    p["ipv4_dns"] = v
                elif k == "ipv4.ignore-auto-dns":
                    p["ignore_auto_dns"] = v.lower() == "yes"
        profiles.append(p)
    return profiles


def get_interfaces():
    interfaces = []
    if not shutil.which("nmcli"):
        return interfaces
    profiles = get_ethernet_profiles()
    res = run_cmd(["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device"])
    if not res or res.returncode != 0:
        return interfaces
    for line in res.stdout.splitlines():
        parts = line.split(":")
        if len(parts) < 4:
            continue
        dev, dtype, state, conn = parts[0], parts[1], parts[2], parts[3]
        if dtype != "ethernet":
            continue
        if dev == "lo" or dev.startswith(("veth", "docker", "br-", "virbr")):
            continue
        details = get_device_details(dev)
        conn_name = conn if conn != "--" else ""
        # Match active connection first, then interface-bound profile, then first generic ethernet profile
        prof = next((p for p in profiles if conn_name and p["name"] == conn_name), None)
        if not prof:
            prof = next((p for p in profiles if p["device"] == dev), None)
        if not prof and profiles:
            prof = profiles[0]
        interfaces.append({
            "device": dev,
            "type": dtype,
            "state": state,
            "connected": state == "connected",
            "carrier": details["carrier"],
            "speed": get_link_speed(dev) if details["carrier"] else "",
            "connection": conn_name,
            "ip": details["ip"],
            "gateway": details["gateway"],
            "dns": ", ".join(details["dns"][:2]),
            "mac": details["mac"],
            "profile_uuid": prof["uuid"] if prof else "",
            "profile_name": prof["name"] if prof else f"Wired ({dev})",
            "autoconnect": prof["autoconnect"] if prof else True,
            "ipv4_method": prof["ipv4_method"] if prof else "auto",
            "ipv4_address": prof["ipv4_address"] if prof else "",
            "ipv4_gateway": prof["ipv4_gateway"] if prof else "",
            "ipv4_dns": prof["ipv4_dns"] if prof else "",
            "ignore_auto_dns": prof["ignore_auto_dns"] if prof else False,
        })
    interfaces.sort(key=lambda x: (0 if x["connected"] else 1, x["device"]))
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


def import_vpn(vpn_type, file_path, custom_name=""):
    if not shutil.which("nmcli"):
        return {"ok": False, "error": "nmcli is not installed"}
    path = os.path.expanduser(file_path.strip())
    if not path or not os.path.isfile(path):
        return {"ok": False, "error": f"File not found: {path}"}

    vtype = (vpn_type or "auto").strip().lower()
    if vtype == "auto":
        ext = os.path.splitext(path)[1].lower()
        if ext == ".ovpn":
            vtype = "openvpn"
        elif ext == ".conf":
            vtype = "wireguard"
        else:
            return {"ok": False, "error": "Could not detect VPN type, choose WireGuard or OpenVPN"}

    if vtype not in ("wireguard", "openvpn"):
        return {"ok": False, "error": f"Unsupported VPN type: {vtype}"}

    res = run_cmd(["nmcli", "connection", "import", "type", vtype, "file", path], timeout=15)
    if not res or res.returncode != 0:
        err = ((res.stderr or res.stdout) if res else "nmcli import failed").strip()
        if vtype == "openvpn" and ("plugin" in err.lower() or "openvpn" in err.lower()):
            err = f"{err} (ensure networkmanager-openvpn is installed)"
        return {"ok": False, "error": err or "Failed to import VPN profile"}

    out = (res.stdout or "").strip()
    uuid_match = re.search(r"\(([0-9a-fA-F-]{36})\)", out)
    imported_uuid = uuid_match.group(1) if uuid_match else ""

    clean_name = (custom_name or "").strip()
    if clean_name and imported_uuid:
        run_cmd(["nmcli", "connection", "modify", "uuid", imported_uuid, "connection.id", clean_name], timeout=8)
        return {"ok": True, "message": f"Imported {vtype} profile '{clean_name}'"}

    return {"ok": True, "message": out or f"Imported {vtype} profile"}


def delete_vpn(uuid):
    if not shutil.which("nmcli"):
        return {"ok": False, "error": "nmcli is not installed"}
    if not uuid:
        return {"ok": False, "error": "Missing VPN UUID"}
    res = run_cmd(["nmcli", "connection", "delete", "uuid", uuid], timeout=10)
    if res and res.returncode == 0:
        return {"ok": True, "message": "Removed VPN profile"}
    err = ((res.stderr or res.stdout) if res else "nmcli delete failed").strip()
    return {"ok": False, "error": err or "Failed to remove VPN profile"}


def set_ethernet_enabled(action):
    if not shutil.which("nmcli"):
        return {"ok": False, "error": "nmcli is not installed"}
    if action not in ("on", "off"):
        return {"ok": False, "error": "Invalid action"}
    res = run_cmd(["nmcli", "-t", "-f", "DEVICE,TYPE,STATE", "device"])
    if not res or res.returncode != 0:
        return {"ok": False, "error": "Failed to list network devices"}
    eth_devs = []
    for line in res.stdout.splitlines():
        parts = line.split(":")
        if len(parts) >= 3 and parts[1] == "ethernet":
            eth_devs.append((parts[0], parts[2]))
    if not eth_devs:
        return {"ok": False, "error": "No Ethernet adapters found"}

    last_err = ""
    for dev, state in eth_devs:
        if action == "off":
            if state == "connected":
                run_cmd(["nmcli", "device", "disconnect", dev], timeout=10)
            r = run_cmd(["nmcli", "device", "set", dev, "managed", "no"], timeout=10)
            if not r or r.returncode != 0:
                last_err = ((r.stderr or r.stdout) if r else "nmcli failed").strip()
        else:
            r = run_cmd(["nmcli", "device", "set", dev, "managed", "yes"], timeout=10)
            if not r or r.returncode != 0:
                last_err = ((r.stderr or r.stdout) if r else "nmcli failed").strip()
            else:
                details = get_device_details(dev)
                if details["carrier"]:
                    run_cmd(["nmcli", "device", "connect", dev], timeout=15)

    if last_err:
        return {"ok": False, "error": last_err}
    return {"ok": True, "message": f"Ethernet {'enabled' if action == 'on' else 'disabled'}"}


def toggle_ethernet(dev_name, action):
    if not shutil.which("nmcli"):
        return {"ok": False, "error": "nmcli is not installed"}
    if action not in ("up", "down"):
        return {"ok": False, "error": "Invalid action"}
    sub = "connect" if action == "up" else "disconnect"
    res = run_cmd(["nmcli", "device", sub, dev_name], timeout=15)
    if res and res.returncode == 0:
        return {"ok": True, "message": f"Ethernet {dev_name} {'connected' if action == 'up' else 'disconnected'}"}
    err = ((res.stderr or res.stdout) if res else "nmcli failed").strip()
    return {"ok": False, "error": err or f"Failed to {sub} {dev_name}"}


def config_ethernet(payload_json):
    if not shutil.which("nmcli"):
        return {"ok": False, "error": "nmcli is not installed"}
    try:
        cfg = json.loads(payload_json)
    except Exception:
        return {"ok": False, "error": "Invalid Ethernet configuration payload"}

    dev = (cfg.get("device") or "").strip()
    uuid = (cfg.get("profile_uuid") or "").strip()
    autoconnect = bool(cfg.get("autoconnect", True))
    method = (cfg.get("ipv4_method") or "auto").strip().lower()
    address = (cfg.get("ipv4_address") or "").strip()
    gateway = (cfg.get("ipv4_gateway") or "").strip()
    dns_raw = (cfg.get("ipv4_dns") or "").strip()
    connected = bool(cfg.get("connected", False))

    if method not in ("auto", "manual"):
        return {"ok": False, "error": "Invalid IPv4 method"}
    if method == "manual" and not address:
        return {"ok": False, "error": "Static IPv4 requires an address (e.g. 192.168.1.50/24)"}

    # Create a default Ethernet profile if none exists yet
    if not uuid:
        cname = f"Wired ({dev})" if dev else "Wired connection 1"
        add_cmd = ["nmcli", "connection", "add", "type", "ethernet", "con-name", cname]
        if dev:
            add_cmd += ["ifname", dev]
        add_res = run_cmd(add_cmd, timeout=10)
        if not add_res or add_res.returncode != 0:
            err = ((add_res.stderr or add_res.stdout) if add_res else "nmcli add failed").strip()
            return {"ok": False, "error": err or "Failed to create Ethernet profile"}
        m = re.search(r"\(([0-9a-fA-F-]{36})\)", add_res.stdout or "")
        uuid = m.group(1) if m else cname

    target = ["uuid", uuid] if re.match(r"^[0-9a-fA-F-]{36}$", uuid) else [uuid]
    mod_cmd = ["nmcli", "connection", "modify"] + target + [
        "connection.autoconnect", "yes" if autoconnect else "no",
        "ipv4.method", method,
    ]
    if method == "manual":
        if "/" not in address:
            address = address + "/24"
        mod_cmd += ["ipv4.addresses", address, "ipv4.gateway", gateway]
    else:
        mod_cmd += ["ipv4.addresses", "", "ipv4.gateway", ""]

    dns_clean = " ".join(p.strip() for p in re.split(r"[,\s]+", dns_raw) if p.strip())
    if dns_clean:
        mod_cmd += ["ipv4.dns", dns_clean, "ipv4.ignore-auto-dns", "yes"]
    else:
        mod_cmd += ["ipv4.dns", "", "ipv4.ignore-auto-dns", "no"]

    res = run_cmd(mod_cmd, timeout=10)
    if not res or res.returncode != 0:
        err = ((res.stderr or res.stdout) if res else "nmcli modify failed").strip()
        return {"ok": False, "error": err or "Failed to update Ethernet profile"}

    if connected and dev:
        reapply = run_cmd(["nmcli", "device", "reapply", dev], timeout=10)
        if not reapply or reapply.returncode != 0:
            run_cmd(["nmcli", "connection", "up"] + target, timeout=15)

    return {"ok": True, "message": "Ethernet configuration saved"}


def main():
    args = sys.argv[1:]
    cmd = args[0] if args else "status"
    if cmd == "status":
        ifaces = get_interfaces()
        eth_enabled = any(i["state"] != "unmanaged" for i in ifaces) if ifaces else False
        print(json.dumps({
            "ok": True,
            "ethernet_enabled": eth_enabled,
            "interfaces": ifaces,
            "vpns": get_vpns(),
            "tailscale": get_tailscale(),
        }))
    elif cmd == "set-eth-enabled" and len(args) >= 2:
        print(json.dumps(set_ethernet_enabled(args[1])))
    elif cmd == "toggle-eth" and len(args) >= 3:
        print(json.dumps(toggle_ethernet(args[1], args[2])))
    elif cmd == "config-eth" and len(args) >= 2:
        print(json.dumps(config_ethernet(args[1])))
    elif cmd == "toggle-vpn" and len(args) >= 3:
        print(json.dumps(toggle_vpn(args[1], args[2])))
    elif cmd == "import-vpn" and len(args) >= 3:
        custom_name = args[3] if len(args) >= 4 else ""
        print(json.dumps(import_vpn(args[1], args[2], custom_name)))
    elif cmd == "delete-vpn" and len(args) >= 2:
        print(json.dumps(delete_vpn(args[1])))
    elif cmd == "toggle-tailscale" and len(args) >= 2:
        print(json.dumps(toggle_tailscale(args[1])))
    else:
        print(json.dumps({"ok": False, "error": "Usage: manage_network.py [status|toggle-eth|config-eth|toggle-vpn|import-vpn|delete-vpn|toggle-tailscale]"}))


if __name__ == "__main__":
    main()
