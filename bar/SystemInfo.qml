pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property string cpuUsage: "0%"
  property string memoryUsage: "0%"
  property string networkInfo: "Disconnected"
  property string networkType: "disconnected"
  property string networkDownSpeed: "0 B/s"
  property string networkUpSpeed: "0 B/s"
  property string networkDownCompact: "0B"
  property string networkUpCompact: "0B"
  property bool hasBattery: false
  property int batteryLevelRaw: 0
  property string batteryLevel: "0%"
  property string batteryIcon: "󰂎"
  property bool batteryCharging: false
  property string temperature: "0°C"
  property string gpuUsage: "0%"
  property string gpuTemp: "0°C"
  property string gpuVram: "0%"
  property string diskUsage: "0%"
  property string weatherInfo: "Loading..."
  property string detectedWeatherLocation: ""
  property string _cachedWeatherCond: ""
  property string _cachedWeatherTemp: ""
  property string _cachedWeatherFeels: ""
  property string _cachedWeatherHum: ""
  property string _cachedWeatherWind: ""
  property string _cachedWeatherKey: ""
  property double _cachedWeatherMs: 0
  readonly property string effectiveWeatherLocation: {
    const cfg = (typeof BarConfig !== "undefined" && BarConfig.weatherLocation)
      ? BarConfig.weatherLocation.trim()
      : "";
    return cfg !== "" ? cfg : root.detectedWeatherLocation;
  }
  property bool idleInhibited: false

  function toggleIdleInhibitor() {
    root.idleInhibited = !root.idleInhibited;
  }

  function setIdleInhibitor(active) {
    root.idleInhibited = Boolean(active);
  }

  property real _prevCpuTotal: 0
  property real _prevCpuIdle: 0
  property real _prevNetRx: -1
  property real _prevNetTx: -1
  property real _prevNetTime: 0

  function formatSpeed(bytesPerSec, compact) {
    if (isNaN(bytesPerSec) || bytesPerSec < 0) bytesPerSec = 0;
    if (bytesPerSec >= 1048576) {
      const v = (bytesPerSec / 1048576).toFixed(1).replace(/\.0$/, "");
      return compact ? (v + "M") : (v + " MB/s");
    } else if (bytesPerSec >= 1024) {
      const v = Math.round(bytesPerSec / 1024);
      return compact ? (v + "K") : (v + " KB/s");
    } else {
      const v = Math.round(bytesPerSec);
      return compact ? (v + "B") : (v + " B/s");
    }
  }

  // Consolidated fast-polling process (CPU, Memory, Network, Battery, Temperature)
  Process {
    id: fastStatsProc
    command: [
      "sh", "-c",
      "head -n 1 /proc/stat; " +
      "awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2} END {if (t>0) printf \"MEM:%.1f%%\\n\", ((t-a)/t)*100.0; else print \"MEM:0%\"}' /proc/meminfo; " +
      "awk 'NR>2 {sub(/:/, \"\", $1); if ($1 != \"lo\") {rx += $2; tx += $10}} END {printf \"NETBW:%.0f:%.0f\\n\", rx, tx}' /proc/net/dev; " +
      "net_t=\"disconnected\"; net_i=\"\"; " +
      "for dev in /sys/class/net/*; do " +
      "[ \"$(basename \"$dev\")\" = \"lo\" ] && continue; " +
      "if [ -f \"$dev/carrier\" ] && [ \"$(cat \"$dev/carrier\" 2>/dev/null)\" = \"1\" ]; then " +
      "n=\"$(basename \"$dev\")\"; " +
      "if [ -d \"$dev/wireless\" ] || [ -f \"$dev/phy80211/name\" ] || [ \"${n#wl}\" != \"$n\" ]; then " +
      "net_t=\"wifi\"; net_i=\"$n\"; " +
      "if command -v iwgetid >/dev/null 2>&1; then s=$(iwgetid -r \"$n\" 2>/dev/null || true); [ -n \"$s\" ] && net_i=\"$s\"; fi; " +
      "break; " +
      "else net_t=\"ethernet\"; net_i=\"Ethernet\"; break; fi; fi; done; " +
      "if [ \"$net_t\" = \"wifi\" ] && [ \"$net_i\" = \"$n\" ] && command -v nmcli >/dev/null 2>&1; then " +
      "s=$(nmcli -t -f active,ssid dev wifi 2>/dev/null | awk -F: '$1==\"yes\"{print $2; exit}'); [ -n \"$s\" ] && net_i=\"$s\"; fi; " +
      "echo \"NET:$net_t:$net_i\"; " +
      "bat_c=\"\"; bat_s=\"\"; for b in /sys/class/power_supply/BAT*; do if [ -f \"$b/capacity\" ]; then bat_c=$(cat \"$b/capacity\" 2>/dev/null); bat_s=$(cat \"$b/status\" 2>/dev/null); break; fi; done; " +
      "if [ -n \"$bat_c\" ]; then printf 'BAT:%s:%s\\n' \"$bat_c\" \"${bat_s:-Discharging}\"; else echo 'BAT:NONE'; fi; " +
      "t=\"\"; for f in /sys/class/hwmon/hwmon*/temp1_input /sys/class/thermal/thermal_zone*/temp; do " +
      "if [ -f \"$f\" ]; then v=$(cat \"$f\" 2>/dev/null || true); if [ -n \"$v\" ] && [ \"$v\" -gt 0 ] 2>/dev/null; then t=\"$((v / 1000))°C\"; break; fi; fi; done; " +
      "if [ -z \"$t\" ]; then t=$(sensors 2>/dev/null | grep -E 'Package id 0|Tctl|Composite' | head -1 | awk '{print $2}' | sed 's/+//' || true); fi; " +
      "echo \"TEMP:${t:-N/A}\""
    ]
    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.trim().split("\n")
        for (let i = 0; i < lines.length; i++) {
          const line = lines[i].trim()
          if (line.startsWith("cpu ")) {
            const parts = line.split(/\s+/)
            if (parts.length >= 5) {
              let total = 0
              for (let j = 1; j < parts.length; j++) {
                total += parseInt(parts[j]) || 0
              }
              const idle = (parseInt(parts[4]) || 0) + (parseInt(parts[5]) || 0)
              if (root._prevCpuTotal > 0 && total > root._prevCpuTotal) {
                const totalDelta = total - root._prevCpuTotal
                const idleDelta = idle - root._prevCpuIdle
                const pct = Math.max(0, Math.min(100, ((totalDelta - idleDelta) / totalDelta) * 100))
                root.cpuUsage = pct.toFixed(1).replace(/\.0$/, "") + "%"
              }
              root._prevCpuTotal = total
              root._prevCpuIdle = idle
            }
          } else if (line.startsWith("MEM:")) {
            root.memoryUsage = line.substring(4)
          } else if (line.startsWith("NETBW:")) {
            const rest = line.substring(6)
            const parts = rest.split(":")
            const rx = parseFloat(parts[0]) || 0
            const tx = parseFloat(parts[1]) || 0
            const now = Date.now()
            if (root._prevNetRx >= 0 && root._prevNetTime > 0 && now > root._prevNetTime) {
              const dt = (now - root._prevNetTime) / 1000.0
              const rxRate = Math.max(0, (rx - root._prevNetRx) / dt)
              const txRate = Math.max(0, (tx - root._prevNetTx) / dt)
              root.networkDownSpeed = root.formatSpeed(rxRate, false)
              root.networkUpSpeed = root.formatSpeed(txRate, false)
              root.networkDownCompact = root.formatSpeed(rxRate, true)
              root.networkUpCompact = root.formatSpeed(txRate, true)
            }
            root._prevNetRx = rx
            root._prevNetTx = tx
            root._prevNetTime = now
          } else if (line.startsWith("NET:")) {
            const rest = line.substring(4)
            const colonIdx = rest.indexOf(":")
            const type = rest.substring(0, colonIdx)
            const info = rest.substring(colonIdx + 1)
            root.networkType = type
            root.networkInfo = info || "Disconnected"
          } else if (line === "BAT:NONE") {
            root.hasBattery = false
            root.batteryLevelRaw = 0
            root.batteryLevel = ""
            root.batteryCharging = false
          } else if (line.startsWith("BAT:")) {
            const rest = line.substring(4)
            const colonIdx = rest.indexOf(":")
            const level = parseInt(rest.substring(0, colonIdx))
            if (isNaN(level)) {
              root.hasBattery = false
              continue
            }
            const status = (rest.substring(colonIdx + 1) || "Discharging").trim()

            root.hasBattery = true
            root.batteryLevelRaw = level
            root.batteryLevel = level + "%"
            root.batteryCharging = status === "Charging"

            if (root.batteryCharging) root.batteryIcon = ""
            else if (level >= 90) root.batteryIcon = "󰁹"
            else if (level >= 80) root.batteryIcon = "󰂂"
            else if (level >= 70) root.batteryIcon = "󰂁"
            else if (level >= 60) root.batteryIcon = "󰂀"
            else if (level >= 50) root.batteryIcon = "󰁿"
            else if (level >= 40) root.batteryIcon = "󰁾"
            else if (level >= 30) root.batteryIcon = "󰁽"
            else if (level >= 20) root.batteryIcon = "󰁼"
            else if (level >= 10) root.batteryIcon = "󰁻"
            else root.batteryIcon = "󰁺"
          } else if (line.startsWith("TEMP:")) {
            root.temperature = line.substring(5) || "N/A"
          }
        }
      }
    }
  }

  // Disk Usage
  Process {
    id: diskProc
    command: ["sh", "-c", "df -h / | awk 'NR==2 {print $(NF-1)}'"]
    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        const res = text.trim()
        if (res) root.diskUsage = res
      }
    }
  }

  // Weather Location (auto-IP fallback when BarConfig.weatherLocation is blank)
  Process {
    id: locationProc
    command: ["sh", Qt.resolvedUrl("scripts/weather_location.sh").toString().replace(/^file:\/\//, ""), "false"]
    running: false

    stdout: StdioCollector {
      onStreamFinished: {
        const res = text.trim();
        if (res) {
          root.detectedWeatherLocation = res;
        }
        root._fetchWeatherWithLocation(root.effectiveWeatherLocation);
      }
    }
  }

  // Weather Info
  Process {
    id: weatherProc
    running: false

    stdout: StdioCollector {
      onStreamFinished: {
        const res = text.trim()
        if (res && res.length > 0 && !res.includes("Unknown location") && !res.includes("500 Internal") && !res.includes("502 Bad") && !res.includes("503 Service") && !res.includes("404 Not")) {
          root.weatherInfo = res
        } else if (!root.weatherInfo || root.weatherInfo === "Loading...") {
          root.weatherInfo = "󰖐 N/A"
        }
      }
    }
  }

  function _fetchWeatherWithLocation(loc) {
    const u = (typeof BarConfig !== "undefined" && BarConfig.weatherUnit === "u") ? "u" : "m";
    const reqLoc = (loc || "").trim().replace(/\s+/g, "+").replace(/"/g, "");
    weatherProc.command = ["sh", "-c", "loc=\"" + reqLoc + "\"; w=$(curl -s --connect-timeout 5 \"https://wttr.in/${loc}?format=4&" + u + "\" 2>/dev/null | grep -v '<' | tr -d '\\n' | sed -E 's/^[[:space:]]+|[[:space:]]+$//g'); [ -n \"$w\" ] && echo \"$w\" || echo '󰖐 N/A'"];
    weatherProc.running = true;
  }

  function refreshWeather() {
    const cfg = (typeof BarConfig !== "undefined" && BarConfig.weatherLocation)
      ? BarConfig.weatherLocation.trim()
      : "";
    if (cfg !== "") {
      root._fetchWeatherWithLocation(cfg);
    } else if (!locationProc.running) {
      locationProc.running = true;
    }
  }

  Component.onCompleted: root.refreshWeather()

  function refreshDisk() {
    diskProc.running = true
  }

  Process {
    id: gpuProc
    command: [
      "sh", "-c",
      "if command -v nvidia-smi >/dev/null 2>&1; then " +
      "g=$(nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -n1); " +
      "if [ -n \"$g\" ]; then echo \"GPU:$g\"; fi; " +
      "else " +
      "for c in /sys/class/drm/card[0-9]/device; do " +
      "if [ -f \"$c/gpu_busy_percent\" ]; then " +
      "gu=$(cat \"$c/gpu_busy_percent\" 2>/dev/null || echo 0); " +
      "gt=0; for tf in \"$c\"/hwmon/hwmon*/temp1_input; do [ -f \"$tf\" ] && gt=$(($(cat \"$tf\" 2>/dev/null || echo 0)/1000)) && break; done; " +
      "echo \"GPU:$gu, $gt, 0, 0\"; break; fi; done; fi"
    ]
    running: root.gpuActive
    stdout: StdioCollector {
      onStreamFinished: {
        const line = text.trim();
        if (line.startsWith("GPU:")) {
          const gParts = line.substring(4).split(",");
          if (gParts.length >= 2) {
            const gu = parseInt((gParts[0] || "0").trim());
            const gt = parseInt((gParts[1] || "0").trim());
            root.gpuUsage = (isNaN(gu) ? 0 : gu) + "%";
            root.gpuTemp = (isNaN(gt) || gt <= 0) ? "N/A" : (gt + "°C");
            if (gParts.length >= 4) {
              const mu = parseFloat((gParts[2] || "0").trim());
              const mt = parseFloat((gParts[3] || "0").trim());
              if (mt > 0 && !isNaN(mu)) {
                root.gpuVram = Math.round((mu / mt) * 100) + "%";
              }
            }
          }
        }
      }
    }
  }

  readonly property bool gpuActive: BarConfig.barVisible && (BarConfig.isWidgetInAnyBar("gpu") || Boolean(BarConfig.hasDynamicIslandSystemActive))

  // Update timer (fast polling for CPU, Mem, Net, Battery, Temp)
  Timer {
    interval: Math.max(1, (BarConfig.hwPollInterval || 2)) * 1000
    running: BarConfig.barVisible
    repeat: true
    onTriggered: {
      if (!fastStatsProc.running) fastStatsProc.running = true
      if (root.gpuActive && !gpuProc.running) gpuProc.running = true
    }
  }

  // Disk update timer (every 30 seconds)
  Timer {
    interval: 30000
    running: BarConfig.barVisible
    repeat: true
    onTriggered: {
      if (!diskProc.running) diskProc.running = true;
      gc();
    }
  }

  // Weather update timer (configurable interval)
  Timer {
    interval: Math.max(5, (BarConfig.weatherIntervalMinutes || 15)) * 60 * 1000
    running: BarConfig.barVisible
    repeat: true
    onTriggered: {
      root.refreshWeather();
    }
  }
}
