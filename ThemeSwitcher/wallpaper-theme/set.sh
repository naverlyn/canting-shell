#!/usr/bin/env sh
# Generate a quickshell "wallpaper" theme from an image, using matugen or wallust.
#
# It only writes the palette to wallpaper-theme.json - it does NOT switch the
# shell into wallpaper mode. quickshell live-reloads the file and, if you're in
# wallpaper mode, repaints instantly.
#
# To both regenerate the palette AND switch into wallpaper mode, call the IPC
# instead, which runs this script for you:
#     qs ipc call theme wallpaper <image>
#
# This script is the lower-level entry point if you only want to refresh the
# palette without changing mode (e.g. a wallpaper-daemon hook). For awws:
#     [daemon]
#     on_change = "~/.config/quickshell/theme-switcher/wallpaper-theme/set.sh %w"
#
# Force a specific tool with WALLPAPER_THEME_TOOL=matugen|wallust (default: auto).
set -eu

img=${1:-}
display_key=${2:-all}
orig_img=${3:-$img}
[ -n "$img" ] || { echo "set.sh: usage: set.sh <image> [display] [orig_image]" >&2; exit 1; }
[ -f "$img" ] || { echo "set.sh: no such image: $img" >&2; exit 1; }

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tool=${WALLPAPER_THEME_TOOL:-auto}

mode_flag="dark"
if [ -f "$HOME/.cache/.theme_mode" ] && [ "$(cat "$HOME/.cache/.theme_mode" 2>/dev/null)" = "Light" ]; then
  mode_flag="light"
fi

run_matugen() { matugen image "$img" -c "$dir/matugen/config.toml" -m "$mode_flag" --prefer saturation -q; }
run_wallust() { wallust run "$img" -d "$dir/wallust" -s -q; }

case "$tool" in
  matugen) run_matugen ;;
  wallust) run_wallust ;;
  auto)
    if command -v matugen >/dev/null 2>&1; then run_matugen
    elif command -v wallust >/dev/null 2>&1; then run_wallust
    else echo "set.sh: need matugen or wallust installed" >&2; exit 1
    fi ;;
  *) echo "set.sh: unknown WALLPAPER_THEME_TOOL=$tool" >&2; exit 1 ;;
esac

# Harmonize and soften palette for desktop UI
if [ -f "$dir/harmonize_palette.py" ] && command -v python3 >/dev/null 2>&1; then
  python3 "$dir/harmonize_palette.py" "$dir/../wallpaper-theme.json" "$img" 2>/dev/null || true
  python3 - "$dir/../wallpaper-theme.json" "$dir/../wallpaper-themes.json" "$display_key" "$orig_img" <<'PY' 2>/dev/null || true
import json, os, sys
src, dst, key, orig = sys.argv[1], sys.argv[2], (sys.argv[3] or "all").strip(), sys.argv[4]
with open(src, "r", encoding="utf-8") as f:
    pal = json.load(f)
if not isinstance(pal, dict) or not pal.get("bgBase"):
    sys.exit(0)
stem = os.path.splitext(os.path.basename(orig))[0] if orig else "Wallpaper"
label = f"{key} ({stem})" if key and key.lower() != "all" else f"All Displays ({stem})"
entry = dict(pal)
entry["name"] = label
entry["family"] = "Wallpaper"
entry["display"] = key or "all"
entry["wallpaper"] = orig

# Update active wallpaper-theme.json with display metadata
src_tmp = src + ".tmp"
with open(src_tmp, "w", encoding="utf-8") as f:
    json.dump(entry, f, indent=2)
os.replace(src_tmp, src)

# Upsert into per-monitor wallpaper-themes.json
data = {}
if os.path.exists(dst):
    try:
        with open(dst, "r", encoding="utf-8") as f:
            loaded = json.load(f)
            if isinstance(loaded, dict):
                data = loaded
    except Exception:
        data = {}
if not key or key.lower() == "all":
    data = {"all": entry}
else:
    data.pop("all", None)
    data[key] = entry
dst_tmp = dst + ".tmp"
with open(dst_tmp, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
os.replace(dst_tmp, dst)
PY
fi
