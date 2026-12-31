#!/usr/bin/env python3
"""Shared status stream for every desktop bar; Hyprland events refresh immediately.

Use hyprctl rather than the native Hyprland service to support hyprland-lua.
Missing optional hardware/services produce empty fields instead of stopping UI.
"""
import json
import os
from pathlib import Path
import re
import shutil
import signal
import socket
import subprocess
import sys
import threading
import time


# The JSON workspace/client endpoints omit urgency in hyprland-lua.
URGENT_WORKSPACES = ('local ids = {}; for _, w in ipairs(hl.get_workspaces()) do '
                     'if w.has_urgent and w.id > 0 then table.insert(ids, w.id) end end; '
                     'return "[" .. table.concat(ids, ",") .. "]"')


def run(*args, timeout=2):
    try:
        return subprocess.run(args, capture_output=True, text=True,
                              timeout=timeout, check=False).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        return ""


def decode(value, default):
    try:
        return json.loads(value)
    except (ValueError, TypeError):
        return default


def read(path):
    try:
        return Path(path).read_text().strip()
    except OSError:
        return ""


def battery_rate(directory):
    """Draw in watts and minutes to empty/full; energy_* (µWh) or charge_* (µAh) sysfs."""
    def number(name):
        value = read(directory / name)
        return int(value) if value.lstrip("-").isdigit() else None
    power, now, full = number("power_now"), number("energy_now"), number("energy_full")
    if power is None or now is None or full is None:
        current, voltage = number("current_now"), number("voltage_now")
        now, full = number("charge_now"), number("charge_full")
        if current is None or voltage is None or now is None or full is None:
            return {"watts": None, "minutes": None}
        power = abs(current) * voltage // 1_000_000
        # Normalize charge (µAh) to energy (µWh) so the ratio below stays unit-free.
        now, full = now * voltage // 1_000_000, full * voltage // 1_000_000
    power = abs(power)
    state = read(directory / "status")
    remaining = now if state == "Discharging" else full - now if state == "Charging" else None
    minutes = round(remaining / power * 60) if power and remaining is not None and remaining > 0 else None
    return {"watts": round(power / 1_000_000, 1) if power else None, "minutes": minutes}


def discrete_gpus(root=Path("/sys/bus/pci/devices")):
    """Runtime PM state of discrete GPUs from sysfs; never wakes the GPU (unlike nvidia-smi)."""
    gpus = []
    for device in sorted(root.glob("*")):
        driver = Path(os.path.realpath(device / "driver")).name if (device / "driver").exists() else ""
        if read(device / "class").startswith("0x03") and driver in ("nvidia", "nouveau"):
            gpus.append({"name": "NVIDIA", "state": read(device / "power/runtime_status") or "unknown"})
    return gpus


def process_ticks(proc=Path("/proc")):
    """CPU ticks per app since boot, grouped by executable so multi-process apps count once."""
    ticks = {}
    for entry in proc.iterdir():
        if not entry.name.isdigit():
            continue
        try:
            stat = (entry / "stat").read_text()
            fields = stat[stat.rindex(")") + 2:].split()
            # Kernel threads (children of kthreadd) cannot be closed by the user.
            if fields[1] == "2" or entry.name == "2":
                continue
            used = int(fields[11]) + int(fields[12])  # utime + stime
            if not used:
                continue
            name = stat[stat.index("(") + 1:stat.rindex(")")]
            try:
                exe = Path(os.readlink(entry / "exe")).name.removesuffix(" (deleted)")
                # Versioned binaries (e.g. ".../versions/2.1.340") say less than the process name.
                if re.search(r"[A-Za-z]", exe):
                    name = exe
            except OSError:
                pass
        except (OSError, ValueError, IndexError):
            continue
        # Keyed by pid: process names can change between samples.
        ticks[entry.name] = (name, used)
    return ticks


def top_apps(before, after, seconds, limit=5):
    """Busiest apps between two process_ticks samples, as % of one core (like top)."""
    if not before or seconds <= 0:
        return []
    per_app = {}
    for pid, (name, used) in after.items():
        # A pid missing from the earlier sample started since then, so all its ticks are new.
        delta = used - before.get(pid, (name, 0))[1]
        if delta > 0:
            per_app[name] = per_app.get(name, 0) + delta
    hz = os.sysconf("SC_CLK_TCK")
    ranked = sorted(per_app.items(), key=lambda item: item[1], reverse=True)[:limit]
    return [{"name": name, "cpu": round(delta / hz / seconds * 100)} for name, delta in ranked
            if delta / hz / seconds >= 0.01]


def volume(target):
    value = run("wpctl", "get-volume", target)
    match = re.search(r"Volume: ([\d.]+)", value)
    return {"percent": round(float(match[1]) * 100) if match else None,
            "muted": "MUTED" in value}


def memory_percent(text):
    values = dict(re.findall(r"^(\w+):\s+(\d+)", text, re.M))
    total = int(values.get("MemTotal", 0))
    return round(100 * (1 - int(values.get("MemAvailable", 0)) / total)) if total else None


def cpu_sample(text):
    fields = [int(x) for x in text.splitlines()[0].split()[1:9]]
    return sum(fields), fields[3] + fields[4]


def brightness(value):
    """brightnessctl machine output: device,class,current,percent,max."""
    fields = value.splitlines()[0].split(',') if value else []
    if len(fields) >= 5:
        try:
            return max(0, min(100, round(float(fields[3].rstrip('%')))))
        except ValueError:
            pass
    return None


def device_name(value):
    match = re.search(r'node.description\s*=\s*"([^"\n]+)"', value)
    return match[1] if match else "Default device"


class Status:
    def __init__(self):
        self.previous_cpu = None
        self.previous_ticks = ({}, 0.0)
        self.slow_at = 0
        self.data = {}
        self.lock = threading.Lock()
        self.updates = None

    def slow(self):
        data = {}
        network = run("nmcli", "-t", "--escape", "no", "-f",
                      "TYPE,STATE,CONNECTION", "device", "status")
        data["network"] = "Offline"
        data["wifiNetwork"] = None
        wifi_present = False
        for line in network.splitlines():
            parts = line.split(":", 2)
            wifi_present = wifi_present or parts[0] == "wifi"
            if len(parts) == 3 and parts[1] == "connected" and parts[0] in ("wifi", "ethernet"):
                if data["network"] == "Offline":
                    data["network"] = parts[2]
                if parts[0] == "wifi":
                    data["wifiNetwork"] = parts[2]
        bluetooth = run("bluetoothctl", "show")
        data["bluetoothAvailable"] = bool(bluetooth)
        data["bluetooth"] = "Powered: yes" in bluetooth
        data["bluetoothDevices"] = run("bluetoothctl", "devices", "Connected")
        wifi = run("nmcli", "radio", "wifi")
        data["wifiEnabled"] = (wifi == "enabled") if wifi_present and wifi in ("enabled", "disabled") else None
        data["outputName"] = device_name(run("wpctl", "inspect", "@DEFAULT_AUDIO_SINK@"))
        data["inputName"] = device_name(run("wpctl", "inspect", "@DEFAULT_AUDIO_SOURCE@"))
        data["brightness"] = brightness(run("brightnessctl", "-c", "backlight", "-m"))
        profile = run("powerprofilesctl", "get")
        data["powerProfile"] = profile if profile in ("performance", "balanced", "power-saver") else None
        data["powerProfiles"] = re.findall(r'^\s*\*?\s*(performance|balanced|power-saver):',
                                           run("powerprofilesctl", "list"), re.M)
        runtime = Path(os.environ.get("XDG_RUNTIME_DIR", f"/tmp/dotfiles-{os.getuid()}"))
        data["powerMode"] = read(runtime / "battery-saver.mode") or "auto"
        modes = run("makoctl", "mode")
        data["dndAvailable"] = bool(modes)
        data["dnd"] = "do-not-disturb" in modes.splitlines()
        data["fan"] = decode(run("waybar-fan", "status"), {})
        data["saver"] = decode(run("battery-saver", "status"), {})
        batteries = []
        for directory in Path("/sys/class/power_supply").glob("*"):
            if read(directory / "type") == "Battery" and read(directory / "present") != "0":
                capacity = read(directory / "capacity")
                if capacity.isdigit():
                    batteries.append({"percent": int(capacity), "status": read(directory / "status"),
                                      **battery_rate(directory)})
        data["battery"] = batteries[0] if batteries else None
        data["gpus"] = discrete_gpus()
        ticks, stamp = process_ticks(), time.monotonic()
        before, then = self.previous_ticks
        data["topApps"] = top_apps(before, ticks, stamp - then)
        self.previous_ticks = (ticks, stamp)
        temperatures = []
        for directory in Path("/sys/class/hwmon").glob("hwmon*"):
            if read(directory / "name") in ("coretemp", "k10temp", "zenpower", "cpu_thermal"):
                for sensor in directory.glob("temp*_input"):
                    value = read(sensor)
                    if value.isdigit():
                        temperatures.append(int(value) / 1000)
        data["temperature"] = round(max(temperatures)) if temperatures else None
        disk = shutil.disk_usage("/")
        data["disk"] = round(disk.used / disk.total * 100)
        # Running capture streams, including camera/screen video and microphone.
        nodes = decode(run("pw-dump"), [])
        captures = set()
        for node in nodes:
            info = node.get("info", {})
            props = info.get("props", {})
            if info.get("state") == "running":
                media = props.get("media.class", "")
                if media == "Stream/Input/Audio":
                    captures.add("Mic")
                elif media == "Stream/Input/Video":
                    captures.add("Video")
        data["privacy"] = " · ".join(sorted(captures))
        with self.lock:
            self.data.update(data)

    def poll_slow(self, wake, refresh):
        # Own thread: these commands take ~0.5s and must not delay workspace events.
        while True:
            self.slow()
            wake.set()
            refresh.wait(10)
            refresh.clear()

    def sample(self):
        data = self.data
        now = time.monotonic()
        if now >= self.slow_at:
            self.slow()
            self.slow_at = now + 10
        # hyprland-lua does not support upstream's JSON batch request syntax.
        monitors = decode(run("hyprctl", "-j", "monitors"), [])
        if monitors:
            workspaces = decode(run("hyprctl", "-j", "workspaces"), [])
            devices = decode(run("hyprctl", "-j", "devices"), {})
            rules = decode(run("hyprctl", "-j", "workspacerules"), [])
            data["monitors"] = monitors
            data["workspaces"] = workspaces
            data["workspaceMonitorNames"] = {
                r["workspaceString"]: r["monitor"]
                for r in rules
                if r.get("enabled", True) and r.get("workspaceString", "").isdigit() and r.get("monitor")
            }
            data["urgentWorkspaceIds"] = decode(run("hyprctl", "-j", "repl", URGENT_WORKSPACES), [])
            ids = {w["id"] for w in workspaces if w.get("id", 0) > 0}
            ids.update(int(r["workspaceString"]) for r in rules
                       if r.get("workspaceString", "").isdigit() and r.get("enabled", True))
            data["workspaceIds"] = sorted(ids) or list(range(1, 11))
            keyboards = devices.get("keyboards", [])
            keyboard = next((k for k in keyboards if k.get("main")),
                            next((k for k in keyboards if k["name"] == "at-translated-set-2-keyboard"), {}))
            data["keyboard"] = keyboard.get("name", "")
            data["layout"] = "TH" if "Thai" in keyboard.get("active_keymap", "") else "EN"
        stat = read("/proc/stat")
        if stat:
            total, idle = cpu_sample(stat)
            if self.previous_cpu:
                old_total, old_idle = self.previous_cpu
                data["cpu"] = round(100 * (1 - (idle - old_idle) / max(1, total - old_total)))
            self.previous_cpu = total, idle
        data["memory"] = memory_percent(read("/proc/meminfo"))
        data["audio"] = volume("@DEFAULT_AUDIO_SINK@")
        data["mic"] = volume("@DEFAULT_AUDIO_SOURCE@")
        state_home = Path(os.environ.get("XDG_STATE_HOME", str(Path.home() / ".local/state")))
        data["light"] = read(state_home / "dotfiles/theme/current") == "light"
        data["updates"] = self.updates
        return data

    def check_updates(self):
        while True:
            if shutil.which("checkupdates"):
                try:
                    result = subprocess.run(["checkupdates"], capture_output=True,
                                            text=True, timeout=120, check=False)
                    self.updates = len(result.stdout.splitlines()) if result.returncode in (0, 2) else None
                except (OSError, subprocess.TimeoutExpired):
                    self.updates = None
            time.sleep(3600)


def watch_hyprland(wake):
    path = Path(os.environ.get("XDG_RUNTIME_DIR", "/tmp")) / "hypr" / os.environ.get("HYPRLAND_INSTANCE_SIGNATURE", "") / ".socket2.sock"
    while True:
        try:
            with socket.socket(socket.AF_UNIX) as connection:
                connection.connect(str(path))
                while connection.recv(65536):
                    wake.set()
        except OSError:
            pass
        time.sleep(2)


def main():
    status = Status()
    if "--once" in sys.argv:
        print(json.dumps(status.sample(), ensure_ascii=False))
        return
    wake = threading.Event()
    refresh = threading.Event()

    def refresh_status(*_):
        refresh.set()
        wake.set()

    signal.signal(signal.SIGUSR1, refresh_status)
    status.slow_at = float("inf")
    threading.Thread(target=watch_hyprland, args=(wake,), daemon=True).start()
    threading.Thread(target=status.poll_slow, args=(wake, refresh), daemon=True).start()
    threading.Thread(target=status.check_updates, daemon=True).start()
    wake.set()
    while True:
        wake.wait(2)
        wake.clear()
        with status.lock:
            line = json.dumps(status.sample(), ensure_ascii=False)
        print(line, flush=True)
        time.sleep(0.03)  # Coalesce compositor event bursts after emitting the first.


if __name__ == "__main__":
    try:
        main()
    except BrokenPipeError:
        pass
