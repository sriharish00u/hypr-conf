#!/usr/bin/env python3
"""Master daemon: time-based themes, update checks, fan curves, charging limit, hibernate restore."""
from __future__ import annotations

import json
import logging
import os
import subprocess
import time
from datetime import datetime
from pathlib import Path
from typing import Any, Optional

BASE_DIR = Path.home() / "hypr-os-custom"
LOG_FILE = BASE_DIR / "logs" / "logic.log"
STATE_DIR = BASE_DIR / "state"
CACHE_DIR = BASE_DIR / "cache" / "generated"

STATE_DIR.mkdir(parents=True, exist_ok=True)
CACHE_DIR.mkdir(parents=True, exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[logging.FileHandler(LOG_FILE), logging.StreamHandler()],
)
log = logging.getLogger("logic")


def read_state(name: str) -> Optional[str]:
    path = STATE_DIR / name
    try:
        return path.read_text().strip()
    except FileNotFoundError:
        return None


def write_state(name: str, content: str) -> None:
    (STATE_DIR / name).write_text(content)


def run(cmd: list[str], timeout: int = 30) -> str:
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return result.stdout.strip()
    except Exception as e:
        log.debug("Command failed: %s — %s", " ".join(cmd), e)
        return ""


def time_based_theme() -> Optional[str]:
    hour = time.localtime().tm_hour
    if 5 <= hour < 8:
        return "dynamic/dawn"
    elif 8 <= hour < 17:
        return "dynamic/day"
    elif 17 <= hour < 20:
        return "dynamic/dusk"
    else:
        return "dynamic/night"


def apply_theme(theme: str) -> None:
    script = BASE_DIR / "scripts" / "themes.sh"
    run([str(script), "--apply", theme])
    log.info("Applied theme: %s", theme)


def check_updates() -> int:
    """Check for available updates. Returns count."""
    result = run(["checkupdates"])
    if result:
        count = len(result.splitlines())
        if count > 0:
            run(["notify-send", "Updates", f"{count} package(s) available"])
            log.info("Updates: %d packages", count)
        return count
    return 0


def auto_remove_orphans() -> None:
    """Remove orphaned packages automatically (weekly)."""
    orphans = run(["pacman", "-Qtdq"])
    if orphans and orphans.strip():
        count = len(orphans.splitlines())
        log.info("Removing %d orphaned packages", count)
        run(["sudo", "pacman", "-Rns", "--noconfirm"] + orphans.splitlines())
        run(["notify-send", "Cleanup", f"Removed {count} orphaned packages"])


def fan_curve() -> None:
    """Simple fan curve based on CPU temp."""
    for hwmon in Path("/sys/class/hwmon").glob("hwmon*/temp1_input"):
        try:
            raw = int(hwmon.read_text().strip())
            temp = raw // 1000
            pct = 30
            if temp > 80:
                pct = 100
            elif temp > 70:
                pct = 80
            elif temp > 60:
                pct = 60
            elif temp > 50:
                pct = 40
            run([str(BASE_DIR / "scripts" / "fan.sh"), "--speed", str(pct)])
            log.debug("Fan curve: %d°C → %d%%", temp, pct)
            break
        except (ValueError, OSError, FileNotFoundError):
            continue


def check_charging_limit() -> None:
    """Detect and log charging limit via sysfs."""
    for charge_control in Path("/sys/class/power_supply").glob("*/charge_control_end_threshold"):
        try:
            limit = int(charge_control.read_text().strip())
            write_state("charge_limit", str(limit))
            if limit < 100:
                log.info("Charging limit: %d%%", limit)
            break
        except (ValueError, OSError):
            continue


def restore_state_after_hibernate() -> None:
    """Restore wallpaper and mode after resume from hibernate."""
    last_wp = read_state("last_wallpaper")
    if last_wp and Path(last_wp).exists():
        run(["swww", "img", last_wp, "--transition-type", "wipe"])

    last_mode = read_state("current_mode") or "default"
    if last_mode != "default":
        run([str(BASE_DIR / "scripts" / "modes.sh"), last_mode])

    log.info("State restored after hibernate")


def track_app_usage(app: str) -> None:
    """Log app usage to a JSON file for analytics."""
    usage_file = CACHE_DIR / "app_usage.json"
    try:
        if usage_file.exists():
            data: dict[str, Any] = json.loads(usage_file.read_text())
        else:
            data = {}
        today = datetime.now().strftime("%Y-%m-%d")
        if today not in data:
            data[today] = {}
        data[today][app] = data[today].get(app, 0) + 1
        # Keep 90 days
        dates = sorted(data.keys())
        if len(dates) > 90:
            for d in dates[: len(dates) - 90]:
                del data[d]
        usage_file.write_text(json.dumps(data, indent=2))
    except Exception as e:
        log.debug("App usage error: %s", e)


def detect_running_apps() -> None:
    """Scan for active XDG windows and log their classes."""
    try:
        clients = run(["hyprctl", "clients", "-j"])
        if clients:
            import json as j
            data = j.loads(clients)
            for c in data:
                app_class = c.get("class", "")
                if app_class and "ags" not in app_class.lower():
                    track_app_usage(app_class)
    except Exception:
        pass


def main_loop() -> None:
    log.info("Logic daemon started")
    theme_applied_today = ""
    last_update_check = 0
    last_orphan_check = 0
    hibernate_restored = False

    while True:
        try:
            now = time.time()
            current_mode = read_state("current_mode") or "default"

            # ── Theme cycling ──────────────────────────
            theme = time_based_theme()
            if theme and theme != theme_applied_today:
                day_id = time.strftime("%Y-%m-%d")
                if theme_applied_today != day_id:
                    if current_mode in ("default", "coding", "study"):
                        apply_theme(theme)
                        theme_applied_today = day_id

            # ── Update check (hourly) ──────────────────
            if now - last_update_check > 3600:
                check_updates()
                last_update_check = now

            # ── Orphan cleanup (weekly) ────────────────
            if now - last_orphan_check > 604800:
                auto_remove_orphans()
                last_orphan_check = now

            # ── Hibernate restore ──────────────────────
            if not hibernate_restored:
                boot_time = run(["uptime", "-s"])
                if boot_time:
                    hibernate_restored = True
                    restore_state_after_hibernate()

            # ── Fan curve ──────────────────────────────
            if current_mode != "gaming":
                fan_curve()

            # ── Charging limit ─────────────────────────
            check_charging_limit()

            # ── App usage log (every 5 min) ────────────
            if int(now) % 300 < 30:
                detect_running_apps()

            time.sleep(30)

        except KeyboardInterrupt:
            log.info("Daemon stopped")
            break
        except Exception as e:
            log.error("Daemon error: %s", e, exc_info=True)
            time.sleep(30)


if __name__ == "__main__":
    main_loop()
