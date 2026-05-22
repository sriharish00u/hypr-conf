#!/usr/bin/env python3
"""Persistent clipboard daemon: stores text + file paths permanently. Exposes DBus for AGS."""
from __future__ import annotations

import json
import logging
import os
import subprocess
import time
from pathlib import Path
from typing import Any

try:
    import dbus
    import dbus.service
    from dbus.mainloop.glib import DBusGMainLoop
    HAS_DBUS = True
except ImportError:
    HAS_DBUS = False

BASE_DIR = Path.home() / "hypr-os-custom"
CACHE_DIR = BASE_DIR / "cache" / "generated"
LOG_FILE = BASE_DIR / "logs" / "logic.log"
CLIPBOARD_FILE = CACHE_DIR / "clipboard.json"

CACHE_DIR.mkdir(parents=True, exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[logging.FileHandler(LOG_FILE), logging.StreamHandler()],
)
log = logging.getLogger("clipboard")


def load_store() -> list[dict[str, Any]]:
    try:
        if CLIPBOARD_FILE.exists():
            return json.loads(CLIPBOARD_FILE.read_text())
    except (json.JSONDecodeError, OSError) as e:
        log.warning("Failed to load store: %s", e)
    return []


def save_store(items: list[dict[str, Any]]) -> None:
    try:
        CLIPBOARD_FILE.write_text(json.dumps(items, indent=2))
    except OSError as e:
        log.error("Failed to save store: %s", e)


def fetch_cliphist() -> list[dict[str, Any]]:
    try:
        result = subprocess.run(["cliphist", "list"], capture_output=True, text=True, timeout=10)
        items = []
        for line in result.stdout.strip().splitlines():
            if line.strip():
                item_type = "text"
                text = line.strip()
                # Detect file paths
                if text.startswith("/") and Path(text).exists():
                    item_type = "file"
                elif text.startswith("http"):
                    item_type = "url"
                elif text.startswith("#"):
                    item_type = "tagged"
                items.append({"text": text, "type": item_type, "source": "cliphist"})
        return items
    except Exception as e:
        log.debug("cliphist error: %s", e)
        return []


def is_store_updated() -> bool:
    hist = fetch_cliphist()
    stored = load_store()
    if not hist:
        return False
    latest_hist = hist[0]["text"]
    latest_stored = stored[0]["text"] if stored else ""
    return latest_hist != latest_stored


def deduplicate(items: list[dict[str, Any]]) -> list[dict[str, Any]]:
    seen = set()
    unique = []
    for item in items:
        key = item.get("text", "")
        if key not in seen:
            seen.add(key)
            unique.append(item)
    return unique


# ── DBus Interface ──────────────────────────────────────────
if HAS_DBUS:

    class ClipboardDBus(dbus.service.Object):
        def __init__(self):
            bus_name = dbus.service.BusName("org.hypros.Clipboard", bus=dbus.SessionBus())
            super().__init__(bus_name, "/org/hypros/Clipboard")

        @dbus.service.method("org.hypros.Clipboard", in_signature="", out_signature="s")
        def get_items(self) -> str:
            return json.dumps(load_store())

        @dbus.service.method("org.hypros.Clipboard", in_signature="i", out_signature="")
        def delete_item(self, index: int) -> None:
            items = load_store()
            if 0 <= index < len(items):
                del items[index]
                save_store(items)

        @dbus.service.method("org.hypros.Clipboard", in_signature="", out_signature="")
        def delete_all(self) -> None:
            save_store([])
            subprocess.run(["cliphist", "wipe"], capture_output=True)

        @dbus.service.method("org.hypros.Clipboard", in_signature="s", out_signature="")
        def store_text(self, text: str) -> None:
            items = load_store()
            items.insert(0, {"text": text, "type": "text", "source": "persistent"})
            save_store(deduplicate(items[:200]))

        @dbus.service.method("org.hypros.Clipboard", in_signature="s", out_signature="")
        def store_file(self, path: str) -> None:
            items = load_store()
            items.insert(0, {"text": path, "type": "file", "source": "persistent"})
            save_store(deduplicate(items[:200]))

else:
    log.warning("dbus-python not available — DBus interface disabled")


def main_loop() -> None:
    log.info("Clipboard daemon started")
    last_check = 0.0

    if HAS_DBUS:
        from gi.repository import GLib
        DBusGMainLoop(set_as_default=True)

        dbus_ok = False
        for attempt in range(3):
            try:
                _ = ClipboardDBus()
                dbus_ok = True
                break
            except Exception as e:
                log.warning("DBus registration attempt %d/3 failed: %s", attempt + 1, e)
                time.sleep(2)

        if not dbus_ok:
            log.error("Could not register DBus service after 3 attempts — running without DBus")
        else:
            log.info("DBus service registered: org.hypros.Clipboard")

        loop = GLib.MainLoop()

        def poll():
            nonlocal last_check
            now = time.time()
            if now - last_check > 3:
                if is_store_updated():
                    items = fetch_cliphist()
                    if items:
                        merged = items + load_store()
                        save_store(deduplicate(merged[:200]))
                        log.debug("Clipboard updated: %d items", len(items))
                last_check = now
            return True

        GLib.timeout_add(1000, poll)
        loop.run()
    else:
        # Fallback: poll-based without DBus
        while True:
            try:
                now = time.time()
                if now - last_check > 3:
                    if is_store_updated():
                        items = fetch_cliphist()
                        if items:
                            merged = items + load_store()
                            save_store(deduplicate(merged[:200]))
                            log.debug("Clipboard updated: %d items", len(items))
                    last_check = now
                time.sleep(1)
            except KeyboardInterrupt:
                log.info("Clipboard daemon stopped")
                break
            except Exception as e:
                log.error("Error: %s", e, exc_info=True)
                time.sleep(5)


if __name__ == "__main__":
    main_loop()
