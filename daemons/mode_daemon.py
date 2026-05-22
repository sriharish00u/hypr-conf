#!/usr/bin/env python3
"""Mode daemon: watches state/current_mode, applies mode-specific hypridle + system settings."""
from __future__ import annotations

import logging
import os
import subprocess
import time
from pathlib import Path
from typing import Optional

BASE_DIR = Path.home() / "hypr-os-custom"
LOG_FILE = BASE_DIR / "logs" / "logic.log"

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[logging.FileHandler(LOG_FILE), logging.StreamHandler()],
)
log = logging.getLogger("mode_daemon")

HYPRIDLE_PID_FILE = Path("/tmp/hypridle_pid")


def read_state(name: str) -> Optional[str]:
    path = BASE_DIR / "state" / name
    try:
        return path.read_text().strip()
    except FileNotFoundError:
        return None


def run(cmd: list[str]) -> str:
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=15).stdout.strip()
    except Exception as e:
        log.debug("cmd failed: %s", e)
        return ""


def kill_hypridle() -> None:
    """Kill hypridle process."""
    run(["killall", "hypridle"])


def start_hypridle() -> None:
    """Start hypridle."""
    run(["hypridle"])


def get_active_displays() -> list[str]:
    """Get list of connected display outputs."""
    out = run(["hyprctl", "monitors", "-j"])
    try:
        import json
        monitors = json.loads(out)
        return [m.get("name", "") for m in monitors if m.get("name")]
    except Exception:
        return []


def apply_mode_settings(mode: str) -> None:
    """Apply per-mode settings on the fly."""
    log.info("Applying mode: %s", mode)

    if mode == "study":
        # No screen off — kill hypridle entirely
        kill_hypridle()
        # Enable VFR
        run(["hyprctl", "keyword", "misc:vfr", "true"])
        run(["notify-send", "Mode: Study", "Screen idle disabled"])

    elif mode == "coding":
        # Night-light + standard idle
        run(["killall", "wlsunset"])
        run(["wlsunset", "-t", "3500", "-T", "4000"])
        start_hypridle()
        run(["notify-send", "Mode: Coding", "Night-light 3500K"])

    elif mode == "battery":
        # Aggressive power saving
        for app in ["steam", "discord", "firefox", "spotify"]:
            run(["pkill", "-f", app])
        run(["brightnessctl", "set", "40%"])
        if os.path.exists("/usr/bin/cpupower"):
            run(["sudo", "cpupower", "frequency-set", "-g", "powersave"])
        # Shorter idle timeouts
        kill_hypridle()
        run(["notify-send", "Mode: Battery", "Powersave, dimmed display"])

    elif mode == "gaming":
        # Performance, no idle
        kill_hypridle()
        run(["killall", "wlsunset"])
        if os.path.exists("/usr/bin/cpupower"):
            run(["sudo", "cpupower", "frequency-set", "-g", "performance"])
        run(["hyprctl", "keyword", "misc:vfr", "false"])
        run(["notify-send", "Mode: Gaming", "Performance mode, no idle"])

    elif mode == "presentation":
        # DND + no idle
        run(["swaync-client", "-dn"])
        kill_hypridle()
        run(["notify-send", "Mode: Presentation", "DND on, no idle"])

    elif mode in ("default", "reset"):
        # Restore everything
        run(["killall", "wlsunset"])
        start_hypridle()
        if os.path.exists("/usr/bin/cpupower"):
            run(["sudo", "cpupower", "frequency-set", "-g", "schedutil"])
        run(["swaync-client", "-df"])
        run(["hyprctl", "keyword", "misc:vfr", "true"])
        run(["brightnessctl", "set", "100%"])
        run(["notify-send", "Mode: Default", "All settings restored"])


def main_loop() -> None:
    log.info("Mode daemon started")
    previous: Optional[str] = None

    while True:
        try:
            current = read_state("current_mode")
            if current and current != previous:
                apply_mode_settings(current)
                previous = current
            time.sleep(3)
        except KeyboardInterrupt:
            break
        except Exception as e:
            log.error("Error: %s", e, exc_info=True)
            time.sleep(5)


if __name__ == "__main__":
    main_loop()
