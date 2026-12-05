#!/usr/bin/env bash
set -uo pipefail

cmd="${1:-status}"
mode="${2:-screen}"

pid_file="/tmp/qs_screen_recorder.pid"
path_file="/tmp/qs_screen_recorder.path"

is_running() {
    if [ -f "$pid_file" ]; then
        local pid
        pid="$(cat "$pid_file" 2>/dev/null || true)"
        if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
            return 0
        fi
        rm -f "$pid_file"
    fi
    return 1
}

stop_recording() {
    if ! is_running; then
        rm -f "$pid_file" "$path_file"
        exit 0
    fi
    local pid file
    pid="$(cat "$pid_file" 2>/dev/null || true)"
    file="$(cat "$path_file" 2>/dev/null || true)"
    kill -INT "$pid" 2>/dev/null || true
    for _ in $(seq 1 25); do
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.1
    done
    if kill -0 "$pid" 2>/dev/null; then
        kill -TERM "$pid" 2>/dev/null || true
    fi
    rm -f "$pid_file"
    if [ -n "$file" ] && [ -f "$file" ]; then
        resp="$(timeout 10 notify-send -t 10000 -a "Screen Recorder" -A "action1=Open" -A "action2=Delete" -h "string:x-canonical-private-synchronous:rec-notify" "Recording Saved" "$(basename "$file")")" || resp=""
        case "$resp" in
            action1) xdg-open "$file" >/dev/null 2>&1 & ;;
            action2) rm -f "$file" ;;
        esac
    else
        notify-send -a "Screen Recorder" "Recording Stopped" "Saved to Recordings"
    fi
    rm -f "$path_file"
}

start_recording() {
    if is_running; then
        stop_recording
        exit 0
    fi

    sleep 0.2

    local dir fps audio tool
    dir="$(xdg-user-dir VIDEOS 2>/dev/null || echo "$HOME/Videos")/Recordings"
    fps="60"
    audio="1"
    tool="wf-recorder"

    local cfg="$HOME/.config/quickshell/screenshot_config.json"
    if [ -f "$cfg" ]; then
        eval "$(python3 - "$cfg" <<'PYEOF' 2>/dev/null
import json, os, shlex, sys
try:
    d = json.load(open(sys.argv[1]))
    rd = os.path.expanduser(str(d.get("recordingDirectory") or ""))
    if rd: print("dir=" + shlex.quote(rd))
    fps = int(d.get("recordingFps") or 60)
    print("fps=" + shlex.quote(str(max(15, min(240, fps)))))
    print("audio=" + ("1" if d.get("recordingAudio", True) else "0"))
    rt = str(d.get("recorderTool") or "wf-recorder").strip()
    if rt in ("wf-recorder", "gpu-screen-recorder", "wl-screenrec"):
        print("tool=" + shlex.quote(rt))
except Exception:
    pass
PYEOF
)"
    fi

    # Resolve available recorder backend (preferred first, then fallback)
    if ! command -v "$tool" >/dev/null 2>&1; then
        local found=""
        for cand in wf-recorder wl-screenrec gpu-screen-recorder; do
            if command -v "$cand" >/dev/null 2>&1; then
                found="$cand"
                break
            fi
        done
        if [ -z "$found" ]; then
            notify-send -u critical -a "Screen Recorder" "No Recorder Installed" "Install wf-recorder, wl-screenrec, or gpu-screen-recorder to record screen."
            exit 1
        fi
        tool="$found"
    fi

    mkdir -p "$dir"
    local ts file geom output_name sink_monitor
    ts="$(date "+%d-%b_%H-%M-%S")"
    file="$dir/Recording_${ts}.mp4"
    geom=""
    output_name="$(hyprctl monitors -j 2>/dev/null | python3 -c "import json,sys; ms=json.load(sys.stdin); f=[m['name'] for m in ms if m.get('focused')]; print(f[0] if f else (ms[0]['name'] if ms else ''))" 2>/dev/null || true)"

    if [ "$mode" = "region" ]; then
        geom="$(slurp 2>&1)" || exit 0
    fi

    sink_monitor=""
    if [ "$audio" = "1" ] && command -v pactl >/dev/null 2>&1; then
        local def_sink
        def_sink="$(pactl get-default-sink 2>/dev/null || true)"
        if [ -n "$def_sink" ]; then
            sink_monitor="${def_sink}.monitor"
        fi
    fi

    local rec_args=()
    if [ "$tool" = "wf-recorder" ]; then
        rec_args=(wf-recorder -r "$fps" -f "$file")
        [ -n "$geom" ] && rec_args+=(-g "$geom")
        [ -z "$geom" ] && [ -n "$output_name" ] && rec_args+=(-o "$output_name")
        if [ "$audio" = "1" ]; then
            if [ -n "$sink_monitor" ]; then
                rec_args+=(--audio="$sink_monitor")
            else
                rec_args+=(--audio)
            fi
        fi
    elif [ "$tool" = "wl-screenrec" ]; then
        rec_args=(wl-screenrec --max-fps "$fps" -f "$file")
        [ -n "$geom" ] && rec_args+=(-g "$geom")
        [ -z "$geom" ] && [ -n "$output_name" ] && rec_args+=(-o "$output_name")
        if [ "$audio" = "1" ]; then
            rec_args+=(--audio)
            [ -n "$sink_monitor" ] && rec_args+=(--audio-device "$sink_monitor")
        fi
    elif [ "$tool" = "gpu-screen-recorder" ]; then
        local win_arg="screen"
        [ -n "$output_name" ] && win_arg="$output_name"
        rec_args=(gpu-screen-recorder -w "$win_arg" -f "$fps" -o "$file")
        if [ "$audio" = "1" ]; then
            rec_args+=(-a default_output)
        fi
    fi

    printf '%s' "$file" > "$path_file"
    nohup "${rec_args[@]}" >/dev/null 2>&1 &
    local rec_pid=$!
    printf '%s' "$rec_pid" > "$pid_file"
    notify-send -t 2500 -a "Screen Recorder" -h "string:x-canonical-private-synchronous:rec-notify" "Recording Started" "Using ${tool} (${fps} FPS)"
}

case "$cmd" in
    status)
        if is_running; then echo "recording"; else echo "idle"; fi
        ;;
    start)
        start_recording
        ;;
    stop)
        stop_recording
        ;;
    toggle)
        if is_running; then stop_recording; else start_recording; fi
        ;;
    *)
        echo "Usage: record.sh [status|start|stop|toggle] [screen|region]" >&2
        exit 1
        ;;
esac
