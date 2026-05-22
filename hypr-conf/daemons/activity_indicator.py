#!/usr/bin/env python3
"""Activity indicator: polls PW for mic/speaker, /dev/video for cam, PID for recording.
BUG FIX: pw-dump JSON has spaces after colons — match '"state": "running"' not '"state":"running"'."""
from __future__ import annotations

import json
import logging
import os
import subprocess
import time
from pathlib import Path

BASE_DIR = Path.home() / "hypr-os-custom"
STATE_DIR = BASE_DIR / "state"
LOG_FILE = BASE_DIR / "logs" / "logic.log"

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[logging.FileHandler(LOG_FILE), logging.StreamHandler()],
)
log = logging.getLogger("activity")


def write_state(data: dict) -> None:
    path = STATE_DIR / "activity.json"
    try:
        path.write_text(json.dumps(data))
    except OSError as e:
        log.error("Failed to write activity: %s", e)


def run(cmd: list[str]) -> str:
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=10).stdout
    except Exception:
        return ""


def check_mic() -> bool:
    """Check if any capture node is running in PipeWire.
    pw-dump JSON format:  "state": "running"  (note the space after colon)"""
    dump = run(["pw-dump"])
    return '"capture"' in dump and '"state": "running"' in dump


def check_speaker() -> bool:
    dump = run(["pw-dump"])
    return '"playback"' in dump and '"state": "running"' in dump


def check_screen_recording() -> bool:
    return bool(run(["pgrep", "-x", "wf-recorder"]).strip())


def check_camera() -> bool:
    for video_dev in Path("/dev").glob("video*"):
        name_file = Path(f"/sys/class/video4linux/{video_dev.name}/name")
        if name_file.exists():
            name = name_file.read_text().strip().lower()
            if any(kw in name for kw in ("camera", "webcam", "usb")):
                return True
    return False


def main_loop() -> None:
    log.info("Activity indicator started")
    while True:
        try:
            state = {
                "mic": check_mic(),
                "speaker": check_speaker(),
                "recording": check_screen_recording(),
                "cam": check_camera(),
                "timestamp": time.time(),
            }
            write_state(state)
            time.sleep(3)
        except KeyboardInterrupt:
            break
        except Exception as e:
            log.error("Error: %s", e, exc_info=True)
            time.sleep(5)


if __name__ == "__main__":
    main_loop()
