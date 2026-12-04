#!/usr/bin/env python3
"""
manage_autostart.py — Backend script for managing Hyprland Autostart & Environment Variables.
Supports:
  - Hyprland startup commands (~/.config/hypr/Configs/AutoStart.lua & ~/.config/hypr/custom_autostart.lua)
  - Environment variables in local envs = { ... } inside AutoStart.lua
  - Process running status checks & live test runs
"""

import sys
import os
import re
import json
import subprocess

HYPR_DIR = os.path.expanduser(os.environ.get("HYPR_DIR", "~/.config/hypr"))
AUTOSTART_LUA = os.path.join(HYPR_DIR, "Configs", "AutoStart.lua")
CUSTOM_AUTOSTART_LUA = os.path.join(HYPR_DIR, "custom_autostart.lua")
HYPRLAND_LUA = os.path.join(HYPR_DIR, "hyprland.lua")
DISABLED_PREFIX = "-- [qs-disabled] "


def ensure_hypr_dir():
    try:
        os.makedirs(HYPR_DIR, exist_ok=True)
    except Exception:
        pass


_RUNNING_PROCS_CACHE = None


def _get_running_procs():
    global _RUNNING_PROCS_CACHE
    if _RUNNING_PROCS_CACHE is not None:
        return _RUNNING_PROCS_CACHE
    names = set()
    cmdlines = []
    try:
        for pid in os.listdir("/proc"):
            if not pid.isdigit():
                continue
            try:
                with open(f"/proc/{pid}/comm", "r", encoding="utf-8", errors="ignore") as f:
                    c = f.read().strip()
                    if c:
                        names.add(c)
                with open(f"/proc/{pid}/cmdline", "rb") as f:
                    raw = f.read().replace(b"\x00", b" ").decode("utf-8", errors="ignore").strip()
                    if raw:
                        cmdlines.append(raw)
            except Exception:
                continue
    except Exception:
        pass
    _RUNNING_PROCS_CACHE = (names, cmdlines)
    return _RUNNING_PROCS_CACHE


def is_process_running(cmd_str):
    if not cmd_str:
        return False
    bin_name = cmd_str.split()[0]
    bin_name = os.path.basename(bin_name).replace(".sh", "")
    if not bin_name:
        return False
    names, cmdlines = _get_running_procs()
    if bin_name in names or bin_name[:15] in names:
        return True
    for cl in cmdlines:
        if bin_name in cl:
            return True
    return False


def _strip_desktop_field_codes(cmd):
    """Remove Freedesktop .desktop Exec field codes like %u, %U, %f, %F, %i, %c, %k."""
    cleaned = re.sub(r"\s+%[fFuUdDnNickvm]", "", cmd or "").strip()
    return cleaned


def _escape_lua_str(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')


def _unescape_lua_str(s):
    return s.replace('\\"', '"').replace("\\\\", "\\")


def get_hyprland_commands():
    cmds = []

    var_map = {
        "home": os.path.expanduser("~"),
    }

    # 1. Read AutoStart.lua
    if os.path.isfile(AUTOSTART_LUA):
        try:
            with open(AUTOSTART_LUA, "r", encoding="utf-8") as f:
                content = f.read()

            # Parse local var definitions in order so later vars can reference earlier ones
            for line in content.splitlines():
                m_var = re.match(r"^local\s+([A-Za-z0-9_]+)\s*=\s*(.+)$", line.strip())
                if m_var:
                    k, v = m_var.group(1), m_var.group(2).strip()
                    if k == "envs":
                        continue
                    # Evaluate simple Lua string concatenations like `home .. "/..."` or `"..." .. envList`
                    parts = [p.strip() for p in v.split("..")]
                    resolved_parts = []
                    for p in parts:
                        if (p.startswith('"') and p.endswith('"')) or (p.startswith("'") and p.endswith("'")):
                            resolved_parts.append(p[1:-1])
                        elif p in var_map:
                            resolved_parts.append(var_map[p])
                        elif p == 'os.getenv("HOME")' or p == "os.getenv('HOME')":
                            resolved_parts.append(os.path.expanduser("~"))
                        else:
                            resolved_parts.append(p)
                    var_map[k] = "".join(resolved_parts).strip()

            friendly_names = {
                "awwwDaemon": "Awww Wallpaper Daemon",
                "quickshell": "Quickshell Desktop Shell",
                "polkit": "Polkit Authentication Agent",
                "portalHyprland": "XDG Desktop Portal Hyprland",
                "importEnv": "Systemd Environment Import",
                "dbusEnv": "DBus Activation Environment",
                "hypridle": "Hypridle Idle Daemon",
            }

            idx = 0
            for line in content.splitlines():
                raw = line.strip()
                is_disabled = raw.startswith(DISABLED_PREFIX.strip())
                test_line = raw.replace(DISABLED_PREFIX.strip(), "", 1).strip() if is_disabled else raw

                m_cmd = re.search(r"hl\.exec_cmd\(([^)]+)\)", test_line)
                if m_cmd:
                    raw_arg = m_cmd.group(1).strip().strip('"').strip("'")
                    resolved_cmd = var_map.get(raw_arg, raw_arg)
                    name = friendly_names.get(raw_arg, os.path.basename(resolved_cmd.split()[0]) if resolved_cmd else raw_arg)

                    cmds.append({
                        "id": f"sys_{idx}_{raw_arg}",
                        "name": name,
                        "raw_target": raw_arg,
                        "cmd": resolved_cmd,
                        "enabled": not is_disabled,
                        "is_system": True,
                        "icon": "",
                        "running": is_process_running(resolved_cmd),
                        "file": "Configs/AutoStart.lua",
                    })
                    idx += 1
        except Exception as e:
            sys.stderr.write(f"Error reading AutoStart.lua: {e}\n")

    # 2. Read custom_autostart.lua if it exists
    if os.path.isfile(CUSTOM_AUTOSTART_LUA):
        try:
            with open(CUSTOM_AUTOSTART_LUA, "r", encoding="utf-8") as f:
                c_content = f.read()

            custom_blocks = re.findall(r"--\s*<qs_cmd_([^>]+)>\n(.*?)\n\s*--\s*</qs_cmd_\1>", c_content, re.DOTALL)
            for block_id, block_code in custom_blocks:
                is_disabled = DISABLED_PREFIX.strip() in block_code
                m_c = re.search(r'hl\.exec_cmd\("((?:[^"\\]|\\.)*)"\)', block_code)
                if not m_c:
                    m_c = re.search(r"hl\.exec_cmd\('([^']*)'\)", block_code)
                cmd_val = _unescape_lua_str(m_c.group(1)) if m_c else ""

                m_n = re.search(r"--\s*name:\s*(.+)", block_code)
                name_val = m_n.group(1).strip() if m_n else block_id

                m_i = re.search(r"--\s*icon:\s*(.+)", block_code)
                icon_val = m_i.group(1).strip() if m_i else ""

                cmds.append({
                    "id": f"custom_{block_id}",
                    "name": name_val,
                    "raw_target": block_id,
                    "cmd": cmd_val,
                    "enabled": not is_disabled,
                    "is_system": False,
                    "icon": icon_val,
                    "running": is_process_running(cmd_val),
                    "file": "custom_autostart.lua",
                })
        except Exception as e:
            sys.stderr.write(f"Error reading custom_autostart.lua: {e}\n")

    return cmds


def _find_envs_block(content):
    """Return (match_obj, body_str) for `local envs = { ... }` in AutoStart.lua."""
    m = re.search(r"(local\s+envs\s*=\s*\{)(.*?)(\n\})", content, re.DOTALL)
    return m


def get_env_vars():
    envs = []
    if os.path.isfile(AUTOSTART_LUA):
        try:
            with open(AUTOSTART_LUA, "r", encoding="utf-8") as f:
                content = f.read()

            env_match = _find_envs_block(content)
            if env_match:
                for line in env_match.group(2).splitlines():
                    line = line.strip().rstrip(",")
                    if line.startswith("--") or not line:
                        continue
                    m = re.match(r'^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*"((?:[^"\\]|\\.)*)"', line)
                    if m:
                        envs.append({"key": m.group(1), "value": _unescape_lua_str(m.group(2))})
        except Exception:
            pass
    return envs


def set_env_var(key, value, old_key=""):
    key = key.strip()
    old_key = old_key.strip()
    if not re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", key):
        return {"success": False, "error": f"Invalid variable name '{key}'. Use letters, digits, and underscores."}
    if not os.path.isfile(AUTOSTART_LUA):
        return {"success": False, "error": "AutoStart.lua not found"}

    try:
        with open(AUTOSTART_LUA, "r", encoding="utf-8") as f:
            content = f.read()

        env_match = _find_envs_block(content)
        if not env_match:
            return {"success": False, "error": "Could not find 'local envs = { ... }' block in AutoStart.lua"}

        header, body, footer = env_match.group(1), env_match.group(2), env_match.group(3)
        target_key = old_key if old_key else key
        escaped_val = _escape_lua_str(value)
        new_entry_line = f'    {key} = "{escaped_val}",'

        lines = body.splitlines()
        replaced = False
        new_lines = []
        for line in lines:
            stripped = line.strip()
            m = re.match(r"^([A-Za-z_][A-Za-z0-9_]*)\s*=", stripped)
            if m and m.group(1) == target_key:
                new_lines.append(new_entry_line)
                replaced = True
            elif m and m.group(1) == key and old_key and old_key != key:
                return {"success": False, "error": f"Environment variable '{key}' already exists."}
            else:
                new_lines.append(line)

        if not replaced:
            new_lines.append(new_entry_line)

        new_content = content[:env_match.start()] + header + "\n".join(new_lines) + footer + content[env_match.end():]
        with open(AUTOSTART_LUA, "w", encoding="utf-8") as f:
            f.write(new_content)

        return {"success": True, "key": key, "value": value, "message": f"Saved {key}"}
    except Exception as e:
        return {"success": False, "error": str(e)}


def delete_env_var(key):
    key = key.strip()
    if not os.path.isfile(AUTOSTART_LUA):
        return {"success": False, "error": "AutoStart.lua not found"}

    try:
        with open(AUTOSTART_LUA, "r", encoding="utf-8") as f:
            content = f.read()

        env_match = _find_envs_block(content)
        if not env_match:
            return {"success": False, "error": "Could not find 'local envs = { ... }' block in AutoStart.lua"}

        header, body, footer = env_match.group(1), env_match.group(2), env_match.group(3)
        lines = body.splitlines()
        new_lines = []
        removed = False
        for line in lines:
            m = re.match(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=", line)
            if m and m.group(1) == key:
                removed = True
                continue
            new_lines.append(line)

        if not removed:
            return {"success": False, "error": f"Variable '{key}' not found"}

        new_content = content[:env_match.start()] + header + "\n".join(new_lines) + footer + content[env_match.end():]
        with open(AUTOSTART_LUA, "w", encoding="utf-8") as f:
            f.write(new_content)

        return {"success": True, "deleted": key, "message": f"Removed {key}"}
    except Exception as e:
        return {"success": False, "error": str(e)}


def toggle_hypr_cmd(cmd_id, enable):
    if cmd_id.startswith("sys_"):
        if not os.path.isfile(AUTOSTART_LUA):
            return {"success": False, "error": "AutoStart.lua not found"}
        raw_key = "_".join(cmd_id.split("_")[2:])
        try:
            with open(AUTOSTART_LUA, "r", encoding="utf-8") as f:
                lines = f.readlines()

            new_lines = []
            matched = False
            pattern = re.compile(rf'^(\s*)(?:{re.escape(DISABLED_PREFIX.strip())}\s*)?(hl\.exec_cmd\(\s*["\']?{re.escape(raw_key)}["\']?\s*\).*)$')
            for line in lines:
                m = pattern.match(line.rstrip("\r\n"))
                if m and not matched:
                    matched = True
                    indent, call_part = m.group(1), m.group(2)
                    if enable:
                        new_lines.append(f"{indent}{call_part}\n")
                    else:
                        new_lines.append(f"{indent}{DISABLED_PREFIX}{call_part}\n")
                else:
                    new_lines.append(line)

            if not matched:
                return {"success": False, "error": f"Command '{raw_key}' not found in AutoStart.lua"}

            with open(AUTOSTART_LUA, "w", encoding="utf-8") as f:
                f.writelines(new_lines)
            return {"success": True, "cmd_id": cmd_id, "enabled": enable, "message": f"{'Enabled' if enable else 'Disabled'} {raw_key}"}
        except Exception as e:
            return {"success": False, "error": str(e)}

    elif cmd_id.startswith("custom_"):
        block_id = cmd_id.replace("custom_", "", 1)
        if not os.path.isfile(CUSTOM_AUTOSTART_LUA):
            return {"success": False, "error": "custom_autostart.lua not found"}

        try:
            with open(CUSTOM_AUTOSTART_LUA, "r", encoding="utf-8") as f:
                content = f.read()

            pattern = rf"(--\s*<qs_cmd_{re.escape(block_id)}>\n)(.*?)(\n\s*--\s*</qs_cmd_{re.escape(block_id)}>)"
            m = re.search(pattern, content, re.DOTALL)
            if not m:
                return {"success": False, "error": "Command block not found"}

            header, body, footer = m.group(1), m.group(2), m.group(3)
            body_lines = []
            for b_line in body.splitlines():
                if "hl.exec_cmd" in b_line:
                    clean = b_line.replace(DISABLED_PREFIX, "").strip()
                    if enable:
                        body_lines.append(f"    {clean}")
                    else:
                        body_lines.append(f"    {DISABLED_PREFIX}{clean}")
                else:
                    body_lines.append(b_line)

            new_block = header + "\n".join(body_lines) + footer
            new_content = content[:m.start()] + new_block + content[m.end():]

            with open(CUSTOM_AUTOSTART_LUA, "w", encoding="utf-8") as f:
                f.write(new_content)

            return {"success": True, "cmd_id": cmd_id, "enabled": enable, "message": f"{'Enabled' if enable else 'Disabled'} {block_id}"}
        except Exception as e:
            return {"success": False, "error": str(e)}

    return {"success": False, "error": "Unknown command ID"}


def add_hypr_cmd(name, cmd, icon=""):
    ensure_hypr_dir()
    clean_cmd = _strip_desktop_field_codes(cmd)
    if not name.strip() or not clean_cmd:
        return {"success": False, "error": "Name and command cannot be empty"}

    # Ensure custom_autostart is loaded in hyprland.lua
    if os.path.isfile(HYPRLAND_LUA):
        try:
            with open(HYPRLAND_LUA, "r", encoding="utf-8") as f:
                h_txt = f.read()
            if "custom_autostart" not in h_txt:
                with open(HYPRLAND_LUA, "a", encoding="utf-8") as f:
                    f.write('\npcall(require, "custom_autostart")\n')
        except Exception:
            pass

    base_id = re.sub(r"[^a-zA-Z0-9_]", "", name.lower().replace(" ", "_")) or "cmd"
    safe_id = base_id

    try:
        c_txt = ""
        if os.path.isfile(CUSTOM_AUTOSTART_LUA):
            with open(CUSTOM_AUTOSTART_LUA, "r", encoding="utf-8") as f:
                c_txt = f.read()

            suffix = 2
            while f"<qs_cmd_{safe_id}>" in c_txt:
                safe_id = f"{base_id}_{suffix}"
                suffix += 1

        icon_line = f"\n    -- icon: {icon.strip()}" if icon.strip() else ""
        block = f"""
    -- <qs_cmd_{safe_id}>
    -- name: {name.strip()}{icon_line}
    hl.exec_cmd("{_escape_lua_str(clean_cmd)}")
    -- </qs_cmd_{safe_id}>
"""

        if not os.path.isfile(CUSTOM_AUTOSTART_LUA):
            initial = f"""-- Custom Autostart Commands managed by Quickshell Settings
hl.on("hyprland.start", function ()
{block}end)
"""
            with open(CUSTOM_AUTOSTART_LUA, "w", encoding="utf-8") as f:
                f.write(initial)
            return {"success": True, "cmd_id": f"custom_{safe_id}", "message": f"Added '{name.strip()}'"}
        else:
            pos = c_txt.rfind("end)")
            if pos != -1:
                new_txt = c_txt[:pos] + block + c_txt[pos:]
            else:
                new_txt = c_txt + f'\nhl.on("hyprland.start", function ()\n{block}end)\n'

            with open(CUSTOM_AUTOSTART_LUA, "w", encoding="utf-8") as f:
                f.write(new_txt)

            return {"success": True, "cmd_id": f"custom_{safe_id}", "message": f"Added '{name.strip()}'"}
    except Exception as e:
        return {"success": False, "error": str(e)}


def edit_hypr_cmd(cmd_id, new_name, new_cmd):
    clean_cmd = _strip_desktop_field_codes(new_cmd)
    if not clean_cmd:
        return {"success": False, "error": "Command cannot be empty"}

    if cmd_id.startswith("sys_"):
        if not os.path.isfile(AUTOSTART_LUA):
            return {"success": False, "error": "AutoStart.lua not found"}
        raw_key = "_".join(cmd_id.split("_")[2:])
        escaped = _escape_lua_str(clean_cmd)
        try:
            with open(AUTOSTART_LUA, "r", encoding="utf-8") as f:
                lines = f.readlines()

            # Prefer updating `local <raw_key> = ...` if it exists
            var_pat = re.compile(rf'^(\s*local\s+{re.escape(raw_key)}\s*=\s*)(.+)$')
            updated = False
            new_lines = []
            for line in lines:
                m = var_pat.match(line.rstrip("\r\n"))
                if m and not updated:
                    updated = True
                    new_lines.append(f'{m.group(1)}"{escaped}"\n')
                else:
                    new_lines.append(line)

            if not updated:
                call_pat = re.compile(rf'^(\s*)(?:{re.escape(DISABLED_PREFIX.strip())}\s*)?(hl\.exec_cmd\(\s*["\']?{re.escape(raw_key)}["\']?\s*\))(.*)$')
                new_lines = []
                for line in lines:
                    m = call_pat.match(line.rstrip("\r\n"))
                    if m and not updated:
                        updated = True
                        prefix = DISABLED_PREFIX if DISABLED_PREFIX.strip() in line else ""
                        new_lines.append(f'{m.group(1)}{prefix}hl.exec_cmd("{escaped}"){m.group(3)}\n')
                    else:
                        new_lines.append(line)

            if not updated:
                return {"success": False, "error": f"Command '{raw_key}' not found in AutoStart.lua"}

            with open(AUTOSTART_LUA, "w", encoding="utf-8") as f:
                f.writelines(new_lines)
            return {"success": True, "cmd_id": cmd_id, "message": f"Updated '{new_name.strip() or raw_key}'"}
        except Exception as e:
            return {"success": False, "error": str(e)}

    elif cmd_id.startswith("custom_"):
        block_id = cmd_id.replace("custom_", "", 1)
        if not os.path.isfile(CUSTOM_AUTOSTART_LUA):
            return {"success": False, "error": "custom_autostart.lua not found"}
        if not new_name.strip():
            return {"success": False, "error": "Name cannot be empty"}
        escaped = _escape_lua_str(clean_cmd)
        try:
            with open(CUSTOM_AUTOSTART_LUA, "r", encoding="utf-8") as f:
                content = f.read()

            pattern = rf"(--\s*<qs_cmd_{re.escape(block_id)}>\n)(.*?)(\n\s*--\s*</qs_cmd_{re.escape(block_id)}>)"
            m = re.search(pattern, content, re.DOTALL)
            if not m:
                return {"success": False, "error": "Command block not found"}

            header, body, footer = m.group(1), m.group(2), m.group(3)
            body_lines = []
            replaced_name = False
            replaced_cmd = False
            for b_line in body.splitlines():
                if re.match(r"^\s*--\s*name:", b_line):
                    body_lines.append(f"    -- name: {new_name.strip()}")
                    replaced_name = True
                elif "hl.exec_cmd" in b_line:
                    prefix = DISABLED_PREFIX if DISABLED_PREFIX.strip() in b_line else ""
                    body_lines.append(f'    {prefix}hl.exec_cmd("{escaped}")')
                    replaced_cmd = True
                else:
                    body_lines.append(b_line)

            if not replaced_name:
                body_lines.insert(0, f"    -- name: {new_name.strip()}")
            if not replaced_cmd:
                body_lines.append(f'    hl.exec_cmd("{escaped}")')

            new_block = header + "\n".join(body_lines) + footer
            new_content = content[:m.start()] + new_block + content[m.end():]
            with open(CUSTOM_AUTOSTART_LUA, "w", encoding="utf-8") as f:
                f.write(new_content)
            return {"success": True, "cmd_id": cmd_id, "message": f"Updated '{new_name.strip()}'"}
        except Exception as e:
            return {"success": False, "error": str(e)}

    return {"success": False, "error": "Unknown command ID"}


def delete_hypr_cmd(cmd_id):
    if cmd_id.startswith("sys_"):
        if not os.path.isfile(AUTOSTART_LUA):
            return {"success": False, "error": "AutoStart.lua not found"}
        raw_key = "_".join(cmd_id.split("_")[2:])
        try:
            with open(AUTOSTART_LUA, "r", encoding="utf-8") as f:
                lines = f.readlines()

            pattern = re.compile(rf'^(\s*)(?:{re.escape(DISABLED_PREFIX.strip())}\s*)?(hl\.exec_cmd\(\s*["\']?{re.escape(raw_key)}["\']?\s*\).*)$')
            new_lines = []
            removed = False
            for line in lines:
                if not removed and pattern.match(line.rstrip("\r\n")):
                    removed = True
                    continue
                new_lines.append(line)

            if not removed:
                return {"success": False, "error": f"Command '{raw_key}' not found in AutoStart.lua"}

            with open(AUTOSTART_LUA, "w", encoding="utf-8") as f:
                f.writelines(new_lines)
            return {"success": True, "deleted": cmd_id, "message": f"Deleted '{raw_key}'"}
        except Exception as e:
            return {"success": False, "error": str(e)}

    if not cmd_id.startswith("custom_"):
        return {"success": False, "error": "Unknown command ID"}

    block_id = cmd_id.replace("custom_", "", 1)
    if not os.path.isfile(CUSTOM_AUTOSTART_LUA):
        return {"success": False, "error": "custom_autostart.lua not found"}

    try:
        with open(CUSTOM_AUTOSTART_LUA, "r", encoding="utf-8") as f:
            content = f.read()

        pattern = rf"\n?\s*--\s*<qs_cmd_{re.escape(block_id)}>.*?--\s*</qs_cmd_{re.escape(block_id)}>\n?"
        new_content = re.sub(pattern, "\n", content, flags=re.DOTALL)

        with open(CUSTOM_AUTOSTART_LUA, "w", encoding="utf-8") as f:
            f.write(new_content)

        return {"success": True, "deleted": cmd_id, "message": f"Deleted '{block_id}'"}
    except Exception as e:
        return {"success": False, "error": str(e)}


def test_run_cmd(cmd):
    if not cmd:
        return {"success": False, "error": "Empty command"}
    try:
        subprocess.Popen(
            cmd,
            shell=True,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            close_fds=True,
            start_new_session=True,
        )
        return {"success": True, "message": f"Started '{cmd}'"}
    except Exception as e:
        return {"success": False, "error": str(e)}


def main():
    if len(sys.argv) < 2:
        print(json.dumps({"success": False, "error": "No action specified"}))
        sys.exit(1)

    action = sys.argv[1]

    if action == "list":
        result = {
            "success": True,
            "hypr_commands": get_hyprland_commands(),
            "envs": get_env_vars(),
        }
        print(json.dumps(result, indent=2))

    elif action == "toggle_hypr_cmd":
        if len(sys.argv) < 4:
            print(json.dumps({"success": False, "error": "Usage: toggle_hypr_cmd <cmd_id> <true|false>"}))
            sys.exit(1)
        res = toggle_hypr_cmd(sys.argv[2], sys.argv[3].lower() == "true")
        print(json.dumps(res))

    elif action == "add_hypr_cmd":
        if len(sys.argv) < 4:
            print(json.dumps({"success": False, "error": "Usage: add_hypr_cmd <name> <cmd> [icon]"}))
            sys.exit(1)
        icon = sys.argv[4] if len(sys.argv) > 4 else ""
        res = add_hypr_cmd(sys.argv[2], sys.argv[3], icon)
        print(json.dumps(res))

    elif action == "edit_hypr_cmd":
        if len(sys.argv) < 5:
            print(json.dumps({"success": False, "error": "Usage: edit_hypr_cmd <cmd_id> <name> <cmd>"}))
            sys.exit(1)
        res = edit_hypr_cmd(sys.argv[2], sys.argv[3], sys.argv[4])
        print(json.dumps(res))

    elif action == "delete_hypr_cmd":
        if len(sys.argv) < 3:
            print(json.dumps({"success": False, "error": "Usage: delete_hypr_cmd <cmd_id>"}))
            sys.exit(1)
        res = delete_hypr_cmd(sys.argv[2])
        print(json.dumps(res))

    elif action == "set_env":
        if len(sys.argv) < 4:
            print(json.dumps({"success": False, "error": "Usage: set_env <key> <value> [old_key]"}))
            sys.exit(1)
        old_key = sys.argv[4] if len(sys.argv) > 4 else ""
        res = set_env_var(sys.argv[2], sys.argv[3], old_key)
        print(json.dumps(res))

    elif action == "delete_env":
        if len(sys.argv) < 3:
            print(json.dumps({"success": False, "error": "Usage: delete_env <key>"}))
            sys.exit(1)
        res = delete_env_var(sys.argv[2])
        print(json.dumps(res))

    elif action == "test_run":
        if len(sys.argv) < 3:
            print(json.dumps({"success": False, "error": "Usage: test_run <cmd>"}))
            sys.exit(1)
        res = test_run_cmd(" ".join(sys.argv[2:]))
        print(json.dumps(res))

    else:
        print(json.dumps({"success": False, "error": f"Unknown action '{action}'"}))
        sys.exit(1)


if __name__ == "__main__":
    main()
