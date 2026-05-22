#!/usr/bin/env python3
"""Auto brightness: reads IIO ambient light sensor → brightnessctl."""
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
log = logging.getLogger("auto_brightness")


def find_sensor() -> Optional[Path]:
    """Find ambient light sensor via IIO or ACPI."""
    # IIO
    iio_dir = Path("/sys/bus/iio/devices")
    if iio_dir.exists():
        for dev in iio_dir.glob("iio:device*"):
            ill_file = dev / "in_illuminance_input"
            if ill_file.exists():
                return ill_file
            name_file = dev / "name"
            if name_file.exists() and "light" in name_file.read_text().lower():
                return ill_file
    # ACPI
    for acpi in Path("/sys/class/backlight").glob("*/brightness"):
        # use max_brightness to calculate
        return acpi
    return None


def lux_to_brightness(lux: int) -> int:
    if lux < 10:
        return 10
    elif lux < 50:
        return 20
    elif lux < 100:
        return 30
    elif lux < 200:
        return 40
    elif lux < 500:
        return 55
    elif lux < 1000:
        return 70
    elif lux < 5000:
        return 85
    else:
        return 100


def set_brightness(pct: int) -> None:
    try:
        subprocess.run(["brightnessctl", "set", f"{pct}%"], capture_output=True, timeout=10)
    except Exception as e:
        log.debug("brightnessctl failed: %s", e)


def main_loop() -> None:
    sensor = find_sensor()

    if sensor is None:
        log.info("No light sensor found — auto-brightness disabled (no-op)")
        while True:
            try:
                time.sleep(60)
            except KeyboardInterrupt:
                break
        return

    log.info("Auto-brightness started (sensor: %s)", sensor)
    last_brightness = -1

    while True:
        try:
            raw = int(sensor.read_text().strip())
            target = lux_to_brightness(raw)
            if target != last_brightness:
                set_brightness(target)
                log.info("Lux: %d → %d%%", raw, target)
                last_brightness = target
            time.sleep(10)
        except KeyboardInterrupt:
            break
        except Exception as e:
            log.error("Error: %s", e, exc_info=True)
            time.sleep(30)


if __name__ == "__main__":
    main_loop()
