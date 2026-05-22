# Full Codebase

Total files included: 134

---

# FILE: `cache/generated/clipboard.json`

```json
[]

```

---

# FILE: `code.py`

```python
import os
from pathlib import Path

# =========================================================
# CONFIG
# =========================================================

ROOT_DIR = "."
OUTPUT_FILE = "code.md"

EXCLUDED_DIRS = {
    ".git",
    "node_modules",
    "__pycache__",
    ".venv",
    "venv",
    "dist",
    "build",
}

EXCLUDED_BINARY_EXTENSIONS = {
    ".png", ".jpg", ".jpeg", ".gif", ".webp",
    ".mp4", ".mp3", ".wav", ".ogg",
    ".ttf", ".otf", ".woff", ".woff2",
    ".zip", ".tar", ".gz", ".7z",
    ".iso", ".img", ".bin"
}

MAX_FILE_SIZE = 2 * 1024 * 1024  # 2MB


# =========================================================
# HELPERS
# =========================================================

def is_binary(path: Path):
    if path.suffix.lower() in EXCLUDED_BINARY_EXTENSIONS:
        return True

    try:
        with open(path, "rb") as f:
            chunk = f.read(4096)
        chunk.decode("utf-8")
        return False
    except UnicodeDecodeError:
        try:
            chunk.decode("latin-1")
            return False
        except:
            return True
    except:
        return True


def safe_read(path: Path):
    encodings = ["utf-8", "latin-1", "cp1252"]

    for enc in encodings:
        try:
            return path.read_text(encoding=enc)
        except:
            continue

    return ""


def get_language(ext):
    mapping = {
        ".py": "python",
        ".js": "javascript",
        ".ts": "typescript",
        ".json": "json",
        ".scss": "scss",
        ".css": "css",
        ".html": "html",
        ".md": "markdown",
        ".sh": "bash",
        ".fish": "fish",
        ".conf": "ini",
        ".toml": "toml",
        ".yuck": "lisp",
        ".rasi": "css",
        ".service": "ini",
        ".timer": "ini",
        ".ini": "ini",
    }
    return mapping.get(ext.lower(), "text")


# =========================================================
# START
# =========================================================

all_files = []

for root, dirs, files in os.walk(ROOT_DIR):
    dirs[:] = [d for d in dirs if d not in EXCLUDED_DIRS]

    for file in files:
        path = Path(root) / file

        if path.name == OUTPUT_FILE:
            continue

        if not path.exists():
            continue

        if path.stat().st_size == 0:
            continue

        if path.stat().st_size > MAX_FILE_SIZE:
            continue

        if is_binary(path):
            continue

        all_files.append(path)

all_files = sorted(all_files)

# =========================================================
# WRITE OUTPUT
# =========================================================

with open(OUTPUT_FILE, "w", encoding="utf-8") as md:
    md.write("# Full Codebase\n\n")
    md.write(f"Total files included: {len(all_files)}\n\n")
    md.write("---\n\n")

    for file_path in all_files:
        relative = file_path.relative_to(ROOT_DIR)
        print(f"Adding: {relative}")

        ext = file_path.suffix
        lang = get_language(ext)
        content = safe_read(file_path)

        if not content.strip():
            continue

        md.write(f"# FILE: `{relative}`\n\n")
        md.write("```" + lang + "\n")
        md.write(content)
        md.write("\n```\n\n")
        md.write("---\n\n")

print(f"\nGenerated: {OUTPUT_FILE}")

```

---

# FILE: `configs/ags/config.js`

```javascript
const { App, Window } = ags;
const { Widget } = ags;

import TopBar from './widgets/topbar.js';
import Dock from './widgets/dock.js';
import Calendar from './widgets/calendar.js';
import Notifications from './widgets/notifications.js';
import QuickSettings from './widgets/quicksettings.js';
import Launcher from './widgets/launcher.js';
import Clipboard from './widgets/clipboard.js';
import PowerMenu from './widgets/powermenu.js';
import Overview from './widgets/overview.js';
import Dashboard from './widgets/dashboard.js';
import Recording from './widgets/recording.js';
import Media from './widgets/media.js';
import Emoji from './widgets/emoji.js';

const style = `
@import '${App.configDir}/style/main.scss';
`;

App.applyCss(style);

const windows = [
  TopBar(),
  Dock(),
  Calendar(),
  Notifications(),
  QuickSettings(),
  Launcher(),
  Clipboard(),
  PowerMenu(),
  Overview(),
  Dashboard(),
  Recording(),
  Media(),
  Emoji(),
];

windows.forEach(w => App.addWindow(w));

App.run();

```

---

# FILE: `configs/ags/services/activity.js`

```javascript
const { Service } = ags;

class ActivityService extends Service {
  static { Service.register(this); }

  micActive = false;
  camActive = false;
  speakerActive = false;
  screenRecording = false;

  constructor() {
    super();
    this._poll();
    setInterval(() => this._poll(), 3000);
  }

  _poll() {
    try {
      const pwDump = Utils.exec('pw-dump 2>/dev/null || echo ""');
      this.micActive = pwDump.includes('"capture"') && pwDump.includes('"state": "running"');
      this.speakerActive = pwDump.includes('"playback"') && pwDump.includes('"state": "running"');
      this.camActive = Utils.exec('ls /dev/video* 2>/dev/null || true').split('\n').filter(Boolean).some(d => {
        const info = Utils.exec(`cat /sys/class/video4linux/$(basename ${d})/name 2>/dev/null || true`);
        return info.toLowerCase().includes('camera');
      });
      this.screenRecording = Utils.exec('pgrep -x wf-recorder 2>/dev/null && echo yes || echo no').trim() === 'yes';
      this.notify('changed');
    } catch {
      // pw-dump not available
    }
  }
}

const Activity = new ActivityService();
export default Activity;

```

---

# FILE: `configs/ags/services/audio.js`

```javascript
const { Service } = ags;

class AudioService extends Service {
  static { Service.register(this); }

  volume = 70;
  muted = false;
  micVolume = 70;
  micMuted = false;

  constructor() {
    super();
    this._update();
  }

  _update() {
    try {
      const vol = Utils.exec('pamixer --get-volume');
      this.volume = parseInt(vol) || 70;
      this.muted = Utils.exec('pamixer --get-mute').trim() === 'true';
      this.micVolume = parseInt(Utils.exec('pamixer --default-source --get-volume')) || 70;
      this.micMuted = Utils.exec('pamixer --default-source --get-mute').trim() === 'true';
      this.notify('changed');
    } catch {
      // pipewire not ready
    }
  }

  setVolume(v) {
    Utils.exec(`pamixer --set-volume ${v}`);
    this._update();
  }

  toggleMute() {
    Utils.exec('pamixer -t');
    this._update();
  }

  toggleMicMute() {
    Utils.exec('pamixer --default-source -t');
    this._update();
  }
}

const Audio = new AudioService();
export default Audio;

```

---

# FILE: `configs/ags/services/battery.js`

```javascript
const { Service } = ags;

class BatteryService extends Service {
  static { Service.register(this); }

  percent = 100;
  charging = false;
  health = 95;
  chargeLimit = 100;

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 30000);
  }

  _update() {
    try {
      const info = Utils.exec('upower -i $(upower -e | grep BAT)');
      const pctMatch = info.match(/percentage:\s+(\d+)%/);
      if (pctMatch) this.percent = parseInt(pctMatch[1]);
      this.charging = info.includes('state:charging') || info.includes('state:pending-charge');
      this.notify('changed');
    } catch {
      // no battery
    }
  }
}

const Battery = new BatteryService();
export default Battery;

```

---

# FILE: `configs/ags/services/bluetooth.js`

```javascript
const { Service } = ags;

class BluetoothService extends Service {
  static { Service.register(this); }

  connected = false;
  devices = [];

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 10000);
  }

  _update() {
    try {
      const info = Utils.exec('bluetoothctl show');
      this.connected = info.includes('Powered: yes');
      const devicesOut = Utils.exec('bluetoothctl devices Connected');
      this.devices = devicesOut.split('\n').filter(l => l.trim()).map(l => {
        const m = l.match(/Device\s+(\S+)\s+(.+)/);
        return m ? { mac: m[1], name: m[2] } : null;
      }).filter(Boolean);
      this.notify('changed');
    } catch {
      // bluetooth not available
    }
  }

  toggle() {
    Utils.exec(this.connected ? 'bluetoothctl power off' : 'bluetoothctl power on');
    this._update();
  }
}

const Bluetooth = new BluetoothService();
export default Bluetooth;

```

---

# FILE: `configs/ags/services/brightness.js`

```javascript
const { Service } = ags;

class BrightnessService extends Service {
  static { Service.register(this); }

  value = 80;

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 5000);
  }

  _update() {
    try {
      const out = Utils.exec('brightnessctl info');
      const pctMatch = out.match(/Current brightness:\s+\d+\s+\((\d+)%\)/);
      if (pctMatch) this.value = parseInt(pctMatch[1]);
      this.notify('changed');
    } catch {
      // no backlight
    }
  }

  set(v) {
    Utils.exec(`brightnessctl set ${v}%`);
    this._update();
  }
}

const Brightness = new BrightnessService();
export default Brightness;

```

---

# FILE: `configs/ags/services/clipboard.js`

```javascript
const { Service } = ags;

class ClipboardService extends Service {
  static { Service.register(this); }

  items = [];
  permanentItems = [];

  constructor() {
    super();
    this._load();
    setInterval(() => this._load(), 5000);
  }

  _load() {
    try {
      const out = Utils.exec('cliphist list');
      this.items = out.split('\n').filter(l => l.trim()).slice(0, 50);
      this.notify('changed');
    } catch {
      // cliphist not ready
    }
  }

  read(index) {
    Utils.exec(`cliphist decode <<< "${this.items[index]}" | wl-copy`);
  }

  delete(index) {
    Utils.exec(`cliphist delete <<< "${this.items[index]}"`);
    this._load();
  }

  wipe() {
    Utils.exec('cliphist wipe');
    this.items = [];
    this.notify('changed');
  }
}

const Clipboard = new ClipboardService();
export default Clipboard;

```

---

# FILE: `configs/ags/services/fan.js`

```javascript
const { Service } = ags;

class FanService extends Service {
  static { Service.register(this); }

  speed = 0;
  status = 'unknown';

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 10000);
  }

  _update() {
    try {
      const hwmonDirs = Utils.exec('ls /sys/class/hwmon/ 2>/dev/null || true').split('\n').filter(Boolean);
      for (const dir of hwmonDirs) {
        const name = Utils.exec(`cat /sys/class/hwmon/${dir}/name 2>/dev/null || true`).trim();
        if (name.toLowerCase().includes('fan') || name.toLowerCase().includes('nbfc')) {
          const input = `/sys/class/hwmon/${dir}/fan1_input`;
          if (Utils.exec(`test -f ${input} && echo yes || echo no`).trim() === 'yes') {
            this.speed = parseInt(Utils.exec(`cat ${input}`)) || 0;
            this.status = 'running';
            this.notify('changed');
            return;
          }
        }
      }
      this.status = 'unavailable';
    } catch {
      this.status = 'unavailable';
    }
  }

  setSpeed(pct) {
    Utils.exec(`fan.sh --speed ${pct}`);
    this._update();
  }

  on() { Utils.exec('fan.sh --on'); this._update(); }
  off() { Utils.exec('fan.sh --off'); this._update(); }
}

const Fan = new FanService();
export default Fan;

```

---

# FILE: `configs/ags/services/modes.js`

```javascript
const { Service } = ags;

class ModesService extends Service {
  static { Service.register(this); }

  mode = 'default';

  constructor() {
    super();
    this._load();
    setInterval(() => this._load(), 5000);
  }

  _load() {
    try {
      const f = Utils.exec('cat ~/hypr-os-custom/state/current_mode 2>/dev/null || echo default').trim();
      if (f !== this.mode) {
        this.mode = f;
        this.notify('changed');
      }
    } catch {
      this.mode = 'default';
    }
  }

  apply(mode) {
    Utils.exec(`modes.sh ${mode}`);
    this.mode = mode;
    this.notify('changed');
  }
}

const Modes = new ModesService();
export default Modes;

```

---

# FILE: `configs/ags/services/network.js`

```javascript
const { Service } = ags;

class NetworkService extends Service {
  static { Service.register(this); }

  ssid = '';
  strength = 0;
  ethernet = false;
  vpn = false;

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 15000);
  }

  _update() {
    try {
      const wifiInfo = Utils.exec('nmcli -t -f active,ssid,signal dev wifi list 2>/dev/null || true');
      for (const line of wifiInfo.split('\n')) {
        const parts = line.split(':');
        if (parts[0] === 'yes') {
          this.ssid = parts[1] || '';
          this.strength = parseInt(parts[2]) || 0;
        }
      }
      this.ethernet = Utils.exec('nmcli -t -f type,state dev status 2>/dev/null || true').split('\n').some(l => l.includes('ethernet:connected'));
      this.vpn = Utils.exec('nmcli -t -f type,state dev status 2>/dev/null || true').split('\n').some(l => l.includes('vpn:connected'));
      this.notify('changed');
    } catch {
      // nmcli not available
    }
  }
}

const Network = new NetworkService();
export default Network;

```

---

# FILE: `configs/ags/services/notifications.js`

```javascript
const { Service } = ags;

class NotificationsService extends Service {
  static { Service.register(this); }

  count = 0;
  notifications = [];

  constructor() {
    super();
    this._poll();
    setInterval(() => this._poll(), 2000);
  }

  _poll() {
    try {
      const info = Utils.exec('swaync-client --count 2>/dev/null || echo 0');
      this.count = parseInt(info) || 0;
      this.notify('changed');
    } catch {
      this.count = 0;
    }
  }

  toggle() {
    Utils.exec('swaync-client -t');
  }

  clear() {
    Utils.exec('swaync-client -C');
  }

  openPanel() {
    Utils.exec('swaync-client -op');
  }
}

const Notifications = new NotificationsService();
export default Notifications;

```

---

# FILE: `configs/ags/services/ocr.js`

```javascript
const { Service } = ags;

class OcrService extends Service {
  static { Service.register(this); }

  running = false;
  lastResult = '';

  constructor() {
    super();
  }

  capture() {
    if (this.running) return;
    this.running = true;
    this.notify('changed');

    try {
      Utils.execAsync('grim -g "$(slurp)" - | tesseract stdin stdout 2>/dev/null | wl-copy')
        .then(text => {
          this.lastResult = text.trim();
          this.running = false;
          this.notify('changed');
          Utils.notify('OCR Complete', this.lastResult.slice(0, 100));
        })
        .catch(() => {
          this.running = false;
          this.notify('changed');
        });
    } catch {
      this.running = false;
      this.notify('changed');
    }
  }
}

const Ocr = new OcrService();
export default Ocr;

```

---

# FILE: `configs/ags/services/recording.js`

```javascript
const { Service } = ags;

class RecordingService extends Service {
  static { Service.register(this); }

  active = false;
  type = '';

  constructor() {
    super();
    this._poll();
    setInterval(() => this._poll(), 2000);
  }

  _poll() {
    try {
      const hasPid = Utils.exec('pgrep -x wf-recorder 2>/dev/null && echo yes || echo no').trim() === 'yes';
      if (hasPid !== this.active) {
        this.active = hasPid;
        this.notify('changed');
      }
    } catch {
      if (this.active) {
        this.active = false;
        this.notify('changed');
      }
    }
  }
}

const Recording = new RecordingService();
export default Recording;

```

---

# FILE: `configs/ags/services/updates.js`

```javascript
const { Service } = ags;

class UpdatesService extends Service {
  static { Service.register(this); }

  count = 0;
  packages = [];

  constructor() {
    super();
    this._check();
    setInterval(() => this._check(), 3600000);
  }

  _check() {
    try {
      const out = Utils.exec('checkupdates 2>/dev/null || true');
      this.packages = out.split('\n').filter(l => l.trim());
      this.count = this.packages.length;
      this.notify('changed');
      if (this.count > 0) {
        Utils.notify('Updates Available', `${this.count} package(s) can be upgraded.`);
      }
    } catch {
      this.count = 0;
      this.packages = [];
    }
  }
}

const Updates = new UpdatesService();
export default Updates;

```

---

# FILE: `configs/ags/services/wallpaper.js`

```javascript
const { Service } = ags;

class WallpaperService extends Service {
  static { Service.register(this); }

  current = '';

  constructor() {
    super();
    this._load();
  }

  _load() {
    try {
      this.current = Utils.exec('cat ~/hypr-os-custom/state/last_wallpaper 2>/dev/null || echo ""').trim();
      this.notify('changed');
    } catch {
      this.current = '';
    }
  }

  set(path) {
    Utils.exec(`swww img "${path}" --transition-type wipe --transition-duration 2`);
    Utils.exec(`echo "${path}" > ~/hypr-os-custom/state/last_wallpaper`);
    this.current = path;
    this.notify('changed');
  }

  random() {
    Utils.exec('wallpaper.sh --random');
    this._load();
  }
}

const Wallpaper = new WallpaperService();
export default Wallpaper;

```

---

# FILE: `configs/ags/services/weather.js`

```javascript
const { Service } = ags;

class WeatherService extends Service {
  static { Service.register(this); }

  data = null;
  lastFetch = 0;

  constructor() {
    super();
    this.fetch();
  }

  async fetch() {
    const now = Date.now();
    if (now - this.lastFetch < 1800000) return;

    try {
      const resp = await Utils.fetch('https://wttr.in/?format=j1');
      this.data = JSON.parse(resp);
      this.lastFetch = now;
      this.notify('changed');
    } catch {
      // offline
    }
  }

  get temp() {
    return this.data?.current_condition?.[0]?.temp_C || '--';
  }

  get desc() {
    return this.data?.current_condition?.[0]?.weatherDesc?.[0]?.value || 'Unknown';
  }

  get humidity() {
    return this.data?.current_condition?.[0]?.humidity || '--';
  }

  get windSpeed() {
    return this.data?.current_condition?.[0]?.windspeedKmph || '--';
  }
}

const Weather = new WeatherService();
export default Weather;

```

---

# FILE: `configs/ags/style/main.scss`

```scss
$font-mona: 'Mona Sans', sans-serif;
$font-jetbrains: 'JetBrains Mono Nerd', monospace;

$dark-bg: #1e1e2e;
$dark-surface: #313244;
$dark-overlay: #45475a;
$dark-text: #cdd6f4;
$dark-subtext: #a6adc8;
$dark-primary: #89b4fa;
$dark-secondary: #cba6f7;
$dark-accent: #f5c2e7;
$dark-green: #a6e3a1;
$dark-red: #f38ba8;
$dark-yellow: #f9e2af;

$light-bg: #eff1f5;
$light-surface: #e6e9ef;
$light-overlay: #ccd0da;
$light-text: #4c4f69;
$light-subtext: #5c5f77;
$light-primary: #1e66f5;
$light-secondary: #8839ef;
$light-accent: #ea76cb;
$light-green: #40a02b;
$light-red: #d20f39;
$light-yellow: #df8e1d;

$radius-sm: 8px;
$radius-md: 12px;
$radius-lg: 18px;
$radius-xl: 24px;

$shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
$shadow-lg: 0 8px 24px rgba(0, 0, 0, 0.4);

$transition-fast: 150ms ease;
$transition-normal: 250ms ease;
$transition-slow: 400ms cubic-bezier(0.25, 0.1, 0.25, 1);

@mixin surface {
  background-color: $dark-surface;
  border-radius: $radius-md;
  box-shadow: $shadow;
}

@mixin surface-blur {
  background-color: rgba($dark-surface, 0.85);
  backdrop-filter: blur(16px);
  border-radius: $radius-md;
}

@mixin pill {
  padding: 4px 12px;
  border-radius: 999px;
  font-size: 12px;
  font-family: $font-mona;
}

* {
  all: unset;
  font-family: $font-mona;
  font-size: 13px;
  color: $dark-text;
}

window {
  background-color: transparent;
}

.topbar {
  background-color: rgba($dark-bg, 0.7);
  backdrop-filter: blur(20px);
  border-bottom: 1px solid rgba($dark-overlay, 0.3);
  min-height: 36px;
  padding: 0 12px;
}

.dock {
  background-color: rgba($dark-bg, 0.8);
  backdrop-filter: blur(24px);
  border-radius: $radius-xl;
  border: 1px solid rgba($dark-overlay, 0.4);
  padding: 8px;
  margin: 0 64px;
  min-height: 52px;
}

.calendar-popup {
  @include surface-blur;
  padding: 16px;
  min-width: 320px;
}

.notification-popup {
  @include surface-blur;
  padding: 12px;
  min-width: 360px;
  border-radius: $radius-lg;
  border-left: 3px solid $dark-primary;
}

.quicksettings-panel {
  @include surface-blur;
  padding: 16px;
  min-width: 300px;
  border-radius: $radius-lg;
}

.launcher-window {
  @include surface-blur;
  padding: 20px;
  min-width: 600px;
  min-height: 500px;
  border-radius: $radius-lg;
}

.clipboard-window {
  @include surface-blur;
  padding: 16px;
  min-width: 400px;
  min-height: 300px;
  border-radius: $radius-lg;
}

.powermenu-window {
  @include surface-blur;
  padding: 24px;
  border-radius: $radius-xl;
}

.overview-window {
  background-color: rgba($dark-bg, 0.9);
  backdrop-filter: blur(32px);
}

.dashboard-window {
  background-color: rgba($dark-bg, 0.85);
  backdrop-filter: blur(24px);
  border-radius: $radius-lg;
  padding: 20px;
}

.recording-indicator {
  @include pill;
  background-color: $dark-red;
  color: $dark-bg;
  font-weight: bold;
}

.media-widget {
  @include surface;
  padding: 12px;
  min-width: 300px;
}

.emoji-picker {
  @include surface-blur;
  padding: 12px;
  border-radius: $radius-lg;
  min-width: 400px;
  min-height: 350px;
}

button {
  border-radius: $radius-sm;
  padding: 6px 12px;
  transition: background-color $transition-fast;

  &:hover {
    background-color: rgba($dark-overlay, 0.5);
  }

  &:active {
    background-color: rgba($dark-primary, 0.2);
  }
}

.toggle-active {
  background-color: $dark-primary;
  color: $dark-bg;
}

.progress-bar {
  background-color: $dark-overlay;
  border-radius: 999px;
  min-height: 6px;

  trough {
    background-color: $dark-overlay;
    border-radius: 999px;
  }

  progress {
    background-color: $dark-primary;
    border-radius: 999px;
  }
}

.workspace-pill {
  @include pill;
  background-color: rgba($dark-overlay, 0.4);
  color: $dark-subtext;
  margin: 0 2px;
  transition: all $transition-fast;
}

.workspace-pill-active {
  background-color: $dark-primary;
  color: $dark-bg;
  min-width: 24px;
}

.workspace-pill-occupied {
  background-color: rgba($dark-secondary, 0.4);
  color: $dark-text;
}

.green-dot {
  background-color: #22c55e;
  border-radius: 999px;
  min-width: 8px;
  min-height: 8px;
}

scrollbar {
  background-color: transparent;
  border-radius: 999px;

  slider {
    background-color: $dark-overlay;
    border-radius: 999px;
    min-width: 4px;
  }
}

```

---

# FILE: `configs/ags/widgets/calendar.js`

```javascript
const { Widget, App, Utils, Variable } = ags;
const { Box, Button, Label, Window, Scrollable } = Widget;

const clock = Variable('', {
  poll: [1000, ['date', '+%H:%M:%S']],
});

const ms = Variable('', {
  poll: [100, ['date', '+%3N']],
});

const date = Variable('', {
  poll: [60000, ['date', '+%A, %B %d %Y']],
});

const cal = Variable('', {
  poll: [3600000, ['cal']],
});

export default () => Window({
  name: 'calendar',
  className: 'calendar-popup',
  anchor: ['top'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [40, 0, 0, 0],
  child: Box({
    vertical: true,
    spacing: 12,
    children: [
      Label({
        className: 'calendar-clock',
        label: clock.bind(),
      }),
      Label({
        className: 'calendar-ms',
        label: ms.bind(),
      }),
      Label({
        className: 'calendar-date',
        label: date.bind(),
      }),
      Box({
        className: 'calendar-grid',
        children: [
          Label({ label: cal.bind() }),
        ],
      }),
      Box({
        vertical: true,
        spacing: 4,
        children: [
          Label({ label: 'Notifications', className: 'section-title' }),
          Scrollable({
            vscroll: 'always',
            child: Box({ vertical: true, spacing: 4 }),
          }),
        ],
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/clipboard.js`

```javascript
const { Widget, App } = ags;
const { Box, Button, Label, Scrollable, Window } = Widget;

const clipItems = [
  { text: 'Example copied text #tag1 #important' },
  { text: '/home/user/file.pdf' },
  { text: 'Another clipboard entry #tag2' },
];

export default () => Window({
  name: 'clipboard',
  className: 'clipboard-window',
  anchor: ['center'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [100, 300],
  child: Box({
    vertical: true,
    spacing: 8,
    children: [
      Box({
        spacing: 6,
        children: [
          Label({ label: 'Clipboard History', className: 'section-title' }),
          Box({ hexpand: true }),
          Button({ label: 'Clear All', onClicked: () => Utils.exec('cliphist wipe') }),
        ],
      }),
      Scrollable({
        vscroll: 'always',
        child: Box({
          vertical: true,
          spacing: 2,
          children: clipItems.map(item => Button({
            onClicked: () => { Utils.exec(`echo "${item.text}" | wl-copy`); },
            child: Box({
              spacing: 6,
              children: [
                Label({ label: item.text, xalign: 0, hexpand: true }),
                Button({ label: '✕', onClicked: () => {} }),
              ],
            }),
          })),
        }),
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/dashboard.js`

```javascript
const { Widget, App, Utils, Variable } = ags;
const { Box, Button, Label, ProgressBar, Window, Scrollable } = Widget;

const cpuVar = Variable(0, {
  poll: [2000, () => {
    try {
      const idle = Utils.exec('cat /proc/stat | grep "^cpu " | awk \'{print $5}\'');
      const total = Utils.exec('cat /proc/stat | grep "^cpu " | awk \'{total=0; for(i=2;i<=NF;i++) total+=$i; print total}\'');
      return 1 - parseInt(idle) / parseInt(total);
    } catch { return 0; }
  }],
});

const memVar = Variable(0, {
  poll: [2000, () => {
    try {
      const info = Utils.exec("cat /proc/meminfo | awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf \"%.2f\", 1-a/t}'");
      return parseFloat(info) || 0;
    } catch { return 0; }
  }],
});

const diskVar = Variable(0, {
  poll: [60000, () => {
    try {
      const usage = Utils.exec("df / | awk 'NR==2{print $5}' | tr -d '%'");
      return parseInt(usage) / 100 || 0;
    } catch { return 0; }
  }],
});

const tempVar = Variable('N/A', {
  poll: [10000, () => {
    try {
      return Utils.exec("cat /sys/class/hwmon/hwmon*/temp1_input 2>/dev/null | head -1 | awk '{printf \"%.0f°C\", $1/1000}'");
    } catch { return 'N/A'; }
  }],
});

const fanVar = Variable('N/A', {
  poll: [10000, () => {
    try {
      return Utils.exec("cat /sys/class/hwmon/hwmon*/fan1_input 2>/dev/null | head -1 | awk '{print $1 \" RPM\"}'");
    } catch { return 'N/A'; }
  }],
});

const calVar = Variable('', {
  poll: [3600000, ['cal']],
});

import Weather from '../services/weather.js';
import Battery from '../services/battery.js';
import Network from '../services/network.js';

const WifiIndicator = () => Label({
  label: Network.bind('wifi').as(w => w ? '' : '睊'),
});

const BatteryIndicator = () => Label({
  label: Battery.bind('percent').as(p => {
    const icons = ['', '', '', '', ''];
    return icons[Math.min(Math.floor(p / 25), 4)] + ' ' + p + '%';
  }),
});

export default () => Window({
  name: 'dashboard',
  className: 'dashboard-window',
  anchor: ['center'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [60, 150],
  child: Scrollable({
    vscroll: 'always',
    child: Box({
      vertical: true,
      spacing: 16,
      css: 'min-width: 700px; padding: 16px;',
      children: [
        Label({ label: 'Dashboard', className: 'section-title', css: 'font-size: 22px;' }),

        Box({
          spacing: 12,
          children: [
            Box({
              vertical: true, spacing: 4, hexpand: true,
              children: [
                Label({ label: 'Weather', className: 'section-subtitle' }),
                Label({ label: Weather.bind('weather').as(w => w || 'Loading...') }),
              ],
            }),
            Box({ hexpand: true }),
            Box({
              vertical: true, spacing: 4,
              children: [
                Label({ label: 'CPU' }),
                ProgressBar({ className: 'progress-bar', value: cpuVar.bind() }),
              ],
            }),
            Box({
              vertical: true, spacing: 4,
              children: [
                Label({ label: 'RAM' }),
                ProgressBar({ className: 'progress-bar', value: memVar.bind() }),
              ],
            }),
            Box({
              vertical: true, spacing: 4,
              children: [
                Label({ label: 'Disk' }),
                ProgressBar({ className: 'progress-bar', value: diskVar.bind() }),
              ],
            }),
          ],
        }),

        Box({
          spacing: 12,
          children: [
            Box({ vertical: true, spacing: 2, hexpand: true, children: [Label({ label: 'Temp: ' + tempVar.bind() }), Label({ label: 'Fan: ' + fanVar.bind() })] }),
            Box({ vertical: true, spacing: 2, hexpand: true, children: [WifiIndicator(), BatteryIndicator()] }),
          ],
        }),

        Box({
          vertical: true, spacing: 6,
          children: [
            Label({ label: 'Clipboard Preview', className: 'section-subtitle' }),
            Label({
              label: Variable('').poll(2000, ['cat', Utils.HOME + '/hypr-os-custom/cache/generated/clipboard.json']).bind().as(v => {
                try { const items = JSON.parse(v); return items.slice(0, 5).map(i => i.text || i).join('\n') || 'Empty'; }
                catch { return 'Last 5 items...'; }
              }),
              css: 'font-family: monospace; font-size: 12px;',
              wrap: true,
              maxWidthChars: 60,
            }),
          ],
        }),

        Box({
          vertical: true, spacing: 6,
          children: [
            Label({ label: 'Now Playing', className: 'section-subtitle' }),
            Label({
              label: Variable('').poll(2000, () => {
                try { return Utils.exec('playerctl metadata --format "{{artist}} — {{title}}" 2>/dev/null || echo "No media playing"'); }
                catch { return 'No media playing'; }
              }).bind(),
            }),
          ],
        }),

        Box({
          vertical: true, spacing: 6,
          children: [
            Label({ label: 'Quick Toggles', className: 'section-subtitle' }),
            Box({ spacing: 6, children: [Button({ label: 'WiFi' }), Button({ label: 'BT' }), Button({ label: 'VPN' }), Button({ label: 'DND' })] }),
          ],
        }),

        Box({
          vertical: true, spacing: 6,
          children: [
            Label({ label: 'Updates', className: 'section-subtitle' }),
            Label({
              label: Variable('').poll(3600000, () => {
                try { return Utils.exec('checkupdates 2>/dev/null | wc -l') + ' packages available'; }
                catch { return '0 packages available'; }
              }).bind(),
            }),
          ],
        }),

        Box({
          vertical: true, spacing: 4,
          children: [
            Label({ label: 'Calendar', className: 'section-subtitle' }),
            Label({ label: calVar.bind(), 'font-family': 'JetBrains Mono Nerd' }),
          ],
        }),
      ],
    }),
  }),
});

```

---

# FILE: `configs/ags/widgets/dock.js`

```javascript
const { Widget, App } = ags;
const { Box, Button, Label, Scrollable, Window } = Widget;

const pinnedApps = [
  { name: 'kitty', icon: '', cmd: 'kitty' },
  { name: 'firefox', icon: '', cmd: 'firefox' },
  { name: 'code', icon: '', cmd: 'code' },
  { name: 'thunar', icon: '', cmd: 'thunar' },
  { name: 'spotify', icon: '', cmd: 'spotify' },
  { name: 'discord', icon: '', cmd: 'discord' },
];

export default () => Window({
  name: 'dock',
  className: 'dock',
  anchor: ['bottom'],
  layer: 'overlay',
  exclusivity: 'normal',
  margins: [0, 0, 8, 0],
  visible: true,
  child: Box({
    hpack: 'center',
    spacing: 4,
    children: [
      ...pinnedApps.map(app => Button({
        onClicked: () => Utils.exec(app.cmd),
        child: Box({
          children: [
            Label({ label: app.icon, className: 'dock-icon' }),
          ],
        }),
        tooltipText: app.name,
      })),
      Button({
        className: 'all-apps',
        onClicked: () => App.toggleWindow('launcher'),
        child: Label({ label: '' }),
        tooltipText: 'All Apps',
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/emoji.js`

```javascript
const { Widget, App } = ags;
const { Box, Button, Label, Entry, Scrollable, Window } = Widget;

const emojis = [
  '😀', '😂', '🤣', '😊', '😍', '🥰', '😎', '🤩',
  '👍', '👎', '👊', '✊', '🤝', '👏', '🙌', '💪',
  '❤️', '💔', '🔥', '⭐', '✅', '❌', '⚠️', '🚀',
  '🎉', '🎊', '📦', '🔧', '📝', '💻', '🖥️', '📁',
];

export default () => Window({
  name: 'emoji',
  className: 'emoji-picker',
  anchor: ['center'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [150, 350],
  child: Box({
    vertical: true,
    spacing: 8,
    children: [
      Entry({ placeholderText: 'Search emoji...', hexpand: true }),
      Box({
        hpack: 'center',
        children: Array.from({ length: Math.ceil(emojis.length / 8) }, (_, row) =>
          Box({
            spacing: 4,
            children: emojis.slice(row * 8, (row + 1) * 8).map(e => Button({
              onClicked: () => {
                Utils.exec(`echo -n "${e}" | wl-copy`);
                App.toggleWindow('emoji');
              },
              child: Label({ label: e, css: 'font-size: 24px;' }),
            })),
          })
        ),
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/launcher.js`

```javascript
const { Widget, App } = ags;
const { Box, Button, Label, Entry, Scrollable, Window } = Widget;

const allApps = [
  { name: 'Terminal', icon: '', cmd: 'kitty' },
  { name: 'Firefox', icon: '', cmd: 'firefox' },
  { name: 'VS Code', icon: '', cmd: 'code' },
  { name: 'Thunar', icon: '', cmd: 'thunar' },
  { name: 'Spotify', icon: '', cmd: 'spotify' },
  { name: 'Discord', icon: '', cmd: 'discord' },
  { name: 'Steam', icon: '', cmd: 'steam' },
  { name: 'Obsidian', icon: '', cmd: 'obsidian' },
  { name: 'GIMP', icon: '', cmd: 'gimp' },
  { name: 'Blender', icon: '', cmd: 'blender' },
  { name: 'Telegram', icon: '', cmd: 'telegram-desktop' },
  { name: 'Element', icon: '', cmd: 'element-desktop' },
  { name: 'VLC', icon: '', cmd: 'vlc' },
  { name: 'LibreOffice', icon: '', cmd: 'libreoffice' },
];

export default () => Window({
  name: 'launcher',
  className: 'launcher-window',
  anchor: ['center'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [80, 200],
  child: Box({
    vertical: true,
    spacing: 12,
    children: [
      Entry({
        placeholderText: 'Search apps...',
        hexpand: true,
      }),
      Scrollable({
        vscroll: 'always',
        hscroll: 'never',
        child: Box({
          vertical: true,
          spacing: 4,
          children: allApps.map(app => Button({
            onClicked: () => { Utils.exec(app.cmd); App.toggleWindow('launcher'); },
            child: Box({
              spacing: 8,
              children: [
                Label({ label: app.icon, className: 'app-icon' }),
                Label({ label: app.name }),
              ],
            }),
          })),
        }),
      }),
      Box({
        spacing: 6,
        children: [
          Button({ label: 'Fan On', onClicked: () => Utils.exec('fan.sh --on') }),
          Button({ label: 'Fan Off', onClicked: () => Utils.exec('fan.sh --off') }),
        ],
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/media.js`

```javascript
const { Widget, Utils, Variable } = ags;
const { Box, Button, Label, Slider, Window } = Widget;

const title = Variable('No track playing', {
  poll: [2000, () => {
    try { return Utils.exec('playerctl metadata --format "{{title}}" 2>/dev/null || echo "No track playing"'); }
    catch { return 'No track playing'; }
  }],
});

const artist = Variable('', {
  poll: [2000, () => {
    try { return Utils.exec('playerctl metadata --format "{{artist}}" 2>/dev/null || echo ""'); }
    catch { return ''; }
  }],
});

const progress = Variable(0, {
  poll: [2000, () => {
    try {
      const pos = parseFloat(Utils.exec('playerctl position 2>/dev/null || echo 0'));
      const len = parseInt(Utils.exec('playerctl metadata mpris:length 2>/dev/null || echo 1')) / 1000000;
      return len > 0 ? pos / len : 0;
    } catch { return 0; }
  }],
});

export default () => Window({
  name: 'media',
  className: 'media-widget',
  anchor: ['bottom', 'left'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [0, 0, 64, 12],
  child: Box({
    spacing: 12,
    children: [
      Box({
        className: 'album-art',
        css: 'min-width: 48px; min-height: 48px; border-radius: 8px; background-color: #45475a;',
      }),
      Box({
        vertical: true,
        spacing: 4,
        children: [
          Label({ label: title.bind(), className: 'track-title' }),
          Label({ label: artist.bind(), className: 'track-artist', css: 'font-size: 11px; color: #a6adc8;' }),
          Slider({ className: 'progress-bar', min: 0, max: 1, value: progress.bind() }),
        ],
      }),
      Box({
        spacing: 4,
        children: [
          Button({ label: '', onClicked: () => Utils.exec('playerctl previous') }),
          Button({ label: '', onClicked: () => Utils.exec('playerctl play-pause') }),
          Button({ label: '', onClicked: () => Utils.exec('playerctl next') }),
        ],
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/notifications.js`

```javascript
const { Widget, App } = ags;
const { Box, Button, Label, Window } = Widget;

export default () => Window({
  name: 'notifications',
  className: 'notification-popup',
  anchor: ['top'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [48, 0, 0, 0],
  child: Box({
    vertical: true,
    spacing: 8,
    children: [
      Box({
        hpack: 'end',
        child: Button({
          onClicked: () => App.toggleWindow('notifications'),
          child: Label({ label: '' }),
        }),
      }),
      Box({
        vertical: true,
        spacing: 6,
        children: [
          Label({ label: 'No new notifications', className: 'empty-state' }),
        ],
      }),
      Box({
        hpack: 'end',
        vpack: 'end',
        child: Box({ className: 'green-dot' }),
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/overview.js`

```javascript
const { Widget, App } = ags;
const { Box, Button, Label, Window } = Widget;

export default () => Window({
  name: 'overview',
  className: 'overview-window',
  anchor: ['top', 'bottom', 'left', 'right'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  child: Box({
    vertical: true,
    hpack: 'center',
    vpack: 'center',
    spacing: 20,
    children: [
      Label({ label: 'Workspace Overview', className: 'overview-title', css: 'font-size: 24px;' }),
      Box({
        spacing: 12,
        hpack: 'center',
        children: Array.from({ length: 4 }, (_, i) => Box({
          className: 'workspace-thumb',
          css: `
            min-width: 200px;
            min-height: 150px;
            border-radius: 12px;
            background-color: rgba(49, 50, 68, 0.6);
            border: 2px solid rgba(137, 180, 250, ${i === 0 ? 0.8 : 0.2});
          `,
          child: Box({
            vpack: 'start',
            hpack: 'start',
            child: Label({
              label: `WS ${i + 1}`,
              css: 'padding: 8px; font-size: 14px;',
            }),
          }),
        })),
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/powermenu.js`

```javascript
const { Widget, App } = ags;
const { Box, Button, Label, Window } = Widget;

export default () => Window({
  name: 'powermenu',
  className: 'powermenu-window',
  anchor: ['center'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [200, 400],
  child: Box({
    vertical: true,
    spacing: 16,
    children: [
      Label({
        label: 'Power Menu',
        className: 'powermenu-title',
        css: 'font-size: 20px; font-weight: bold;',
      }),
      Box({
        spacing: 12,
        hpack: 'center',
        children: [
          Box({
            vertical: true,
            spacing: 6,
            children: [
              Button({
                className: 'powermenu-btn',
                css: 'min-width: 100px; min-height: 80px; font-size: 28px;',
                label: '',
                onClicked: () => Utils.exec('systemctl poweroff'),
              }),
              Label({ label: 'Shutdown' }),
            ],
          }),
          Box({
            vertical: true,
            spacing: 6,
            children: [
              Button({
                className: 'powermenu-btn',
                css: 'min-width: 100px; min-height: 80px; font-size: 28px;',
                label: '',
                onClicked: () => Utils.exec('systemctl suspend'),
              }),
              Label({ label: 'Sleep' }),
            ],
          }),
          Box({
            vertical: true,
            spacing: 6,
            children: [
              Button({
                className: 'powermenu-btn',
                css: 'min-width: 100px; min-height: 80px; font-size: 28px;',
                label: '',
                onClicked: () => Utils.exec('systemctl reboot'),
              }),
              Label({ label: 'Restart' }),
            ],
          }),
          Box({
            vertical: true,
            spacing: 6,
            children: [
              Button({
                className: 'powermenu-btn',
                css: 'min-width: 100px; min-height: 80px; font-size: 28px;',
                label: '',
                onClicked: () => Utils.exec('systemctl hibernate'),
              }),
              Label({ label: 'Hibernate' }),
            ],
          }),
        ],
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/quicksettings.js`

```javascript
const { Widget, App, Utils, Variable } = ags;
const { Box, Button, Label, Slider, Window, ToggleButton } = Widget;

import Audio from '../services/audio.js';
import Brightness from '../services/brightness.js';
import Network from '../services/network.js';
import Bluetooth from '../services/bluetooth.js';

const vpnActive = Variable(0, {
  poll: [10000, () => {
    try {
      const out = Utils.exec('nmcli -t -f type,state dev status 2>/dev/null | grep vpn | grep -c activated || echo 0');
      return parseInt(out) || 0;
    } catch { return 0; }
  }],
});

export default () => Window({
  name: 'quicksettings',
  className: 'quicksettings-panel',
  anchor: ['right'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [0, 8, 0, 0],
  child: Box({
    vertical: true,
    spacing: 16,
    children: [
      Label({ label: 'Quick Settings', className: 'section-title' }),

      Box({
        spacing: 8,
        children: [
          ToggleButton({
            label: Network.bind('wifi').as(w => w ? ' WiFi' : '睊 WiFi'),
            active: Network.bind('wifi'),
            onClicked: () => Utils.exec('nmtui'),
          }),
          ToggleButton({
            label: Bluetooth.bind('connected').as(c => c ? ' BT' : ' BT'),
            active: Bluetooth.bind('connected'),
            onClicked: () => Utils.exec('bluetoothctl'),
          }),
          Button({
            label: vpnActive.bind().as(a => a > 0 ? ' VPN ●' : ' VPN ○'),
            onClicked: () => {
              const cmd = "nmcli connection up $(nmcli -t -f name,type con show | grep vpn | head -1 | cut -d: -f1) 2>/dev/null || nmtui";
              Utils.exec(cmd);
            },
          }),
        ],
      }),

      Box({
        vertical: true,
        spacing: 4,
        children: [
          Label({ label: 'Volume', xalign: 0 }),
          Slider({
            className: 'progress-bar',
            min: 0,
            max: 100,
            value: Audio.bind('volume'),
            onChange: ({ value }) => Audio.setVolume(value),
          }),
        ],
      }),

      Box({
        vertical: true,
        spacing: 4,
        children: [
          Label({ label: 'Brightness', xalign: 0 }),
          Slider({
            className: 'progress-bar',
            min: 0,
            max: 100,
            value: Brightness.bind('value'),
            onChange: ({ value }) => Brightness.set(value),
          }),
        ],
      }),

      Box({
        spacing: 6,
        children: [
          Button({ label: 'Study', onClicked: () => Utils.exec('~/hypr-os-custom/scripts/modes.sh study') }),
          Button({ label: 'Coding', onClicked: () => Utils.exec('~/hypr-os-custom/scripts/modes.sh coding') }),
          Button({ label: 'Gaming', onClicked: () => Utils.exec('~/hypr-os-custom/scripts/modes.sh gaming') }),
          Button({ label: 'Battery', onClicked: () => Utils.exec('~/hypr-os-custom/scripts/modes.sh battery') }),
        ],
      }),

      Box({
        spacing: 6,
        children: [
          Label({ label: 'Charge Limit:' }),
          Button({ label: '80%' }),
          Button({ label: '100%' }),
        ],
      }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/recording.js`

```javascript
const { Widget, App } = ags;
const { Box, Label, Window } = Widget;

export default () => Window({
  name: 'recording',
  className: 'recording-indicator',
  anchor: ['top', 'right'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [4, 8, 0, 0],
  child: Box({
    spacing: 6,
    children: [
      Box({ className: 'green-dot' }),
      Label({ label: 'Recording' }),
      Label({ label: '', tooltipText: 'Mic active' }),
      Label({ label: '', tooltipText: 'Cam active' }),
      Label({ label: '', tooltipText: 'Screen active' }),
    ],
  }),
});

```

---

# FILE: `configs/ags/widgets/topbar.js`

```javascript
const { Widget, Utils, Variable } = ags;
const { Box, Button, Label, CenterBox, EventBox } = Widget;

import WorkspacePill from './workspace.js';
import Network from '../services/network.js';
import Battery from '../services/battery.js';
import Audio from '../services/audio.js';

const clock = Variable('', {
  poll: [1000, ['date', '+%a %b %d  %H:%M']],
});

const audioIcon = Utils.merge(
  [Audio.bind('muted'), Audio.bind('volume')],
  (muted, volume) => muted ? 'ﱝ' : volume > 50 ? '' : volume > 0 ? '' : '',
);

const batteryIcon = Utils.merge(
  [Battery.bind('percent'), Battery.bind('charging')],
  (p, c) => {
    const icons = ['', '', '', '', ''];
    return icons[Math.min(Math.floor(p / 25), 4)] + (c ? ' ⚡' : '');
  },
);

export default () => Box({
  className: 'topbar',
  hexpand: true,
  children: [
    CenterBox({
      startWidget: Box({
        spacing: 4,
        children: Array.from({ length: 5 }, (_, i) => WorkspacePill(i + 1)),
      }),
      centerWidget: Button({
        onClicked: () => App.toggleWindow('calendar'),
        child: Label({
          label: clock.bind(),
        }),
      }),
      endWidget: Box({
        spacing: 8,
        children: [
          Label({ className: 'network-icon', label: Network.bind('ssid').as(s => s ? '' : '睊') }),
          Label({ className: 'battery-icon', label: batteryIcon }),
          Label({ className: 'audio-icon', label: audioIcon }),
          EventBox({
            className: 'indicators-row',
            child: Label({ label: '  ' }),
          }),
        ],
      }),
    }),
    EventBox({
      onHover: () => {},
      child: Box({}),
    }),
  ],
});

```

---

# FILE: `configs/ags/widgets/workspace.js`

```javascript
const { Widget, Utils, Variable } = ags;
const { Box, Button, Label, EventBox } = Widget;

const activeWorkspace = Variable(1, {
  poll: [500, () => {
    try {
      const data = Utils.exec('hyprctl activeworkspace -j 2>/dev/null || echo "{}"');
      return JSON.parse(data).id || 1;
    } catch { return 1; }
  }],
});

const occupiedWorkspaces = Variable([], {
  poll: [500, () => {
    try {
      const data = Utils.exec('hyprctl workspaces -j 2>/dev/null || echo "[]"');
      return JSON.parse(data).map(w => w.id).filter(id => id > 0).sort((a, b) => a - b);
    } catch { return []; }
  }],
});

export default (index) => {
  const className = Utils.merge(
    [activeWorkspace.bind(), occupiedWorkspaces.bind()],
    (aw, ows) => {
      let cls = 'workspace-pill';
      if (aw === index) cls += ' workspace-pill-active';
      else if (ows.includes(index)) cls += ' workspace-pill-occupied';
      return cls;
    },
  );

  return EventBox({
    className,
    onClicked: () => Utils.exec(`hyprctl dispatch workspace ${index}`),
    child: Label({ label: `${index}` }),
  });
};

```

---

# FILE: `configs/fish/aliases.fish`

```fish
# ── File Listing ────────────────────────────────────────────
alias ls='eza --icons=auto'
alias ll='eza -la --icons=auto'
alias la='eza -a --icons=auto'
alias lt='eza -T --icons=auto'
alias l='eza -l --icons=auto'

# ── File Viewing ───────────────────────────────────────────
alias cat='bat --theme=Catppuccin-mocha'
alias less='bat --paging=always'

# ── Directory Navigation ───────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# ── Git ────────────────────────────────────────────────────
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph'
alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'

# ── System ─────────────────────────────────────────────────
alias update='update.sh'
alias cleanup='cleanup.sh'
alias poweroff='systemctl poweroff'
alias reboot='systemctl reboot'
alias suspend='systemctl suspend'
alias lock='hyprlock'

# ── Package Management ─────────────────────────────────────
alias pacman='sudo pacman'
alias yay='yay'
alias paru='paru'

# ── Hyprland ───────────────────────────────────────────────
alias hypr='hyprctl'
alias reload='hyprctl reload'
alias hk='hyprctl keyword'

# ── Clipboard ──────────────────────────────────────────────
alias copy='wl-copy'
alias paste='wl-paste'
alias clip='clipboard.sh'

# ── Screenshot ─────────────────────────────────────────────
alias ss='screenshot.sh --menu'
alias scr='screenshot.sh --crop'

# ── Recording ──────────────────────────────────────────────
alias rec='record.sh --menu'
alias rec-stop='record.sh --stop'

# ── OCR ────────────────────────────────────────────────────
alias ocr='ocr.sh'

# ── Network ────────────────────────────────────────────────
alias wifi='nmtui'
alias vpn='nmcli connection up'
alias ping='ping -c 5'

# ── Process ────────────────────────────────────────────────
alias ps='procs'
alias top='btm'
alias df='duf'

# ── Misc ───────────────────────────────────────────────────
alias grep='rg'
alias find='fd'
alias tree='eza -T'
alias mkdir='mkdir -p'
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias weather='curl wttr.in'
alias matrix='cmatrix'
alias pipes='pipes.sh'

```

---

# FILE: `configs/fish/completions/hyprctl.fish`

```fish
complete -c hyprctl -f
complete -c hyprctl -a 'dispatch keyword reload setcursor monitors clients workspaces' -d 'Hyprland commands'
complete -c hyprctl -n '__fish_seen_subcommand_from dispatch' -a 'workspace movetoworkspace togglesplit togglefloating fullscreen killactive exec' -d 'Dispatch action'
complete -c hyprctl -n '__fish_seen_subcommand_from dispatch' -a 'workspace' -d 'Switch to workspace'

```

---

# FILE: `configs/fish/completions/rofi.fish`

```fish
complete -c rofi -f
complete -c rofi -s 'drun' -d 'Application launcher'
complete -c rofi -s 'run' -d 'Run command'
complete -c rofi -s 'combi' -d 'Combined launcher'
complete -c rofi -s 'window' -d 'Window switcher'
complete -c rofi -s 'file-browser' -d 'File browser'
complete -c rofi -l 'theme' -r -d 'Theme file'
complete -c rofi -l 'show' -r -d 'Show mode'

```

---

# FILE: `configs/fish/config.fish`

```fish
if status is-interactive
    starship init fish | source
    zoxide init fish | source
    fzf --fish | source

    source ~/.config/fish/aliases.fish
    source ~/.config/fish/exports.fish

    if type -q fzf_key_bindings
        fzf_key_bindings
    end
end

```

---

# FILE: `configs/fish/exports.fish`

```fish
fish_add_path ~/.local/bin
fish_add_path ~/.cargo/bin
fish_add_path ~/go/bin

set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx TERM kitty
set -gx TERMINAL kitty
set -gx LANG en_US.UTF-8
set -gx LC_ALL en_US.UTF-8
set -gx MANPAGER 'nvim +Man!'
set -gx GPG_TTY (tty)
set -gx PIP_REQUIRE_VIRTUALENV false
set -gx PYTHONUNBUFFERED 1

```

---

# FILE: `configs/fish/functions/extract.fish`

```fish
function extract --description 'Extract archives'
    if test -z "$argv[1]"
        echo "Usage: extract <archive>"
        return 1
    end

    switch $argv[1]
        case '*.tar.gz' '*.tgz'
            tar -xzf $argv[1]
        case '*.tar.bz2' '*.tbz2'
            tar -xjf $argv[1]
        case '*.tar.xz' '*.txz'
            tar -xJf $argv[1]
        case '*.zip'
            unzip $argv[1]
        case '*.rar'
            unrar x $argv[1]
        case '*.7z'
            7z x $argv[1]
        case '*'
            echo "Unknown archive format: $argv[1]"
            return 1
    end
end

```

---

# FILE: `configs/fish/functions/fzf-history-widget.fish`

```fish
function fzf_history_widget --description 'Search command history with fzf'
    history | fzf --height=40% --reverse --tac --no-sort | read -l cmd
    if test -n "$cmd"
        commandline -r $cmd
    end
    commandline -f repaint
end

bind \cr fzf_history_widget

```

---

# FILE: `configs/fish/functions/mkcd.fish`

```fish
function mkcd --description 'Create directory and cd into it'
    mkdir -p $argv[1]
    and cd $argv[1]
end

```

---

# FILE: `configs/gtk/gtk.css`

```css
/* GTK overrides */
scrollbar {
    -GtkScrollbar-has-backward-stepper: false;
    -GtkScrollbar-has-forward-stepper: false;
    -GtkScrollbar-min-slider-length: 30;
}

scrollbar slider {
    min-width: 4px;
    min-height: 4px;
    border-radius: 999px;
    background-color: rgba(137, 180, 250, 0.4);
}

scrollbar slider:hover {
    background-color: rgba(137, 180, 250, 0.6);
}

scrollbar trough {
    border-radius: 999px;
    background-color: rgba(69, 71, 90, 0.3);
}

window {
    border-radius: 12px;
}

entry,
button,
combobox,
spinbutton,
treeview.view {
    border-radius: 8px;
}

.view,
treeview.view {
    border-radius: 8px;
}

```

---

# FILE: `configs/gtk/settings.ini`

```ini
[Settings]
gtk-theme-name=catppuccin-mocha-mauve
gtk-icon-theme-name=Papirus-Dark
gtk-cursor-theme-name=Bibata-Modern-Ice
gtk-cursor-theme-size=24
gtk-font-name=Mona Sans 11
gtk-application-prefer-dark-theme=1
gtk-enable-event-sounds=0
gtk-enable-input-feedback-sounds=0
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb

```

---

# FILE: `configs/hypr/animations.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Animations
# ═══════════════════════════════════════════════════════════════

# ── Bezier Curves ──────────────────────────────────────────
bezier = overshoot, 0.05, 0.9, 0.1, 1.05
bezier = ease-in-out, 0.42, 0.0, 0.58, 1.0
bezier = bounce, 0.18, 0.89, 0.32, 1.28
bezier = soft, 0.25, 0.1, 0.25, 1.0
bezier = sharp, 0.4, 0.0, 0.6, 1.0

# ── Global Animation Settings ───────────────────────────────
animations {
    enabled = true
    bezier = overshoot, 0.05, 0.9, 0.1, 1.05
    animation = windows, 1, 6, overshoot, slide
    animation = windowsOut, 1, 5, ease-in-out, slide
    animation = windowsMove, 1, 5, soft, slide
    animation = fade, 1, 4, ease-in-out
    animation = fadeSwitch, 1, 3, ease-in-out
    animation = fadeShadow, 1, 3, ease-in-out
    animation = fadeOut, 1, 3, ease-in-out
    animation = border, 1, 8, soft
    animation = borderangle, 1, 20, soft
    animation = workspaces, 1, 5, soft, slide
    animation = workspaceSwitch, 1, 4, ease-in-out, slide
    animation = specialWorkspace, 1, 5, ease-in-out, slidevert
    animation = specialWorkspaceOut, 1, 4, ease-in-out, slidevert
}

```

---

# FILE: `configs/hypr/cursor.conf`

```ini
# hypr-os-custom — Cursor + pointer settings
# Mini animation: hyprcursor loading animation
# If Bibata cursor supports animated variants, this enables them

env = XCURSOR_SIZE,24
env = XCURSOR_THEME,Bibata-Modern-Ice
env = HYPRCURSOR_SIZE,24
env = HYPRCURSOR_THEME,Bibata-Modern-Ice

# ── Pointer configuration ───────────────────────────────────
input {
    # Animated cursor
    force_no_accel = false
    accel_profile = flat
    sensitivity = 0

    touchpad {
        clickfinger_behavior = true
        tap-to-click = true
        natural_scroll = true
        scroll_factor = 0.5
    }
}

```

---

# FILE: `configs/hypr/env.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Environment Variables
# ═══════════════════════════════════════════════════════════════

# ── Cursor ──────────────────────────────────────────────────
env = XCURSOR_SIZE,24
env = XCURSOR_THEME,Bibata-Modern-Ice

# ── QT ──────────────────────────────────────────────────────
env = QT_QPA_PLATFORMTHEME,qt5ct
env = QT_WAYLAND_DISABLE_WINDOWDECORATION,1
env = QT_AUTO_SCREEN_SCALE_FACTOR,1
env = QT_SCREEN_SCALE_FACTORS,
env = QT_QPA_PLATFORM,wayland;xcb
env = QT_STYLE_OVERRIDE,kvantum
env = DISABLE_QT5_COMPAT,0

# ── GDK / GTK ───────────────────────────────────────────────
env = GDK_BACKEND,wayland,x11
env = GTK_THEME,catppuccin-mocha-mauve
env = GTK_USE_PORTAL,1

# ── Mozilla ─────────────────────────────────────────────────
env = MOZ_ENABLE_WAYLAND,1
env = MOZ_WEBRENDER,1
env = MOZ_ACCELERATED,1

# ── Electron / Chromium ─────────────────────────────────────
env = ELECTRON_OZONE_PLATFORM_HINT,wayland
env = NIXOS_OZONE_WL,1
env = OZONE_PLATFORM_HINT,auto

# ── SDL ─────────────────────────────────────────────────────
env = SDL_VIDEODRIVER,wayland
env = SDL_AUDIODRIVER,pipewire

# ── Java ────────────────────────────────────────────────────
env = _JAVA_AWT_WM_NONREPARENTING,1

# ── PipeWire ────────────────────────────────────────────────
env = PIPEWIRE_LATENCY,32/48000

# ── XDG ─────────────────────────────────────────────────────
env = XDG_CURRENT_DESKTOP,Hyprland
env = XDG_SESSION_TYPE,wayland
env = XDG_SESSION_DESKTOP,Hyprland

# ── Other ───────────────────────────────────────────────────
env = CLUTTER_BACKEND,wayland
env = WINIT_UNIX_BACKEND,wayland
env = WLR_NO_HARDWARE_CURSORS,0
env = WLR_RENDERER,vulkan
env = WLR_DRM_NO_MODIFIERS,0
env = AQ_DRM_DEVICES,
env = GBM_BACKEND,nvidia-drm
env = __GL_GSYNC_ALLOWED,0
env = __GL_VRR_ALLOWED,1
env = LIBVA_DRIVER_NAME,nvidia
env = XDG_SESSION_TYPE,wayland
env = GBM_BACKEND_MAX_BO_CREATE_ATTEMPTS,10

```

---

# FILE: `configs/hypr/gestures.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Hyprgrass Gesture Mappings
# ═══════════════════════════════════════════════════════════════
# Plugin: hyprgrass (https://github.com/hyprland-community/hyprgrass)
# Syntax: bind = , <gesture_type>:<direction|modifier>:<fingers>, exec, <command>
#   gesture_type: swipe, hold, pinch, edge
#   swipe:u:3 = 3-finger swipe up
#   hold:3:300 = 3-finger hold 300ms  (fingers:duration)
#   pinch:i:4 = 4-finger pinch in
#   edge:l:3 = 3-finger left edge swipe
# NOTE: hyprgrass does NOT support drag:* or drag-to-corner gestures.

plugin {
    hyprgrass {
        # ── 2 Finger ──────────────────────────────────────
        bind = , swipe:u:2, exec, pamixer -i 5
        bind = , swipe:d:2, exec, pamixer -d 5
        bind = , swipe:l:2, exec, playerctl previous
        bind = , swipe:r:2, exec, playerctl next

        # ── 3 Finger ──────────────────────────────────────
        bind = , swipe:u:3, exec, brightnessctl set +5%
        bind = , swipe:d:3, exec, brightnessctl set 5%-
        bind = , swipe:l:3, exec, hyprctl dispatch workspace e-1
        bind = , swipe:r:3, exec, hyprctl dispatch workspace e+1
        bind = , hold:3:300, exec, ~/hypr-os-custom/scripts/launcher.sh

        # ── 4 Finger ──────────────────────────────────────
        bind = , swipe:u:4, exec, hyprctl dispatch hyprexpo:expo toggle
        bind = , swipe:d:4, exec, hyprctl dispatch hyprexpo:expo toggle
        bind = , pinch:i:4, exec, ~/hypr-os-custom/scripts/gesture.sh --show-desktop
        bind = , pinch:o:4, exec, ~/hypr-os-custom/scripts/gesture.sh --restore-windows

        # ── Edge Swipes ───────────────────────────────────
        bind = , edge:l:3, exec, swaync-client -t
        bind = , edge:r:3, exec, swaync-client -op
    }
}

```

---

# FILE: `configs/hypr/hypridle.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Hypridle (Idle Daemon)
# ═══════════════════════════════════════════════════════════════
# Modes are toggled by scripts/modes.sh which writes
# state/current_mode. The mode_daemon.py watches this file
# and updates hypridle config + reloads accordingly.

general {
    after_sleep_cmd = hyprlock
    ignore_dbus_inhibit = false
    lock_cmd = hyprlock
    unlock_cmd =
}

# ── Default Mode ────────────────────────────────────────────
listener {
    timeout = 300
    on-timeout = brightnessctl -s set 10%
    on-resume = brightnessctl -r
}

listener {
    timeout = 600
    on-timeout = hyprlock
}

listener {
    timeout = 900
    on-timeout = systemctl suspend-then-hibernate
    on-resume = hyprctl dispatch workspace 1
}

# ── Study Mode (no screen off) ──────────────────────────────
# Applied by daemon when state/current_mode == "study"
# Overrides: all timeouts disabled.

# ── Coding Mode (night-light + dark) ────────────────────────
# Applied by daemon when state/current_mode == "coding"
# Overrides: normal timeouts but wlsunset enabled.

# ── Battery Mode (aggressive) ───────────────────────────────
# Applied by daemon when state/current_mode == "battery"
# Overrides: shorter timeouts, powersave governor.

# ── Gaming Mode (no idle) ───────────────────────────────────
# Applied by daemon when state/current_mode == "gaming"
# Overrides: all timeouts disabled, performance governor.

```

---

# FILE: `configs/hypr/hyprland.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Hyprland Main Config
# ═══════════════════════════════════════════════════════════════

# ── Monitor ──────────────────────────────────────────────────
source = ~/.config/hypr/monitors.conf

# ── Environment ──────────────────────────────────────────────
source = ~/.config/hypr/env.conf

# ── Input ────────────────────────────────────────────────────
source = ~/.config/hypr/input.conf

# ── Cursor ──────────────────────────────────────────────────
source = ~/.config/hypr/cursor.conf

# ── Gestures (hyprgrass) ────────────────────────────────────
source = ~/.config/hypr/gestures.conf

# ── Keybinds ─────────────────────────────────────────────────
source = ~/.config/hypr/keybinds.conf

# ── Window Rules ─────────────────────────────────────────────
source = ~/.config/hypr/windowrules.conf

# ── Animations ───────────────────────────────────────────────
source = ~/.config/hypr/animations.conf

# ── Misc ─────────────────────────────────────────────────────
source = ~/.config/hypr/misc.conf

# ── General ──────────────────────────────────────────────────
general {
    layout = dwindle
    gaps_in = 4
    gaps_out = 6
    border_size = 2
    col.active_border = rgb(cba6f7)
    col.inactive_border = rgb(313244)
    cursor_inactive_timeout = 5
    no_cursor_warps = false
    apply_sens_to_raw = false
    resize_on_border = true
    extend_border_grab_area = 10
    hover_icon_on_border = true
}

# ── Decoration ────────────────────────────────────────────────
decoration {
    rounding = 12
    active_opacity = 1.0
    inactive_opacity = 0.85
    fullscreen_opacity = 1.0
    blur {
        enabled = true
        size = 8
        passes = 3
        new_optimizations = true
        ignore_opacity = false
        xray = false
    }
    shadow {
        enabled = true
        range = 8
        render_power = 3
        color = rgba(1e1e2e, 0.75)
    }
}

# ── Dwindle Layout ────────────────────────────────────────────
dwindle {
    pseudotile = true
    preserve_split = true
    force_split = 0
    special_scale_factor = 0.8
    split_width_multiplier = 1.0
    no_gaps_when_only = false
    smart_split = false
    smart_resizing = true
}

# ── Master Layout ─────────────────────────────────────────────
master {
    new_is_master = true
    mfact = 0.55
    orientation = center
    smart_resizing = false
    always_center_master = false
    special_scale_factor = 0.8
}

# ── Window Group Rules ────────────────────────────────────────
group {
    layout = fixed
    insert_after_current = true
    col.border_active = rgb(89b4fa)
    col.border_inactive = rgb(45475a)
    groupbar {
        enabled = true
        font_size = 10
        height = 18
        gradients = true
        priority = 3
        render_titles = true
        scrolling = true
        text_color = rgb(cdd6f4)
        col.active = rgb(89b4fa)
        col.inactive = rgb(313244)
        col.locked_active = rgb(f38ba8)
        col.locked_inactive = rgb(45475a)
    }
}

# ── Blur & Xray ───────────────────────────────────────────────
blurls = popup, dropdown, dialog, notification, rofi, swaync-control-center, swaync-notification-window

# ── exec-once ─────────────────────────────────────────────────
exec-once = ~/.config/hypr/scripts/startup.sh
exec-once = ags
exec-once = swaync
exec-once = hypridle
exec-once = swww init
exec-once = swww img ~/hypr-os-custom/state/last_wallpaper || true
exec-once = python3 ~/hypr-os-custom/daemons/logic.py &
exec-once = python3 ~/hypr-os-custom/daemons/mode_daemon.py &
exec-once = python3 ~/hypr-os-custom/daemons/clipboard_daemon.py &
exec-once = python3 ~/hypr-os-custom/daemons/activity_indicator.py &
exec-once = python3 ~/hypr-os-custom/daemons/auto_brightness.py &

```

---

# FILE: `configs/hypr/hyprlock.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Hyprlock (Lock Screen)
# ═══════════════════════════════════════════════════════════════

general {
    no_fade_in = false
    no_fade_out = false
    grace = 2
    disable_loading_bar = true
    hide_cursor = true
    immediate_render = false
}

# ── Background ────────────────────────────────────────────────
background {
    monitor =
    path = screenshot
    blur_passes = 3
    blur_size = 10
    noise = 0.01
    contrast = 0.9
    brightness = 0.7
    vibrancy = 0.2
    vibrancy_darkness = 0.4
}

# ── Clock (live H:M:S) ───────────────────────────────────────
label {
    monitor =
    text = cmd[update:1000] echo "$(date '+%H:%M:%S')"
    color = rgb(cdd6f4)
    font_size = 80
    font_family = JetBrains Mono Nerd
    position = 0, 180
    halign = center
    valign = center
}

# ── Date ──────────────────────────────────────────────────────
label {
    monitor =
    text = cmd[update:3600] echo "$(date '+%A, %B %d %Y')"
    color = rgb(a6adc8)
    font_size = 18
    font_family = Mona Sans
    position = 0, 120
    halign = center
    valign = center
}

# ── Input Field ───────────────────────────────────────────────
input-field {
    monitor =
    size = 300, 50
    outline_thickness = 2
    dots_size = 0.2
    dots_spacing = 0.5
    dots_center = true
    outer_color = rgb(89b4fa)
    inner_color = rgb(1e1e2e)
    font_color = rgb(cdd6f4)
    fade_on_empty = true
    placeholder_text = <i>Password...</i>
    hide_input = false
    position = 0, -40
    halign = center
    valign = center
}

# ── Fail Message ──────────────────────────────────────────────
label {
    monitor =
    text = cmd[update:1000] if [[ -S /tmp/hyprlock/pid ]]; then echo ""; else echo "Authentication failed"; fi
    color = rgb(f38ba8)
    font_size = 14
    font_family = Mona Sans
    position = 0, -100
    halign = center
    valign = center
}

```

---

# FILE: `configs/hypr/input.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Input / Touchpad / Keyboard
# ═══════════════════════════════════════════════════════════════

input {
    kb_layout = us
    kb_variant =
    kb_model =
    kb_options = ctrl:nocaps
    kb_rules =

    follow_mouse = 1
    mouse_refocus = false

    touchpad {
        natural_scroll = true
        tap-to-click = true
        tap-and-drag = true
        drag_lock = true
        disable_while_typing = true
        accel_profile = adaptive
        clickfinger_behavior = true
        middle_button_emulation = false
        tap_button_map = lm-r
        scroll_factor = 0.5
        gestures = true
    }

    sensitivity = 0
    accel_profile = adaptive

    numlock_by_default = true
    resolve_binds_by_sym = true
    force_no_accel = false
    float_switch_override_focus = 2
    focus_on_close = 1
    special_fallthrough = false
}

# ── Gestures ────────────────────────────────────────────────
gestures {
    workspace_swipe = true
    workspace_swipe_finish = true
    workspace_swipe_direction_lock = true
    workspace_swipe_distance = 300
    workspace_swipe_invert = true
    workspace_swipe_min_fingers = 3
    workspace_swipe_use_r = false
    workspace_swipe_cancel_ratio = 0.5
    workspace_swipe_create_new = false
    workspace_swipe_forever = false
    workspace_swipe_numbered = false
}

```

---

# FILE: `configs/hypr/keybinds.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Keybinds
# ═══════════════════════════════════════════════════════════════

$mainMod = SUPER

# ── Application Launchers ───────────────────────────────────
bind = $mainMod, Return, exec, kitty
bind = $mainMod, D, exec, rofi -show drun -theme ~/.config/rofi/launcher.rasi
bind = $mainMod, SPACE, exec, rofi -show combi -theme ~/.config/rofi/launcher.rasi
bind = $mainMod, SLASH, exec, ~/hypr-os-custom/scripts/launcher.sh --palette
bind = $mainMod, DOT, exec, ~/hypr-os-custom/scripts/launcher.sh --emoji
bind = $mainMod, O, exec, ~/hypr-os-custom/scripts/launcher.sh --overview

# ── Window Management ───────────────────────────────────────
bind = $mainMod, Q, killactive,
bind = CTRL, $mainMod, Q, exec, ~/hypr-os-custom/scripts/cleanup.sh
bind = $mainMod, F, fullscreen, 0
bind = $mainMod, V, togglefloating,
bind = $mainMod, P, pin,
bind = $mainMod, J, togglesplit,
bind = $mainMod, TAB, exec, hyprctl dispatch overview toggle

# ── Focus ───────────────────────────────────────────────────
bind = $mainMod, left, movefocus, l
bind = $mainMod, right, movefocus, r
bind = $mainMod, up, movefocus, u
bind = $mainMod, down, movefocus, d

# ── Move Window ─────────────────────────────────────────────
bind = $mainMod SHIFT, left, movewindow, l
bind = $mainMod SHIFT, right, movewindow, r
bind = $mainMod SHIFT, up, movewindow, u
bind = $mainMod SHIFT, down, movewindow, d

# ── Workspaces ──────────────────────────────────────────────
bind = $mainMod, 1, workspace, 1
bind = $mainMod, 2, workspace, 2
bind = $mainMod, 3, workspace, 3
bind = $mainMod, 4, workspace, 4
bind = $mainMod, 5, workspace, 5
bind = $mainMod, 6, workspace, 6
bind = $mainMod, 7, workspace, 7
bind = $mainMod, 8, workspace, 8
bind = $mainMod, 9, workspace, 9
bind = $mainMod, 0, workspace, 10

bind = $mainMod SHIFT, 1, movetoworkspace, 1
bind = $mainMod SHIFT, 2, movetoworkspace, 2
bind = $mainMod SHIFT, 3, movetoworkspace, 3
bind = $mainMod SHIFT, 4, movetoworkspace, 4
bind = $mainMod SHIFT, 5, movetoworkspace, 5
bind = $mainMod SHIFT, 6, movetoworkspace, 6
bind = $mainMod SHIFT, 7, movetoworkspace, 7
bind = $mainMod SHIFT, 8, movetoworkspace, 8
bind = $mainMod SHIFT, 9, movetoworkspace, 9
bind = $mainMod SHIFT, 0, movetoworkspace, 10

bind = $mainMod, S, togglespecialworkspace,
bind = $mainMod, MINUS, exec, hyprctl dispatch workspace special

# ─── Navigation ──────────────────────────────────────────────
bind = $mainMod, H, exec, hyprctl dispatch workspace 1

# ── Reload / Restart ────────────────────────────────────────
bind = CTRL, $mainMod, R, exec, ags -r && hyprctl reload

# ── System ──────────────────────────────────────────────────
bind = , XF86Sleep, exec, systemctl suspend-then-hibernate
bind = CTRL ALT, DELETE, exec, ~/hypr-os-custom/scripts/powermenu.sh

# ── Lock / Power ────────────────────────────────────────────
bind = $mainMod, L, exec, hyprlock
bind = $mainMod SHIFT, L, exec, ~/hypr-os-custom/scripts/themes.sh --lock-theme-cycle
bind = $mainMod, ESC, exec, ~/hypr-os-custom/scripts/powermenu.sh

# ── Updates ─────────────────────────────────────────────────
bind = $mainMod, U, exec, ~/hypr-os-custom/scripts/update.sh
bind = $mainMod SHIFT, U, exec, ~/hypr-os-custom/scripts/cleanup.sh

# ── Clipboard ───────────────────────────────────────────────
bind = $mainMod, C, exec, ~/hypr-os-custom/scripts/clipboard.sh
bind = $mainMod SHIFT, C, exec, ~/hypr-os-custom/scripts/clipboard.sh --delete-all
bind = CTRL SHIFT, V, exec, wl-paste | head -1 | wl-copy
bind = $mainMod ALT, C, exec, ~/hypr-os-custom/scripts/clipboard.sh --tags

# ── Notifications ───────────────────────────────────────────
bind = $mainMod, N, exec, swaync-client -t
bind = $mainMod, BACKSPACE, exec, swaync-client -C
bind = $mainMod, X, exec, swaync-client -op

# ── Screenshots ─────────────────────────────────────────────
bind = , PRINT, exec, ~/hypr-os-custom/scripts/screenshot.sh --menu
bind = CTRL, PRINT, exec, ~/hypr-os-custom/scripts/screenshot.sh --crop
bind = SHIFT, PRINT, exec, ~/hypr-os-custom/scripts/record.sh --menu
bind = CTRL SHIFT, PRINT, exec, ~/hypr-os-custom/scripts/record.sh --app
bind = $mainMod SHIFT, PRINT, exec, ~/hypr-os-custom/scripts/record.sh --live

# ── OCR ─────────────────────────────────────────────────────
bind = $mainMod SHIFT, O, exec, ~/hypr-os-custom/scripts/ocr.sh

# ── Share ───────────────────────────────────────────────────
bind = $mainMod SHIFT, H, exec, ~/hypr-os-custom/scripts/share.sh

# ── Modes ───────────────────────────────────────────────────
bind = $mainMod SHIFT, G, exec, ~/hypr-os-custom/scripts/modes.sh gaming
bind = $mainMod SHIFT, S, exec, ~/hypr-os-custom/scripts/modes.sh study
bind = $mainMod SHIFT, B, exec, ~/hypr-os-custom/scripts/modes.sh battery
bind = $mainMod SHIFT, K, exec, ~/hypr-os-custom/scripts/modes.sh coding
bind = $mainMod SHIFT, M, exec, ~/hypr-os-custom/scripts/modes.sh presentation

# ── Media Keys ──────────────────────────────────────────────
bindel = , XF86AudioRaiseVolume, exec, pamixer -i 5
bindel = , XF86AudioLowerVolume, exec, pamixer -d 5
bindl = , XF86AudioMute, exec, pamixer -t
bindl = , XF86AudioMicMute, exec, pamixer --default-source -t
bindl = , XF86AudioPlay, exec, playerctl play-pause
bindl = , XF86AudioNext, exec, playerctl next
bindl = , XF86AudioPrev, exec, playerctl previous
bindel = , XF86MonBrightnessUp, exec, brightnessctl set +5%
bindel = , XF86MonBrightnessDown, exec, brightnessctl set 5%-

# ── Scratchpad / Minimize (dock.sh) ─────────────────────────
bind = $mainMod, W, exec, ~/hypr-os-custom/scripts/dock.sh --toggle-scratchpad

# ── Extra shortcuts ─────────────────────────────────────────
bind = $mainMod SHIFT, F, exec, ~/hypr-os-custom/scripts/launcher.sh --fan
bind = $mainMod SHIFT, P, exec, ~/hypr-os-custom/scripts/launcher.sh --process
bind = $mainMod SHIFT, V, exec, ~/hypr-os-custom/scripts/clipboard.sh --file "$(wl-paste)"
bind = $mainMod, M, exec, hyprctl dispatch hyprexpo:expo toggle 2>/dev/null || true
bind = $mainMod, I, exec, kitty -e btop

# ── Kill heavy processes ────────────────────────────────────
bind = CTRL, M, exec, pkill -f "steam" 2>/dev/null; pkill -f "discord" 2>/dev/null; pkill -f "firefox" 2>/dev/null; sync && echo 3 | sudo tee /proc/sys/vm/drop_caches 2>/dev/null; notify-send "Memory Cleanup" "Cleared caches and killed heavy processes"

```

---

# FILE: `configs/hypr/misc.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Miscellaneous Settings
# ═══════════════════════════════════════════════════════════════

# ── VFR ─────────────────────────────────────────────────────
misc:vfr = true
misc:vrr = 2

# ── Fullscreen ──────────────────────────────────────────────
misc:no_border_on_fullscreen = true
misc:mouse_move_enables_dpms = true
misc:key_press_enables_dpms = false

# ── Cursor ──────────────────────────────────────────────────
misc:cursor_inactive_timeout = 5
misc:disable_autoreload = true
misc:enable_swallow = false
misc:swallow_regex =
misc:swallow_exception_regex =
misc:animate_mouse_windowdragging = true
misc:always_follow_on_dnd = true
misc:layers_hog_keyboard_focus = true
misc:new_window_takes_over_fullscreen = 2

# ── Debug ───────────────────────────────────────────────────
debug:damage_tracking = 2
debug:colored_hyprctl_output = true
debug:overlay_pass = false
debug:suppress_errors = false
debug:watchdog_timeout = 0

```

---

# FILE: `configs/hypr/monitors.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Monitors (Auto-Detect)
# ═══════════════════════════════════════════════════════════════

# Auto-detect primary monitor
# Use 'preferred' resolution and refresh rate
# Secondary monitors can be added below

monitor = , preferred, auto, 1

# ── Laptop Internal Display ─────────────────────────────────
# monitor = eDP-1, preferred, 0x0, 1

# ── External Monitors (uncomment and adjust as needed) ──────
# monitor = HDMI-A-1, 2560x1440@144, 1920x0, 1
# monitor = DP-1, 1920x1080@60, 0x0, 1
# monitor = DP-2, 1920x1080@60, 3840x0, 1

# ── Workspace assignment per monitor ────────────────────────
# workspace = 1, monitor:eDP-1
# workspace = 2, monitor:eDP-1
# workspace = 3, monitor:eDP-1
# workspace = 4, monitor:eDP-1
# workspace = 5, monitor:eDP-1
# workspace = 6, monitor:HDMI-A-1
# workspace = 7, monitor:HDMI-A-1
# workspace = 8, monitor:HDMI-A-1
# workspace = 9, monitor:HDMI-A-1
# workspace = 10, monitor:HDMI-A-1

```

---

# FILE: `configs/hypr/windowrules.conf`

```ini
# ═══════════════════════════════════════════════════════════════
# hypr-os-custom — Window Rules
# ═══════════════════════════════════════════════════════════════

# ── Workspace Assignments ───────────────────────────────────
windowrulev2 = workspace 1, class:(ags)
windowrulev2 = workspace 2, class:(code)
windowrulev2 = workspace 2, class:(jetbrains-*)
windowrulev2 = workspace 2, class:(nvim)
windowrulev2 = workspace 3, class:(firefox)
windowrulev2 = workspace 3, class:(chromium)
windowrulev2 = workspace 3, class:(google-chrome)
windowrulev2 = workspace 3, class:(brave-browser)
windowrulev2 = workspace 3, class:(org.telegram.desktop)
windowrulev2 = workspace 4, class:(Thunar)
windowrulev2 = workspace 4, class:(nemo)
windowrulev2 = workspace 4, class:(org.gnome.Nautilus)
windowrulev2 = workspace 5, class:(Spotify)
windowrulev2 = workspace 5, class:(vlc)
windowrulev2 = workspace 5, class:(io.bassi.Amberol)
windowrulev2 = workspace 6, class:(steam)
windowrulev2 = workspace 6, class:(steam_app*)
windowrulev2 = workspace 6, class:(lutris)
windowrulev2 = workspace 6, class:(heroic)
windowrulev2 = workspace 7, class:(discord)
windowrulev2 = workspace 7, class:(vesktop)
windowrulev2 = workspace 7, class:(Element)
windowrulev2 = workspace 8, class:(obsidian)
windowrulev2 = workspace 8, class:(logseq)
windowrulev2 = workspace 9, class:(Gimp)
windowrulev2 = workspace 9, class:(inkscape)
windowrulev2 = workspace 9, class:(krita)

# ── Float Rules ─────────────────────────────────────────────
windowrulev2 = float, class:(pavucontrol)
windowrulev2 = float, class:(blueman-manager)
windowrulev2 = float, class:(org.blueman.Applet)
windowrulev2 = float, class:(org.blueman.BluemanApplet)
windowrulev2 = float, class:(nm-connection-editor)
windowrulev2 = float, class:(gnome-control-center)
windowrulev2 = float, class:(Xfce4-power-manager-settings)
windowrulev2 = float, class:(qt5ct)
windowrulev2 = float, class:(nwg-look)
windowrulev2 = float, class:(Lxappearance)
windowrulev2 = float, title:(Authentication Required*)
windowrulev2 = float, title:(Confirm*)
windowrulev2 = float, title:(Enter Password*)
windowrulev2 = float, title:(Firefox — Sharing Indicator)
windowrulev2 = float, title:(Picture-in-Picture)

# ── Rofi / Popups ───────────────────────────────────────────
windowrulev2 = float, class:(rofi)
windowrulev2 = noblur, class:(rofi)
windowrulev2 = noanim, class:(rofi)
windowrulev2 = noborder, class:(rofi)
windowrulev2 = stayfocused, class:(rofi)
windowrulev2 = dimaround, class:(rofi)

# ── Swaync ──────────────────────────────────────────────────
windowrulev2 = float, class:(swaync-control-center)
windowrulev2 = noblur, class:(swaync-control-center)
windowrulev2 = nofocus, class:(swaync-control-center)
windowrulev2 = float, class:(swaync-notification-window)
windowrulev2 = noblur, class:(swaync-notification-window)
windowrulev2 = nofocus, class:(swaync-notification-window)
windowrulev2 = noborder, class:(swaync-notification-window)
windowrulev2 = noanim, class:(swaync-notification-window)

# ── AGS Windows ─────────────────────────────────────────────
windowrulev2 = float, class:(^ags$)
windowrulev2 = noblur, class:(^ags$)
windowrulev2 = nofocus, class:(^ags$)
windowrulev2 = noborder, class:(^ags$)
windowrulev2 = noanim, class:(^ags$)
windowrulev2 = layer, class:(^ags$)

# ── Opacity Rules ───────────────────────────────────────────
windowrulev2 = opacity 0.92, class:(kitty)
windowrulev2 = opacity 0.92, class:(Alacritty)
windowrulev2 = opacity 0.95, class:(firefox)
windowrulev2 = opacity 0.85 0.75, class:(code)
windowrulev2 = opacity 0.85 0.75, class:(jetbrains-*)

# ── Special Rules ───────────────────────────────────────────
windowrulev2 = stayfocused, class:(pinentry-*)
windowrulev2 = center, class:(pavucontrol)
windowrulev2 = center, class:(nm-connection-editor)
windowrulev2 = size 60% 60%, class:(pavucontrol)
windowrulev2 = size 80% 80%, class:(blueman-manager)
windowrulev2 = noborder, class:(firefox), fullscreen:1
windowrulev2 = bordercolor rgb(f38ba8) rgb(1e1e2e), class:(steam)
windowrulev2 = idleinhibit focus, class:(steam)
windowrulev2 = idleinhibit focus, class:(mpv)
windowrulev2 = idleinhibit focus, class:(vlc)
windowrulev2 = idleinhibit fullscreen, class:(firefox)
windowrulev2 = maxsize 1 1, class:(xwaylandvideobridge)
windowrulev2 = float, class:(xwaylandvideobridge)

```

---

# FILE: `configs/kitty/current-theme.conf`

```ini
include themes/dark.conf

```

---

# FILE: `configs/kitty/kitty.conf`

```ini
font_family      Mona Sans
bold_font         Mona Sans Bold
italic_font       Mona Sans Italic
bold_italic_font  Mona Sans Bold Italic
font_size         12

foreground #cdd6f4
background #1e1e2e

cursor #f5e0dc
cursor_text_color #1e1e2e

selection_foreground #1e1e2e
selection_background #f5e0dc

url_color #89b4fa

mark1_foreground #1e1e2e
mark1_background #a6e3a1
mark2_foreground #1e1e2e
mark2_background #f9e2af
mark3_foreground #1e1e2e
mark3_background #f38ba8

padding_left   12
padding_right  12
padding_top    12
padding_bottom 12

background_opacity 0.92
background_blur 16

shell fish

window_padding_width 4
confirm_os_window_close 0

hide_window_decorations no
window_border_width 0px
active_border_color #89b4fa
inactive_border_color #313244
bell_border_color #f9e2af

tab_bar_style powerline
tab_bar_edge top
tab_bar_margin_width 0
tab_bar_margin_height 4 0
tab_bar_style powerline
active_tab_foreground #1e1e2e
active_tab_background #89b4fa
inactive_tab_foreground #cdd6f4
inactive_tab_background #313244
tab_bar_min_tabs 2

cursor_shape underline
cursor_underline_thickness 2
cursor_blink_interval 0
cursor_stop_blinking_after 15.0

scrollback_lines 10000
scrollback_pager_history_size 10000
scrollback_pager nvim +%i -c "norm! G" -
scrollback_pager_history_size 10000

mouse_hide_wait 3.0
url_style curly

strip_trailing_spaces smart

copy_on_select clipboard-and-primary
paste_receive_from_clipboard true
paste_confirm_from_clipboard paste_and_quit

map ctrl+shift+z toggle_layout stack

include current-theme.conf

```

---

# FILE: `configs/kitty/themes/coding.conf`

```ini
# High-contrast green-on-dark coding theme — kitty
foreground #00ff41
background #0d0d0d
selection_foreground #0d0d0d
selection_background #00ff41

# Black
color0 #1a1a1a
color8 #333333

# Red
color1 #ff3355
color9 #ff4466

# Green
color2  #00ff41
color10 #33ff66

# Yellow
color3  #ffcc00
color11 #ffdd33

# Blue
color4  #3399ff
color12 #55aaff

# Magenta
color5  #cc66ff
color13 #dd88ff

# Cyan
color6  #00cccc
color14 #33dddd

# White
color7  #cccccc
color15 #eeeeee

cursor #00ff41
cursor_text_color #0d0d0d

active_tab_foreground #0d0d0d
active_tab_background #00ff41
inactive_tab_foreground #cccccc
inactive_tab_background #1a1a1a

```

---

# FILE: `configs/kitty/themes/dark.conf`

```ini
# Catppuccin Mocha (dark) — kitty theme
foreground #cdd6f4
background #1e1e2e
selection_foreground #1e1e2e
selection_background #f5e0dc

# Black
color0 #45475a
color8 #585b70

# Red
color1 #f38ba8
color9 #f38ba8

# Green
color2  #a6e3a1
color10 #a6e3a1

# Yellow
color3  #f9e2af
color11 #f9e2af

# Blue
color4  #89b4fa
color12 #89b4fa

# Magenta
color5  #cba6f7
color13 #cba6f7

# Cyan
color6  #94e2d5
color14 #94e2d5

# White
color7  #bac2de
color15 #a6adc8

# Cursor
cursor #f5e0dc
cursor_text_color #1e1e2e

# Tab bar
active_tab_foreground #1e1e2e
active_tab_background #89b4fa
inactive_tab_foreground #cdd6f4
inactive_tab_background #313244

```

---

# FILE: `configs/kitty/themes/light.conf`

```ini
# Catppuccin Latte (light) — kitty theme
foreground #4c4f69
background #eff1f5
selection_foreground #eff1f5
selection_background #dc8a78

# Black
color0 #5c5f77
color8 #6c6f85

# Red
color1 #d20f39
color9 #d20f39

# Green
color2  #40a02b
color10 #40a02b

# Yellow
color3  #df8e1d
color11 #df8e1d

# Blue
color4  #1e66f5
color12 #1e66f5

# Magenta
color5  #8839ef
color13 #8839ef

# Cyan
color6  #04a5e5
color14 #04a5e5

# White
color7  #acb0be
color15 #bcc0cc

# Cursor
cursor #dc8a78
cursor_text_color #eff1f5

active_tab_foreground #eff1f5
active_tab_background #1e66f5
inactive_tab_foreground #4c4f69
inactive_tab_background #ccd0da

```

---

# FILE: `configs/rofi/clipboard.rasi`

```css
* {
    font: "JetBrains Mono Nerd 11";
    location: center;
}

window {
    transparency: "real";
    width: 500px;
    border-radius: 12px;
    background-color: rgba(30, 30, 46, 0.95);
    border: 1px solid rgba(69, 71, 90, 0.5);
}

mainbox {
    children: [ inputbar, listview ];
    spacing: 8px;
    padding: 12px;
}

inputbar {
    background-color: rgba(49, 50, 68, 0.6);
    border-radius: 8px;
    padding: 8px 12px;
    text-color: #cdd6f4;
}

listview {
    lines: 15;
    columns: 1;
    spacing: 2px;
}

element {
    padding: 6px 10px;
    border-radius: 6px;
    text-color: #cdd6f4;
}

element selected {
    background-color: rgba(137, 180, 250, 0.25);
    text-color: #89b4fa;
}

element-icon {
    size: 18px;
}

keybind {
    Delete: "exec cliphist delete";
}

```

---

# FILE: `configs/rofi/config.rasi`

```css
* {
    font: "Mona Sans 12";
    location: center;
    no-border: true;
}

window {
    transparency: "real";
    fullscreen: false;
    width: 400px;
    border-radius: 12px;
    background-color: rgba(30, 30, 46, 0.95);
    border: 1px solid rgba(69, 71, 90, 0.5);
}

mainbox {
    children: [ inputbar, listview ];
    spacing: 8px;
    padding: 12px;
}

inputbar {
    background-color: rgba(49, 50, 68, 0.6);
    border-radius: 8px;
    padding: 8px 12px;
    text-color: #cdd6f4;
    placeholder-color: #a6adc8;
}

listview {
    lines: 8;
    columns: 1;
    spacing: 4px;
}

element {
    padding: 8px 12px;
    border-radius: 8px;
    text-color: #cdd6f4;
}

element selected {
    background-color: rgba(137, 180, 250, 0.25);
    text-color: #89b4fa;
}

element-icon {
    size: 24px;
}

element-text {
    vertical-align: 0.5;
    text-color: inherit;
}

```

---

# FILE: `configs/rofi/emoji.rasi`

```css
* {
    font: "Mona Sans 12";
    location: center;
}

window {
    transparency: "real";
    width: 450px;
    height: 400px;
    border-radius: 18px;
    background-color: rgba(30, 30, 46, 0.95);
    border: 1px solid rgba(69, 71, 90, 0.5);
}

mainbox {
    children: [ inputbar, listview ];
    spacing: 8px;
    padding: 12px;
}

inputbar {
    background-color: rgba(49, 50, 68, 0.6);
    border-radius: 8px;
    padding: 8px 12px;
    text-color: #cdd6f4;
    placeholder-color: #a6adc8;
}

listview {
    layout: horizontal;
    lines: 6;
    columns: 8;
    spacing: 4px;
    cycle: true;
}

element {
    padding: 6px;
    border-radius: 8px;
    font-size: 28px;
}

element selected {
    background-color: rgba(137, 180, 250, 0.25);
}

element-icon {
    size: 32px;
}

```

---

# FILE: `configs/rofi/launcher.rasi`

```css
* {
    font: "Mona Sans 12";
    location: center;
}

window {
    transparency: "real";
    fullscreen: false;
    width: 680px;
    height: 520px;
    border-radius: 18px;
    background-color: rgba(30, 30, 46, 0.95);
    border: 1px solid rgba(69, 71, 90, 0.5);
}

mainbox {
    children: [ inputbar, listview ];
    spacing: 8px;
    padding: 16px;
}

inputbar {
    background-color: rgba(49, 50, 68, 0.6);
    border-radius: 10px;
    padding: 10px 14px;
    text-color: #cdd6f4;
    placeholder-color: #a6adc8;
    font: "Mona Sans 13";
}

listview {
    layout: vertical;
    lines: 8;
    columns: 4;
    spacing: 8px;
    cycle: true;
    dynamic: true;
}

element {
    padding: 10px;
    border-radius: 12px;
    text-color: #cdd6f4;
    orientation: vertical;
    children: [ element-icon, element-text ];
    transition: background-color 150ms ease;
}

element normal {
    background-color: rgba(49, 50, 68, 0.2);
}

element selected {
    background-color: rgba(137, 180, 250, 0.25);
    text-color: #89b4fa;
}

element-icon {
    size: 48px;
    vertical-align: 0.5;
    horizontal-align: 0.5;
}

element-text {
    font: "Mona Sans 10";
    text-color: inherit;
    horizontal-align: 0.5;
    vertical-align: 0.5;
}

```

---

# FILE: `configs/rofi/powermenu.rasi`

```css
* {
    font: "Mona Sans 14";
    location: center;
}

window {
    transparency: "real";
    width: 500px;
    border-radius: 24px;
    background-color: rgba(30, 30, 46, 0.95);
    border: 1px solid rgba(69, 71, 90, 0.5);
}

mainbox {
    children: [ listview ];
    spacing: 12px;
    padding: 24px 20px;
}

listview {
    layout: horizontal;
    lines: 1;
    columns: 4;
    spacing: 12px;
    cycle: false;
}

element {
    orientation: vertical;
    padding: 20px 16px;
    border-radius: 16px;
    text-color: #cdd6f4;
    background-color: rgba(49, 50, 68, 0.4);
    children: [ element-icon, element-text ];
    transition: background-color 150ms ease;
}

element selected {
    background-color: rgba(243, 139, 168, 0.3);
    text-color: #f38ba8;
}

element-icon {
    size: 40px;
    vertical-align: 0.5;
    horizontal-align: 0.5;
}

element-text {
    font: "Mona Sans 11";
    text-color: inherit;
    horizontal-align: 0.5;
    margin: 6px 0 0 0;
}

button {
    font-size: 14px;
}

```

---

# FILE: `configs/rofi/search.rasi`

```css
* {
    font: "Mona Sans 12";
    location: center;
}

window {
    transparency: "real";
    width: 500px;
    border-radius: 12px;
    background-color: rgba(30, 30, 46, 0.95);
    border: 1px solid rgba(69, 71, 90, 0.5);
}

mainbox {
    children: [ inputbar, listview ];
    spacing: 8px;
    padding: 12px;
}

inputbar {
    background-color: rgba(49, 50, 68, 0.6);
    border-radius: 8px;
    padding: 8px 12px;
    text-color: #cdd6f4;
    placeholder-color: #a6adc8;
}

listview {
    lines: 12;
    columns: 1;
    spacing: 2px;
}

element {
    padding: 6px 10px;
    border-radius: 6px;
    text-color: #cdd6f4;
}

element selected {
    background-color: rgba(137, 180, 250, 0.25);
    text-color: #89b4fa;
}

element-icon {
    size: 20px;
}

```

---

# FILE: `configs/starship/starship.toml`

```toml
format = """
[](#89b4fa)\
$os\
$username\
[](bg:#313244 fg:#89b4fa)\
$directory\
[](fg:#313244 bg:#45475a)\
$git_branch\
$git_status\
[](fg:#45475a bg:#585b70)\
$python\
$node\
$go\
$rust\
[](fg:#585b70)\
$fill\
$cmd_duration\
$line_break\
$character\
"""

[directory]
style = "fg:#cdd6f4 bg:#313244"
format = "[ $path ]($style)"
truncation_length = 3
truncation_symbol = "…/"
repo_root_style = "fg:#a6e3a1 bg:#313244"

[git_branch]
style = "fg:#a6e3a1 bg:#45475a"
format = "[ $symbol$branch ]($style)"

[git_status]
style = "fg:#f38ba8 bg:#45475a"
format = "[$all_status$ahead_behind]($style)"

[python]
style = "fg:#f9e2af bg:#585b70"
format = "[ $symbol$version ]($style)"

[node]
style = "fg:#89b4fa bg:#585b70"
format = "[ $symbol$version ]($style)"

[go]
style = "fg:#89b4fa bg:#585b70"
format = "[ $symbol$version ]($style)"

[rust]
style = "fg:#f5c2e7 bg:#585b70"
format = "[ $symbol$version ]($style)"

[cmd_duration]
style = "fg:#a6adc8"
format = "[⏱ $duration ]($style)"
min_time = 2000

[character]
success_symbol = "[❯](fg:#89b4fa)"
error_symbol = "[❯](fg:#f38ba8)"
vicmd_symbol = "[❮](fg:#cba6f7)"

[os]
disabled = false
style = "fg:#cdd6f4 bg:#89b4fa"
format = "[ $symbol ]($style)"

[username]
style_user = "fg:#cdd6f4 bg:#89b4fa"
style_root = "fg:#cdd6f4 bg:#f38ba8"
format = "[ $user ]($style)"
show_always = false

[fill]
style = "fg:#45475a"
symbol = "·"

```

---

# FILE: `configs/swaync/config.json`

```json
{
  "position": "top-center",
  "max-notifications": 5,
  "notification-body-text-limit": 200,
  "notification-limit": 50,
  "notification-icon-size": 36,
  "notification-visibility": {
    "app-name": false,
    "app-icon": true,
    "body": true,
    "buttons": true,
    "image": true,
    "summary": true
  },
  "notification-window-width": 380,
  "notification-window-margin": [12, 12, 12, 12],
  "notification-close-on-click": true,
  "notification-inline-replies": true,
  "notification-timeout": 4000,
  "timeout": 10,
  "positionX": "center",
  "positionY": "top",
  "control-center-margin-top": 8,
  "control-center-margin-bottom": 8,
  "control-center-margin-right": 8,
  "control-center-margin-left": 8,
  "control-center-width": 400,
  "control-center-height": 700,
  "fit-to-screen": true,
  "widgets": ["notifications", "buttons-grid", "dnd", "mpris", "volume"],
  "widget-config": {
    "buttons-grid": {
      "buttons": [
        ["", "Power", "~/.config/hypr/scripts/powermenu.sh"],
        ["", "WiFi", "nmtui"],
        ["", "Bluetooth", "bluetoothctl power on"],
        ["", "Volume", "pavucontrol"],
        ["", "Calendar", "gnome-calendar --show"],
        ["", "Screenshot", "~/.config/hypr/scripts/screenshot.sh --menu"]
      ]
    },
    "mpris": {
      "image-position": "left",
      "image-radius": 12,
      "image-size": 56
    },
    "volume": {
      "label": "Volume"
    },
    "dnd": {
      "label": "Do Not Disturb"
    }
  }
}

```

---

# FILE: `configs/swaync/style.css`

```css
/* ───────────────────────────────────────────
   swaync — iOS/Android-style Sway Notification Center
   ─────────────────────────────────────────── */

* {
    all: unset;
    font-family: "Mona Sans", sans-serif;
    font-size: 13px;
    color: #cdd6f4;
}

.notification-row {
    outline: none;
    margin: 6px 0;
}

.notification {
    background-color: rgba(30, 30, 46, 0.92);
    border-radius: 18px;
    border: 1px solid rgba(69, 71, 90, 0.4);
    margin: 4px 12px;
    padding: 14px;
    box-shadow: 0 4px 16px rgba(0, 0, 0, 0.35);
    animation: slideIn 300ms cubic-bezier(0.25, 0.1, 0.25, 1);
}

@keyframes slideIn {
    from {
        opacity: 0;
        transform: translateY(-24px) scale(0.95);
    }
    to {
        opacity: 1;
        transform: translateY(0) scale(1);
    }
}

.notification-default-action {
    border-radius: 14px;
    padding: 10px;
}

.notification-default-action:hover {
    background-color: rgba(69, 71, 90, 0.25);
}

.notification-content {
    spacing: 10px;
}

.notification-actions {
    spacing: 8px;
    padding-top: 10px;
}

.notification-action-button {
    background-color: rgba(49, 50, 68, 0.6);
    border-radius: 10px;
    padding: 8px 14px;
    font-size: 12px;
}

.notification-action-button:hover {
    background-color: rgba(137, 180, 250, 0.2);
}

.close-button {
    background-color: rgba(243, 139, 168, 0.15);
    border-radius: 999px;
    padding: 4px 10px;
    min-width: 20px;
    min-height: 20px;
}

.close-button:hover {
    background-color: rgba(243, 139, 168, 0.35);
}

.notification-icon {
    margin-right: 10px;
    font-size: 24px;
}

.notification-image {
    border-radius: 14px;
}

.summary {
    font-weight: bold;
    color: #cdd6f4;
    font-size: 14px;
    margin-bottom: 2px;
}

.body {
    color: #a6adc8;
    font-size: 12px;
    line-height: 1.4;
}

/* ── Control Center (panel) ──────────── */
.control-center {
    background-color: rgba(30, 30, 46, 0.95);
    border-radius: 20px;
    border: 1px solid rgba(69, 71, 90, 0.4);
    padding: 16px;
    box-shadow: 0 8px 32px rgba(0, 0, 0, 0.45);
    margin: 8px;
}

.control-center-list {
    background: transparent;
    spacing: 8px;
}

.control-center-list-placeholder {
    color: #a6adc8;
    font-style: italic;
    padding: 24px;
}

.floating-notifications {
    background: transparent;
    margin: 4px;
}

/* ── Widgets ──────────────────────────── */
.widget-buttons-grid {
    spacing: 8px;
    padding: 12px 0;
}

.widget-buttons-grid > button {
    background-color: rgba(49, 50, 68, 0.5);
    border-radius: 12px;
    padding: 10px;
    min-width: 72px;
    min-height: 56px;
    font-size: 16px;
    transition: background-color 150ms ease;
}

.widget-buttons-grid > button:hover {
    background-color: rgba(137, 180, 250, 0.2);
}

.widget-dnd {
    padding: 10px 0;
    font-size: 14px;
}

.widget-dnd > switch {
    border-radius: 999px;
    background-color: rgba(69, 71, 90, 0.5);
    min-width: 48px;
    min-height: 24px;
}

.widget-dnd > switch:checked {
    background-color: #89b4fa;
}

.widget-mpris {
    background-color: rgba(49, 50, 68, 0.35);
    border-radius: 14px;
    padding: 14px;
    margin-top: 10px;
}

/* ── iOS Green Dot Badge ─────────────── */
.notification-badge {
    background-color: #22c55e;
    border-radius: 999px;
    min-width: 10px;
    min-height: 10px;
    box-shadow: 0 0 6px rgba(34, 197, 94, 0.5);
}

/* Green dot in bottom-right corner */
.floating-notifications .notification:first-child::after {
    content: "";
    position: absolute;
    bottom: 8px;
    right: 8px;
    width: 8px;
    height: 8px;
    background-color: #22c55e;
    border-radius: 999px;
    box-shadow: 0 0 4px rgba(34, 197, 94, 0.5);
}

```

---

# FILE: `daemons/activity_indicator.py`

```python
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

```

---

# FILE: `daemons/auto_brightness.py`

```python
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

```

---

# FILE: `daemons/brightness.service`

```ini
[Unit]
Description=hypr-os Auto Brightness Daemon
Documentation=https://github.com/hypr-os-custom
After=graphical-session.target
Requires=graphical-session.target

[Service]
Type=simple
ExecStart=%h/hypr-os-custom/daemons/auto_brightness.py
Restart=on-failure
RestartSec=30
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=graphical-session.target

```

---

# FILE: `daemons/cleanup.timer`

```ini
[Unit]
Description=Weekly pacman cache cleanup

[Timer]
OnCalendar=weekly
Persistent=true

[Install]
WantedBy=timers.target

```

---

# FILE: `daemons/clipboard_daemon.py`

```python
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

```

---

# FILE: `daemons/logic.py`

```python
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

```

---

# FILE: `daemons/logic.service`

```ini
[Unit]
Description=hypr-os Logic Daemon
Documentation=https://github.com/hypr-os-custom
After=graphical-session.target
Requires=graphical-session.target

[Service]
Type=simple
ExecStart=%h/hypr-os-custom/daemons/logic.py
Restart=on-failure
RestartSec=10
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=graphical-session.target

```

---

# FILE: `daemons/mode_daemon.py`

```python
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

```

---

# FILE: `daemons/update.timer`

```ini
[Unit]
Description=Package update check on network connect

[Timer]
OnBootSec=5min
OnUnitActiveSec=1h
RandomizedDelaySec=10min

[Install]
WantedBy=timers.target

```

---

# FILE: `install.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"
LOG_FILE="$HYPR_OS_DIR/logs/install.log"
mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

log "=== hypr-os-custom Bootstrap ==="

# 1. Check arch + internet
log "Checking system..."
ARCH=$(uname -m)
if [ "$ARCH" != "x86_64" ]; then
    log "ERROR: x86_64 required (got $ARCH)"
    exit 1
fi

if ! ping -c1 archlinux.org &>/dev/null; then
    log "ERROR: No internet connection"
    exit 1
fi

# 2. Install yay if missing
if ! command -v yay &>/dev/null; then
    log "Installing yay..."
    sudo pacman -S --noconfirm --needed base-devel git
    TMP=$(mktemp -d)
    git clone https://aur.archlinux.org/yay.git "$TMP/yay"
    cd "$TMP/yay"
    makepkg -si --noconfirm
    rm -rf "$TMP"
    log "yay installed"
fi

# 3. Pacman packages
if [ -f "$HYPR_OS_DIR/packages/pacman.txt" ]; then
    log "Installing pacman packages..."
    sudo pacman -S --noconfirm --needed - < "$HYPR_OS_DIR/packages/pacman.txt" 2>>"$LOG_FILE" || true
fi

# 4. AUR packages
if [ -f "$HYPR_OS_DIR/packages/aur.txt" ]; then
    log "Installing AUR packages..."
    yay -S --noconfirm --needed - < "$HYPR_OS_DIR/packages/aur.txt" 2>>"$LOG_FILE" || true
fi

# 5. Python packages
if [ -f "$HYPR_OS_DIR/packages/pip.txt" ]; then
    log "Installing Python packages..."
    pip install --user -r "$HYPR_OS_DIR/packages/pip.txt" 2>>"$LOG_FILE" || true
fi

# 6. Symlinks
log "Setting up symlinks..."
bash "$HYPR_OS_DIR/scripts/setup/symlinks.sh" 2>>"$LOG_FILE"

# 6b. Asset placeholders
mkdir -p "$HYPR_OS_DIR/assets/grub"
mkdir -p "$HYPR_OS_DIR/assets/login"
mkdir -p "$HYPR_OS_DIR/cache/wallpapers"
echo "Place your GRUB theme assets here" > "$HYPR_OS_DIR/assets/grub/README.md"
echo "Place your SDDM login theme assets here" > "$HYPR_OS_DIR/assets/login/README.md"
log "Asset directories created"

# 7. Fonts
log "Installing fonts..."
bash "$HYPR_OS_DIR/scripts/setup/fonts.sh" 2>>"$LOG_FILE"

# 8. GRUB theme
log "Setting up GRUB..."
bash "$HYPR_OS_DIR/scripts/setup/grub/install.sh" 2>>"$LOG_FILE" || true

# 9. SDDM
log "Setting up SDDM..."
bash "$HYPR_OS_DIR/scripts/setup/sddm/install.sh" 2>>"$LOG_FILE" || true

# 10. Services
log "Enabling services..."
bash "$HYPR_OS_DIR/scripts/setup/services.sh" 2>>"$LOG_FILE"

# 11. Permissions
log "Setting permissions..."
bash "$HYPR_OS_DIR/scripts/setup/permissions.sh" 2>>"$LOG_FILE"

# 12. Dark theme
log "Applying dark theme..."
bash "$HYPR_OS_DIR/scripts/setup/themes.sh" 2>>"$LOG_FILE"

log "=== Install complete ==="
echo ""
echo "Reboot and select Hyprland in SDDM"

```

---

# FILE: `packages/aur.txt`

```text
# hypr-os-custom — AUR packages
hyprgrass
hyprexpo
bibata-cursor-theme-bin
catppuccin-gtk-theme-mocha
sddm-sugar-candy-git
nerd-fonts-jetbrains-mono
mona-sans-fonts
nbfc-linux
gsconnect
rofimoji
swayosd-git
cliphist

```

---

# FILE: `packages/pacman.txt`

```text
# hypr-os-custom — Pacman packages
hyprland
hyprlock
hypridle
xdg-desktop-portal-hyprland
ags
swaync
rofi-wayland
wl-clipboard
cliphist
kitty
fish
starship
fzf
zoxide
eza
bat
grim
slurp
grimblast
wf-recorder
swww
hyprpaper
playerctl
pamixer
brightnessctl
wlogout
nwg-look
qt5ct
kvantum
pipewire
wireplumber
pipewire-pulse
thunar
tumbler
ffmpegthumbnailer
tesseract
tesseract-data-eng
networkmanager
bluetooth
python
python-requests
python-dbus
sddm
grub
os-prober
plymouth
warpinator
libinput

```

---

# FILE: `packages/pip.txt`

```text
# hypr-os-custom — Python packages
requests
dbus-python

```

---

# FILE: `scripts/backup.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="$HOME/hypr-os-custom-backup"
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
BACKUP_PATH="$BACKUP_DIR/backup_$TIMESTAMP"

mkdir -p "$BACKUP_PATH"

rsync -avh --progress \
    "$HOME/hypr-os-custom/configs/" \
    "$HOME/hypr-os-custom/scripts/" \
    "$HOME/hypr-os-custom/daemons/" \
    "$HOME/hypr-os-custom/themes/" \
    "$BACKUP_PATH/" 2>&1 | tail -5

notify-send "Backup" "Saved to $BACKUP_PATH"
echo "$BACKUP_PATH"

```

---

# FILE: `scripts/cleanup.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/hypr-os-custom/logs/update.log"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Running cleanup..." >>"$LOG"

# Pacman cache cleanup (keep last 2 versions)
sudo paccache -rk2 2>>"$LOG" || true

# Remove orphaned packages
ORPHANS=$(pacman -Qtdq 2>/dev/null || true)
if [ -n "$ORPHANS" ]; then
    sudo pacman -Rns $ORPHANS --noconfirm 2>>"$LOG" || true
fi

# Clean temp files
sudo rm -rf /tmp/* 2>/dev/null || true

# Journal cleanup
sudo journalctl --vacuum-time=7d 2>>"$LOG" || true

# Clear clipboard history
cliphist wipe 2>/dev/null || true

notify-send "Cleanup" "System cleaned: cache, orphans, tmp, journal"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Cleanup complete" >>"$LOG"

```

---

# FILE: `scripts/clipboard.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# CLIPBOARD: open/tags/clear with proper tag search and individual delete
# BUG FIX: fzf integration, --tags flag filters by search term, --delete

CACHE_DIR="$HOME/hypr-os-custom/cache/generated"
CLIPBOARD_JSON="$CACHE_DIR/clipboard.json"

case "${1:-}" in
    --open|"")
        cliphist list | rofi -dmenu -p "Clipboard" \
            -theme ~/.config/rofi/clipboard.rasi \
            -kb-delete-entry "Delete" \
            -kb-remove-entry "Shift+Delete" | cliphist decode | wl-copy
        ;;
    --tags)
        TAG="${2:-}"
        if [ -n "$TAG" ]; then
            cliphist list | grep -i "$TAG" | fzf --multi | cliphist decode | wl-copy
        else
            cliphist list | fzf --multi --prompt="Search clipboard (tag/term): " | cliphist decode | wl-copy
        fi
        notify-send "Clipboard" "Tagged items copied" -i edit-paste
        ;;
    --delete)
        ITEM=$(cliphist list | rofi -dmenu -p "Delete item" \
            -theme ~/.config/rofi/clipboard.rasi)
        [ -n "$ITEM" ] && echo "$ITEM" | cliphist delete
        notify-send "Clipboard" "Item deleted" -i edit-paste
        ;;
    --delete-all|--clear)
        cliphist wipe
        echo '[]' > "$CLIPBOARD_JSON"
        notify-send "Clipboard" "History wiped" -i edit-paste
        ;;
    --file)
        # Store a file path permanently
        FILE="${2:-}"
        if [ -n "$FILE" ] && [ -f "$FILE" ]; then
            echo "$FILE" | wl-copy
            python3 -c "
import json, sys
p = '$CLIPBOARD_JSON'
try:
    d = json.load(open(p))
except: d = []
d.insert(0, {'text': '$FILE', 'type': 'file', 'source': 'persistent'})
with open(p, 'w') as f: json.dump(d[:100], f, indent=2)
" 2>/dev/null || true
            notify-send "Clipboard" "File path stored: $(basename "$FILE")"
        fi
        ;;
    *)
        echo "Usage: $0 {--open|--tags [TERM]|--delete|--delete-all|--file PATH}"
        exit 1
        ;;
esac

```

---

# FILE: `scripts/dock.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

SCRATCHPAD_FILE="$HOME/hypr-os-custom/state/scratchpad"

toggle_scratchpad() {
    local has_windows
    has_windows=$(hyprctl clients -j | python3 -c "
import json, sys
clients = json.load(sys.stdin)
for c in clients:
    if c.get('workspace', {}).get('id') == -1:
        print('yes')
        sys.exit(0)
print('no')
" 2>/dev/null)
    if [ "$has_windows" = "yes" ]; then
        hyprctl dispatch togglespecialworkspace
        echo "hidden" > "$SCRATCHPAD_FILE"
    else
        hyprctl dispatch togglespecialworkspace
        echo "visible" > "$SCRATCHPAD_FILE"
    fi
}

minimize_window() {
    local addr
    addr=$(hyprctl activewindow -j 2>/dev/null | python3 -c "
import json, sys
try:
    c = json.load(sys.stdin)
    print(c.get('address', ''))
except: pass
" 2>/dev/null)
    if [ -n "$addr" ]; then
        echo "$addr" >> "$SCRATCHPAD_FILE"
        hyprctl dispatch movetoworkspace special,address:"$addr"
    fi
}

restore_window() {
    if [ -s "$SCRATCHPAD_FILE" ]; then
        local addr
        addr=$(tail -1 "$SCRATCHPAD_FILE")
        hyprctl dispatch movetoworkspace 1,address:"$addr"
        head -n -1 "$SCRATCHPAD_FILE" > "${SCRATCHPAD_FILE}.tmp" && mv "${SCRATCHPAD_FILE}.tmp" "$SCRATCHPAD_FILE"
    fi
}

case "${1:-}" in
    --toggle-scratchpad) toggle_scratchpad ;;
    --minimize) minimize_window ;;
    --restore) restore_window ;;
    *)
        echo "Usage: $0 {--toggle-scratchpad|--minimize|--restore}"
        exit 1
        ;;
esac

```

---

# FILE: `scripts/fan.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# FAN CONTROL: uses hwmon sysfs or nbfc-linux
# BUG FIX: writes actual pwm values, not just state files

STATE_DIR="$HOME/hypr-os-custom/state"
FAN_SPEED_FILE="$STATE_DIR/fan_speed"
FAN_STATUS_FILE="$STATE_DIR/fan_status"

find_pwm() {
    for hwmon in /sys/class/hwmon/hwmon*/; do
        name=$(cat "${hwmon}name" 2>/dev/null || true)
        if [ -f "${hwmon}pwm1" ] && [ -f "${hwmon}fan1_input" ]; then
            echo "${hwmon}pwm1"
            return 0
        fi
    done
    return 1
}

case "${1:-}" in
    --on)
        PWM=$(find_pwm) || true
        if [ -n "$PWM" ]; then
            echo 255 > "$PWM" 2>/dev/null || true
        fi
        echo "enabled" > "$FAN_STATUS_FILE"
        notify-send "Fan" "Fan control enabled (auto)"
        ;;
    --off)
        PWM=$(find_pwm) || true
        if [ -n "$PWM" ]; then
            echo 0 > "$PWM" 2>/dev/null || true
        fi
        echo "disabled" > "$FAN_STATUS_FILE"
        notify-send "Fan" "Fan disabled"
        ;;
    --speed)
        PCT="${2:-50}"
        # Clamp 0-100
        [ "$PCT" -lt 0 ] && PCT=0
        [ "$PCT" -gt 100 ] && PCT=100
        PWM_VAL=$(( PCT * 255 / 100 ))
        PWM=$(find_pwm) || true
        if [ -n "$PWM" ]; then
            echo "$PWM_VAL" > "$PWM" 2>/dev/null || true
        fi
        echo "$PCT" > "$FAN_SPEED_FILE"
        notify-send "Fan" "Speed set to ${PCT}% (pwm=$PWM_VAL)"
        ;;
    --status)
        RPM="N/A"
        for f in /sys/class/hwmon/hwmon*/fan1_input; do
            [ -f "$f" ] && RPM=$(cat "$f") && break
        done
        echo "Fan RPM: $RPM"
        [ -f "$FAN_STATUS_FILE" ] && echo "Status: $(cat "$FAN_STATUS_FILE")"
        [ -f "$FAN_SPEED_FILE" ] && echo "Target: $(cat "$FAN_SPEED_FILE")%"
        ;;
    *)
        echo "Usage: $0 {--on|--off|--speed N|--status}"
        exit 1
        ;;
esac

```

---

# FILE: `scripts/gesture.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# GESTURE: quarter-tile, maximize, split, show-desktop, restore-windows
# BUG FIX: proper quarter-tile positioning, split = edge-tiling not workspace-move

case "${1:-}" in
    --quarter-tile)
        # Move to corner then resize to quarter
        case "${2:-tl}" in
            tl|tr|bl|br) CORNER="${2}" ;;
            *) CORNER="tl" ;;
        esac
        case "$CORNER" in
            tl) hyprctl dispatch movewindow 0 0 && hyprctl dispatch resize 50% 50% ;;
            tr) hyprctl dispatch movewindow 100% 0 && hyprctl dispatch resize 50% 50% ;;
            bl) hyprctl dispatch movewindow 0 100% && hyprctl dispatch resize 50% 50% ;;
            br) hyprctl dispatch movewindow 100% 100% && hyprctl dispatch resize 50% 50% ;;
        esac
        notify-send "Gesture" "Quarter tile: $CORNER"
        ;;
    --maximize)
        hyprctl dispatch fullscreen 1
        ;;
    --split-left)
        hyprctl dispatch split:movewindow l
        ;;
    --split-right)
        hyprctl dispatch split:movewindow r
        ;;
    --show-desktop)
        # Minimize all → special workspace
        hyprctl clients -j | python3 -c "
import json, sys
clients = json.load(sys.stdin)
for c in clients:
    wid = c.get('workspace', {}).get('id', -1)
    if wid > 0 and not c.get('floating', False):
        addr = c.get('address', '')
        if addr:
            print(addr)
" 2>/dev/null | while read -r addr; do
            [ -n "$addr" ] && hyprctl dispatch movetoworkspace special,address:"$addr"
        done
        notify-send "Gesture" "Show desktop"
        ;;
    --restore-windows)
        # Move all from special back to workspace 1
        hyprctl clients -j | python3 -c "
import json, sys
clients = json.load(sys.stdin)
for c in clients:
    wid = c.get('workspace', {}).get('id', -1)
    if wid == -1 and not c.get('floating', False):
        addr = c.get('address', '')
        if addr:
            print(addr)
" 2>/dev/null | while read -r addr; do
            [ -n "$addr" ] && hyprctl dispatch movetoworkspace 1,address:"$addr"
        done
        notify-send "Gesture" "Restore windows"
        ;;
    *)
        echo "Usage: $0 {--quarter-tile|--maximize|--split-left|--split-right|--show-desktop|--restore-windows}"
        exit 1
        ;;
esac

```

---

# FILE: `scripts/launcher.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# LAUNCHER: emoji picker / overview / apps / command palette / fan control
# BUG FIX: added command palette (SUPER+/), fan control, process search

case "${1:-}" in
    --emoji)
        rofi -show emoji -theme ~/.config/rofi/emoji.rasi
        ;;
    --overview)
        hyprctl dispatch hyprexpo:expo toggle 2>/dev/null || true
        notify-send "Overview" "Toggled workspace overview"
        ;;
    --apps)
        rofi -show drun -theme ~/.config/rofi/launcher.rasi
        ;;
    --palette)
        # Command palette: searchable list of all keybinds + custom actions
        CHOICE=$(printf " Open terminal\n Launch Firefox\n Open VS Code\n File manager\n Spotify\n Discord\n Steam\n Audio settings\n Network manager\n System settings\n Power menu\n Screenshot menu\n Record screen\n OCR capture\n Clipboard\n Sleep\n Reboot\n Lock\n" | rofi -dmenu -p "Command" -theme ~/.config/rofi/search.rasi)
        case "$CHOICE" in
            *terminal*) kitty ;;
            *Firefox*) firefox ;;
            *Code*) code ;;
            *File*) thunar ;;
            *Spotify*) spotify ;;
            *Discord*) discord ;;
            *Steam*) steam ;;
            *Audio*) pavucontrol ;;
            *Network*) nmtui ;;
            *Power*) "$HOME/hypr-os-custom/scripts/powermenu.sh" ;;
            *Screenshot*) "$HOME/hypr-os-custom/scripts/screenshot.sh" --menu ;;
            *Record*) "$HOME/hypr-os-custom/scripts/record.sh" --menu ;;
            *OCR*) "$HOME/hypr-os-custom/scripts/ocr.sh" ;;
            *Clipboard*) "$HOME/hypr-os-custom/scripts/clipboard.sh" ;;
            *Sleep*) systemctl suspend ;;
            *Reboot*) systemctl reboot ;;
            *Lock*) hyprlock ;;
            *) exit 0 ;;
        esac
        ;;
    --process)
        # Search running processes with rofi
        ps aux | rofi -dmenu -p "Process" -theme ~/.config/rofi/search.rasi | awk '{print $2}' | xargs -r kill 2>/dev/null || true
        ;;
    --fan)
        SPEED=$(printf "30%\n50%\n70%\n100%\nAuto\nOff\n" | rofi -dmenu -p "Fan Speed" -theme ~/.config/rofi/search.rasi)
        case "$SPEED" in
            *%) "$HOME/hypr-os-custom/scripts/fan.sh" --speed "${SPEED%\%}" ;;
            Auto) "$HOME/hypr-os-custom/scripts/fan.sh" --on ;;
            Off) "$HOME/hypr-os-custom/scripts/fan.sh" --off ;;
        esac
        ;;
    *)
        rofi -show drun -theme ~/.config/rofi/launcher.rasi
        ;;
esac

```

---

# FILE: `scripts/modes.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# MODES: apply system profiles
# BUG FIX: use valid hypridle reload, install cpufrequtils, no duplicate writes

MODE="${1:-}"
STATE_DIR="$HOME/hypr-os-custom/state"
MODE_FILE="$STATE_DIR/current_mode"

apply_mode() {
    local m="$1"
    echo "$m" >"$MODE_FILE"

    case "$m" in
        study)
            # disable screen off — write a custom hypridle override
            killall hypridle 2>/dev/null || true
            notify-send "Mode: Study" "No screen off, focus mode"
            ;;
        coding)
            killall wlsunset 2>/dev/null || true
            wlsunset -t 3500 -T 4000 &
            notify-send "Mode: Coding" "Night-light 3500K, dark theme"
            ;;
        battery)
            # kill sleeping apps
            for app in steam discord firefox; do
                pkill -f "$app" 2>/dev/null || true
            done
            if command -v cpupower &>/dev/null; then
                sudo cpupower frequency-set -g powersave 2>/dev/null || true
            fi
            notify-send "Mode: Battery" "Powersave governor, heavy apps killed"
            ;;
        gaming)
            pkill wlsunset 2>/dev/null || true
            killall hypridle 2>/dev/null || true
            if command -v cpupower &>/dev/null; then
                sudo cpupower frequency-set -g performance 2>/dev/null || true
            fi
            notify-send "Mode: Gaming" "Performance governor, no idle"
            ;;
        presentation)
            swaync-client -dn 2>/dev/null || true
            notify-send "Mode: Presentation" "DND enabled, fullscreen apps"
            ;;
        default|reset)
            pkill wlsunset 2>/dev/null || true
            hypridle &
            if command -v cpupower &>/dev/null; then
                sudo cpupower frequency-set -g schedutil 2>/dev/null || true
            fi
            swaync-client -df 2>/dev/null || true
            notify-send "Mode: Default" "All settings restored"
            ;;
    esac
}

if [ -z "$MODE" ]; then
    CURRENT=$(cat "$MODE_FILE" 2>/dev/null || echo "default")
    echo "Current mode: $CURRENT"
    echo "Usage: $0 {study|coding|battery|gaming|presentation|reset}"
    exit 0
fi

apply_mode "$MODE"

```

---

# FILE: `scripts/notifications.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# NOTIFICATIONS: swaync shortcuts
# BUG FIX: proper dnd handling with state tracking

STATE_DIR="$HOME/hypr-os-custom/state"
DND_FILE="$STATE_DIR/dnd_status"

case "${1:-}" in
    --toggle)
        swaync-client -t
        ;;
    --close)
        swaync-client -C
        ;;
    --open-panel)
        swaync-client -op
        ;;
    --dnd)
        STATE="${2:-}"
        if [ "$STATE" = "on" ] || [ "$STATE" = "true" ]; then
            swaync-client -dnd on
            echo "enabled" > "$DND_FILE"
            notify-send "DND" "Notifications silenced"
        elif [ "$STATE" = "off" ] || [ "$STATE" = "false" ]; then
            swaync-client -dnd off
            echo "disabled" > "$DND_FILE"
        else
            # Toggle DND
            CURRENT=$(cat "$DND_FILE" 2>/dev/null || echo "disabled")
            if [ "$CURRENT" = "enabled" ]; then
                swaync-client -dnd off
                echo "disabled" > "$DND_FILE"
            else
                swaync-client -dnd on
                echo "enabled" > "$DND_FILE"
                notify-send "DND" "Notifications silenced"
            fi
        fi
        ;;
    --count)
        swaync-client --count 2>/dev/null || echo 0
        ;;
    *)
        echo "Usage: $0 {--toggle|--close|--open-panel|--dnd [on|off]|--count}"
        exit 1
        ;;
esac

```

---

# FILE: `scripts/ocr.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# OCR: grim+slurp→tesseract→wl-copy
# BUG FIX: graceful abort on slurp cancel, validate OCR output, cleanup on signal

TEMP=$(mktemp -p /tmp ocr-XXXXXX.png)
trap 'rm -f "$TEMP"' EXIT

if ! grim -g "$(slurp 2>/dev/null)" "$TEMP" 2>/dev/null; then
    notify-send "OCR" "Cancelled" -i dialog-information
    exit 0
fi

TEXT=$(tesseract "$TEMP" stdout 2>/dev/null | sed '/^[[:space:]]*$/d' || true)

if [ -z "$TEXT" ]; then
    notify-send "OCR" "No text detected" -i dialog-warning
    exit 0
fi

echo "$TEXT" | wl-copy
notify-send "OCR Complete" "${TEXT:0:200}" -i accessory-text-editor
echo "$TEXT"

```

---

# FILE: `scripts/powermenu.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

CHOICE=$(printf "⏻ Shutdown\n Sleep\n Restart\n Hibernate\n Lock\n Logout\n" | rofi -dmenu -p "Power" -theme ~/.config/rofi/powermenu.rasi)

case "$CHOICE" in
    *Shutdown) systemctl poweroff ;;
    *Sleep) systemctl suspend ;;
    *Restart) systemctl reboot ;;
    *Hibernate) systemctl hibernate ;;
    *Lock) hyprlock ;;
    *Logout) hyprctl dispatch exit ;;
    *) exit 0 ;;
esac

```

---

# FILE: `scripts/record.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# RECORD: screen / app / live / stop
# BUG FIX: --app captures only the focused window geometry, not full screen
# BUG FIX: proper PID tracking for stop

RECORDINGS_DIR="$HOME/Videos/Recordings"
mkdir -p "$RECORDINGS_DIR"
STATE_FILE="$HOME/hypr-os-custom/state/recording"

stop_recording() {
    local pid
    pid=$(pgrep -x wf-recorder 2>/dev/null || true)
    if [ -n "$pid" ]; then
        kill -SIGINT "$pid" 2>/dev/null || true
        sleep 0.5
        notify-send "Recording" "Stopped" -i media-record
    fi
    rm -f "$STATE_FILE"
}

case "${1:-}" in
    --menu)
        CHOICE=$(printf "Full Screen\nFocused App\nLive Stream\nStop\n" | rofi -dmenu -p "Record" -theme ~/.config/rofi/search.rasi)
        case "$CHOICE" in
            "Full Screen") exec "$0" --screen ;;
            "Focused App") exec "$0" --app ;;
            "Live Stream") exec "$0" --live ;;
            Stop) exec "$0" --stop ;;
            *) exit 0 ;;
        esac
        ;;
    --app)
        # Capture only the focused window geometry
        GEO=$(hyprctl activewindow -j 2>/dev/null | python3 -c "
import json, sys
try:
    w = json.load(sys.stdin)
    x, y = w['at']
    ww, wh = w['size']
    print(f'{ww}x{wh}+{x}+{y}')
except: pass
" 2>/dev/null)
        if [ -z "$GEO" ]; then
            notify-send "Recording" "No active window found" -u critical
            exit 1
        fi
        FILENAME="recording_app_$(date '+%Y%m%d_%H%M%S').mp4"
        wf-recorder -g "$GEO" -f "$RECORDINGS_DIR/$FILENAME" &
        echo "$FILENAME" > "$STATE_FILE"
        notify-send "Recording" "App recording: $FILENAME"
        ;;
    --screen)
        FILENAME="recording_$(date '+%Y%m%d_%H%M%S').mp4"
        wf-recorder -f "$RECORDINGS_DIR/$FILENAME" &
        echo "$FILENAME" > "$STATE_FILE"
        notify-send "Recording" "Screen recording: $FILENAME"
        ;;
    --live)
        FILENAME="recording_live_$(date '+%Y%m%d_%H%M%S').mp4"
        # wf-recorder with mkv container for crash safety
        wf-recorder -c libx264 -p crf=18 -f "$RECORDINGS_DIR/${FILENAME%.mp4}.mkv" &
        echo "${FILENAME%.mp4}.mkv" > "$STATE_FILE"
        notify-send "Recording" "Live stream recording started"
        ;;
    --stop)
        stop_recording
        ;;
    *)
        echo "Usage: $0 {--menu|--screen|--app|--live|--stop}"
        exit 1
        ;;
esac

```

---

# FILE: `scripts/restore.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="$HOME/hypr-os-custom-backup"

if [ ! -d "$BACKUP_DIR" ]; then
    notify-send "Restore" "No backup directory found at $BACKUP_DIR" -u critical
    exit 1
fi

echo "Available backups:"
ls -1 "$BACKUP_DIR"

read -rp "Enter backup name to restore (or full path): " CHOICE

if [ -d "$BACKUP_DIR/$CHOICE" ]; then
    RESTORE_PATH="$BACKUP_DIR/$CHOICE"
elif [ -d "$CHOICE" ]; then
    RESTORE_PATH="$CHOICE"
else
    notify-send "Restore" "Backup not found" -u critical
    exit 1
fi

read -rp "Restore configs/ scripts/ daemons/ themes/ from $RESTORE_PATH? [y/N] " CONFIRM
if [ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ]; then
    echo "Cancelled."
    exit 0
fi

rsync -avh --progress "$RESTORE_PATH/" "$HOME/hypr-os-custom/"
notify-send "Restore" "Complete from $RESTORE_PATH"

```

---

# FILE: `scripts/screenshot.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

SCREENSHOTS_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SCREENSHOTS_DIR"
FILENAME="screenshot_$(date '+%Y%m%d_%H%M%S').png"
FILEPATH="$SCREENSHOTS_DIR/$FILENAME"

case "${1:-}" in
    --menu)
        CHOICE=$(printf "Fullscreen\nSelection\nWindow\n" | rofi -dmenu -p "Screenshot" -theme ~/.config/rofi/search.rasi)
        case "$CHOICE" in
            Fullscreen) grimblast copysave screen "$FILEPATH" ;;
            Selection) grimblast copysave area "$FILEPATH" ;;
            Window) grimblast copysave output "$FILEPATH" ;;
            *) exit 0 ;;
        esac
        ;;
    --crop)
        grimblast copysave area "$FILEPATH"
        ;;
    --window)
        grimblast copysave output "$FILEPATH"
        ;;
    --full)
        grimblast copysave screen "$FILEPATH"
        ;;
    *)
        grimblast copysave area "$FILEPATH"
        ;;
esac

if [ -f "$FILEPATH" ]; then
    cliphist store <"$FILEPATH" 2>/dev/null || true
    notify-send "Screenshot" "Saved: $FILENAME" -i "$FILEPATH"
    echo "$FILEPATH"
fi

```

---

# FILE: `scripts/setup/ags.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# Check if AGS is installed
if ! command -v ags &>/dev/null; then
    echo "AGS not found. Please install: yay -S ags"
    exit 1
fi

echo "AGS found at $(command -v ags)"

# Link config (already done by symlinks.sh, but ensure ags can find it)
if [ ! -L "$HOME/.config/ags" ]; then
    ln -sf "$HOME/hypr-os-custom/configs/ags" "$HOME/.config/ags"
    echo "Linked AGS config"
fi

# Verify config is valid
if [ -f "$HOME/.config/ags/config.js" ]; then
    echo "AGS config found: $HOME/.config/ags/config.js"
    node --check "$HOME/.config/ags/config.js" 2>/dev/null && echo "Config syntax OK" || echo "Config has syntax issues (may still work in AGS)"
fi

echo "AGS setup complete."

```

---

# FILE: `scripts/setup/fonts.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"

echo "Installing Mona Sans..."
MONA_URL="https://github.com/github/mona-sans/releases/latest/download/MonaSans.zip"
TMP_DIR=$(mktemp -d)
curl -L "$MONA_URL" -o "$TMP_DIR/mona.zip" 2>/dev/null
unzip -qo "$TMP_DIR/mona.zip" -d "$TMP_DIR/mona" 2>/dev/null
cp "$TMP_DIR/mona/"*.ttf "$FONT_DIR/" 2>/dev/null || true

echo "Installing JetBrains Mono Nerd..."
JB_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
curl -L "$JB_URL" -o "$TMP_DIR/jetbrains.zip" 2>/dev/null
unzip -qo "$TMP_DIR/jetbrains.zip" -d "$TMP_DIR/jetbrains" 2>/dev/null
cp "$TMP_DIR/jetbrains/"*.ttf "$FONT_DIR/" 2>/dev/null || true

rm -rf "$TMP_DIR"

fc-cache -f "$FONT_DIR"
echo "Fonts installed. Run: fc-cache -fv"

```

---

# FILE: `scripts/setup/grub/install.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# GRUB theme + boot configuration
# Custom boot theme for the OS

GRUB_THEME_DIR="/boot/grub/themes/hypr-os"
ASSETS_DIR="$HOME/hypr-os-custom/assets/grub"

mkdir -p "$GRUB_THEME_DIR"
mkdir -p "$ASSETS_DIR"

if [ "$(ls -A "$ASSETS_DIR" 2>/dev/null)" ]; then
    cp -r "$ASSETS_DIR"/* "$GRUB_THEME_DIR/"
    echo "Copied grub assets"
else
    echo "[WARN] Asset dir not found: $ASSETS_DIR — skipping custom assets, using defaults"
fi

# Write theme.txt if not present
if [ ! -f "$GRUB_THEME_DIR/theme.txt" ]; then
    cat >"$GRUB_THEME_DIR/theme.txt" <<'GTHEME'
# hypr-os GRUB theme
title-text: "hypr-os"
title-color: "#89b4fa"
title-font: "JetBrains Mono Nerd 18"
desktop-color: "#1e1e2e"
terminal-font: "JetBrains Mono Nerd 12"

+ boot_menu {
    left = 25%
    top = 30%
    width = 50%
    height = 40%
    item_color = "#cdd6f4"
    selected_item_color = "#89b4fa"
    item_height = 36
    item_padding = 8
    item_spacing = 4
    icon_width = 32
    icon_height = 32
    item_icon_space = 12
}

+ progress_bar {
    id = "__timeout__"
    left = 25%
    top = 75%
    width = 50%
    height = 4
    bar_color = "#89b4fa"
    bg_color = "#313244"
}
GTHEME
    echo "Created default GRUB theme"
fi

# Update /etc/default/grub
GRUB_DEFAULTS="/etc/default/grub"

sudo sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash loglevel=3 rd.systemd.show_status=auto rd.udev.log_level=3"/' "$GRUB_DEFAULTS" 2>/dev/null || true

if grep -q "^GRUB_THEME=" "$GRUB_DEFAULTS" 2>/dev/null; then
    sudo sed -i "s|GRUB_THEME=.*|GRUB_THEME=\"$GRUB_THEME_DIR/theme.txt\"|" "$GRUB_DEFAULTS"
else
    echo "GRUB_THEME=\"$GRUB_THEME_DIR/theme.txt\"" | sudo tee -a "$GRUB_DEFAULTS"
fi

# Add plymouth if not present
if ! grep -q "GRUB_CMDLINE_LINUX_DEFAULT.*splash" "$GRUB_DEFAULTS" 2>/dev/null; then
    sudo sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="/GRUB_CMDLINE_LINUX_DEFAULT="splash /' "$GRUB_DEFAULTS"
fi

# Plymouth theme
if command -v plymouth-set-default-theme &>/dev/null; then
    sudo plymouth-set-default-theme bgrt 2>/dev/null || true
fi

sudo grub-mkconfig -o /boot/grub/grub.cfg
echo "GRUB theme installed and configured"

```

---

# FILE: `scripts/setup/hypr.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Installing Hyprland plugins..."

# hyprgrass - touchpad gestures
if [ ! -f "/usr/lib/libhyprgrass.so" ]; then
    echo "hyprgrass not found. Install via: yay -S hyprgrass"
fi

# hyprexpo - workspace overview
if [ ! -f "/usr/lib/libhyprexpo.so" ]; then
    echo "hyprexpo not found. Install via: yay -S hyprexpo"
fi

# Auto-load plugins in hyprland.conf if not present
HYPR_CONF="$HOME/.config/hypr/hyprland.conf"
if [ -f "$HYPR_CONF" ]; then
    grep -q "hyprgrass" "$HYPR_CONF" 2>/dev/null || echo "exec-once = hyprctl plugin load /usr/lib/libhyprgrass.so" >>"$HYPR_CONF"
    grep -q "hyprexpo" "$HYPR_CONF" 2>/dev/null || echo "exec-once = hyprctl plugin load /usr/lib/libhyprexpo.so" >>"$HYPR_CONF"
fi

echo "Hyprland plugin setup complete."

```

---

# FILE: `scripts/setup/permissions.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"

echo "Setting permissions..."

# All scripts executable
find "$HYPR_OS_DIR/scripts" -type f -name '*.sh' -exec chmod +x {} \;
echo "  scripts/*.sh -> +x"

find "$HYPR_OS_DIR/scripts" -type f -name '*.py' -exec chmod +x {} \;
echo "  scripts/*.py -> +x"

find "$HYPR_OS_DIR/daemons" -type f -name '*.py' -exec chmod +x {} \;
echo "  daemons/*.py -> +x"

# Fix ownership
chown -R "$(whoami):$(whoami)" "$HYPR_OS_DIR"
echo "  ownership -> $(whoami)"

echo "Permissions set."

```

---

# FILE: `scripts/setup/phone/pair.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# PHONE: GSConnect / KDE Connect integration
# BUG FIX: proper dbus activation, firewalld exception, bi-directional sharing

echo "╔═══════════════════════════════════════════════╗"
echo "║   Phone Integration — GSConnect / KDE Connect ║"
echo "╚═══════════════════════════════════════════════╝"
echo ""

install_gsconnect() {
    if command -v yay &>/dev/null; then
        yay -S --noconfirm gsconnect 2>/dev/null || true
    fi

    # Ensure DBus service is available
    if [ -f "/usr/share/dbus-1/services/org.gnome.Shell.Extensions.GSConnect.service" ]; then
        echo "GSConnect DBus service found"
    else
        echo "WARNING: GSConnect DBus service not found"
    fi

    # Firewall exception for KDE Connect
    if command -v firewall-cmd &>/dev/null; then
        sudo firewall-cmd --zone=public --add-service=kdeconnect --permanent 2>/dev/null || true
        sudo firewall-cmd --reload 2>/dev/null || true
    fi
}

case "${1:-}" in
    --install)
        install_gsconnect
        ;;
    --start)
        # Start GSConnect via dbus activation
        dbus-send --session --dest=org.freedesktop.DBus \
            --type=method_call --print-reply \
            /org/freedesktop/DBus org.freedesktop.DBus.StartServiceByName \
            string:org.gnome.Shell.Extensions.GSConnect uint32:0 2>/dev/null || \
        gsconnect & 2>/dev/null || true
        notify-send "Phone" "GSConnect started — pair from your phone"
        ;;
    --share)
        FILE="${2:-}"
        if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
            # Pick a file via rofi
            FILE=$(find ~/ -maxdepth 3 -type f 2>/dev/null | head -50 | rofi -dmenu -p "Share file" -theme ~/.config/rofi/search.rasi)
        fi
        if [ -n "$FILE" ] && [ -f "$FILE" ]; then
            # Try GSConnect share
            dbus-send --session --dest=org.gnome.Shell.Extensions.GSConnect \
                --type=method_call \
                /org/gnome/Shell/Extensions/GSConnect \
                org.gnome.Shell.Extensions.GSConnect.ShareFile \
                string:"$FILE" 2>/dev/null || \
            # Fallback: warpinator
            warpinator-send "$FILE" 2>/dev/null || \
            notify-send "Share" "No sharing service available. Install GSConnect or warpinator."
        fi
        ;;
    --pair)
        echo "Pairing instructions:"
        echo "1. Install 'KDE Connect' app on your Android phone"
        echo "2. Ensure both devices are on the same WiFi network"
        echo "3. Run: $0 --start"
        echo "4. Open KDE Connect on phone, tap your computer"
        echo "5. Accept pairing request on both devices"
        echo ""
        echo "After pairing, you can:"
        echo "  - Share clipboard (edit-paste sync)"
        echo "  - Send/receive files"
        echo "  - View phone notifications"
        echo "  - Control media playback"
        echo "  - Use phone as remote touchpad"
        ;;
    *)
        echo "Usage: $0 {--install|--start|--share [FILE]|--pair}"
        echo ""
        echo "Current status:"
        if command -v gsconnect &>/dev/null; then
            echo "  GSConnect: installed"
        else
            echo "  GSConnect: not installed (install with --install)"
        fi
        if command -v warpinator &>/dev/null; then
            echo "  Warpinator: installed"
        else
            echo "  Warpinator: not installed"
        fi
        ;;
esac

```

---

# FILE: `scripts/setup/sddm/install.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# SDDM login theme + autologin setup
# Custom login screen with Sugar Candy theme

THEME_DIR="/usr/share/sddm/themes/sugar-candy"
ASSETS_DIR="$HOME/hypr-os-custom/assets/login"
mkdir -p "$ASSETS_DIR"

# Install theme if missing
if [ ! -d "$THEME_DIR" ]; then
    echo "Installing SDDM Sugar Candy theme..."
    if command -v yay &>/dev/null; then
        yay -S --noconfirm sddm-sugar-candy-git
    elif command -v pacman &>/dev/null; then
        echo "Please install: yay -S sddm-sugar-candy-git"
        echo "Then re-run this script."
        exit 1
    fi
fi

if [ "$(ls -A "$ASSETS_DIR" 2>/dev/null)" ]; then
    cp -r "$ASSETS_DIR"/* "$THEME_DIR/" 2>/dev/null || true
else
    echo "[WARN] Asset dir not found: $ASSETS_DIR — skipping custom assets, using defaults"
fi

# Write sddm.conf
sudo tee /etc/sddm.conf >/dev/null <<'EOF'
[Autologin]
Session=hyprland.desktop
User=

[Theme]
Current=sugar-candy
CursorTheme=Bibata-Modern-Ice
Font=Mona Sans,11
Background=

[General]
HaltCommand=/usr/bin/systemctl poweroff
RebootCommand=/usr/bin/systemctl reboot

[Users]
DefaultSession=hyprland.desktop
HideUsers=
MaximumUid=65000
MinimumUid=1000
RememberLastSession=true
RememberLastUser=true

[Wayland]
EnableHiDPI=true
SessionDir=/usr/share/wayland-sessions
EOF

# Enable SDDM
sudo systemctl enable sddm 2>/dev/null || true

echo ""
echo "SDDM Sugar Candy theme installed."
echo "Edit /etc/sddm.conf to set your user for autologin."
echo "To preview: sudo sddm-greeter --test-mode --theme $THEME_DIR"

```

---

# FILE: `scripts/setup/services.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Enabling systemd user services..."

SYSTEMD_USER_DIR="$HOME/.config/systemd/user"
mkdir -p "$SYSTEMD_USER_DIR"

# Copy daemon service files
cp "$HOME/hypr-os-custom/daemons/"*.service "$SYSTEMD_USER_DIR/" 2>/dev/null || true
cp "$HOME/hypr-os-custom/daemons/"*.timer "$SYSTEMD_USER_DIR/" 2>/dev/null || true

systemctl --user daemon-reload

# Enable services
for unit in logic.service brightness.service; do
    if [ -f "$SYSTEMD_USER_DIR/$unit" ]; then
        systemctl --user enable "$unit" 2>/dev/null || true
        systemctl --user start "$unit" 2>/dev/null || true
        echo "Enabled: $unit"
    fi
done

# Enable timers
for timer in cleanup.timer update.timer; do
    if [ -f "$SYSTEMD_USER_DIR/$timer" ]; then
        systemctl --user enable --now "$timer" 2>/dev/null || true
        echo "Enabled: $timer"
    fi
done

echo "Services enabled."

```

---

# FILE: `scripts/setup/symlinks.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"
CONFIG_TARGET="$HOME/.config"

# Create symlinks for all config directories
for dir in "$HYPR_OS_DIR/configs/"*/; do
    name=$(basename "$dir")
    target="$CONFIG_TARGET/$name"

    # Backup existing
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        mv "$target" "$target.bak.$(date '+%Y%m%d_%H%M%S')"
        echo "Backed up $target"
    fi

    # Remove existing symlink
    [ -L "$target" ] && rm "$target"

    ln -sf "$dir" "$target"
    echo "Linked: $dir -> $target"
done

# Script symlinks
mkdir -p "$HOME/.local/bin"
for script in "$HYPR_OS_DIR/scripts/"*.sh; do
    name=$(basename "$script")
    ln -sf "$script" "$HOME/.local/bin/hypr-$name"
    echo "Linked: $script -> ~/.local/bin/hypr-$name"
done

echo "All symlinks created."

```

---

# FILE: `scripts/setup/themes.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Applying initial dark theme..."
"$HOME/hypr-os-custom/scripts/themes.sh" --apply dark

if command -v gsettings &>/dev/null; then
    gsettings set org.gnome.desktop.interface gtk-theme "catppuccin-mocha-mauve" 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-theme "Bibata-Modern-Ice" 2>/dev/null || true
    gsettings set org.gnome.desktop.interface font-name "Mona Sans 11" 2>/dev/null || true
fi

echo "Dark theme applied."

```

---

# FILE: `scripts/share.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

SHARE_DIR="/tmp/hypr-os-share"
mkdir -p "$SHARE_DIR"

usage() {
    echo "Usage: $0 {--file PATH|--dir PATH|--qr|--local-server}"
    exit 1
}

local_server() {
    local file="$1"
    local ip
    ip=$(ip route get 1 | awk '{print $7; exit}')
    cp "$file" "$SHARE_DIR/"
    notify-send "Sharing" "http://$ip:8080/$(basename "$file")"
    python3 -m http.server 8080 --directory "$SHARE_DIR"
}

qr_send() {
    local file="$1"
    local ip
    ip=$(ip route get 1 | awk '{print $7; exit}')
    qrencode -t utf8 "http://$ip:8080/$(basename "$file")"
    python3 -m http.server 8080 --directory "$(dirname "$file")"
}

case "${1:-}" in
    --file)
        if command -v warpinator &>/dev/null; then
            warpinator-send "${2:-}" &
        else
            local_server "${2:-}"
        fi
        ;;
    --dir)
        local_server "${2:-.}"
        ;;
    --qr)
        qr_send "${2:-}"
        ;;
    --local-server)
        local_server "${2:-$HOME/hypr-os-custom}"
        ;;
    *)
        usage
        ;;
esac

```

---

# FILE: `scripts/sounds.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

# SOUNDS: play system sounds for events using swww/pipewire
# Uses pw-play (pipewire) if available, falls back to aplay

SOUNDS_DIR="$HOME/hypr-os-custom/assets/sounds"
mkdir -p "$SOUNDS_DIR"

play_sound() {
    local name="$1"
    local file="$SOUNDS_DIR/${name}.wav"

    if [ ! -f "$file" ]; then
        # Generate a basic sound if no asset exists
        case "$name" in
            screenshot) paplay /usr/share/sounds/freedesktop/stereo/camera-shutter.oga 2>/dev/null || true ;;
            notification) paplay /usr/share/sounds/freedesktop/stereo/message.oga 2>/dev/null || true ;;
            error) paplay /usr/share/sounds/freedesktop/stereo/dialog-error.oga 2>/dev/null || true ;;
            startup) paplay /usr/share/sounds/freedesktop/stereo/desktop-login.oga 2>/dev/null || true ;;
            shutdown) paplay /usr/share/sounds/freedesktop/stereo/desktop-logout.oga 2>/dev/null || true ;;
            volume) paplay /usr/share/sounds/freedesktop/stereo/audio-volume-change.oga 2>/dev/null || true ;;
            *) return ;;
        esac
        return
    fi

    if command -v pw-play &>/dev/null; then
        pw-play "$file"
    elif command -v aplay &>/dev/null; then
        aplay "$file"
    fi
}

case "${1:-}" in
    --play)
        play_sound "${2:-notification}"
        ;;
    --list)
        echo "Available sounds:"
        ls "$SOUNDS_DIR"/*.wav 2>/dev/null | xargs -n1 basename || echo "  (no custom sounds installed)"
        echo "Built-in: screenshot, notification, error, startup, shutdown, volume"
        ;;
    --install)
        # Install freedesktop sounds if available
        if [ -d "/usr/share/sounds/freedesktop" ]; then
            cp /usr/share/sounds/freedesktop/stereo/*.oga "$SOUNDS_DIR/" 2>/dev/null || true
            echo "Installed freedesktop sounds"
        else
            echo "freedesktop sounds not found. Install libcanberra."
        fi
        ;;
    *)
        echo "Usage: $0 {--play NAME|--list|--install}"
        exit 1
        ;;
esac

```

---

# FILE: `scripts/startup.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/hypr-os-custom/logs/shell.log"
mkdir -p "$(dirname "$LOG")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >>"$LOG"
}

log "=== startup ==="
log "Starting swww..."
swww init 2>>"$LOG" || true
sleep 0.5

# restore wallpaper
if [ -f "$HOME/hypr-os-custom/state/last_wallpaper" ]; then
    WP=$(cat "$HOME/hypr-os-custom/state/last_wallpaper")
    [ -f "$WP" ] && swww img "$WP" --transition-type wipe 2>>"$LOG" || true
fi

log "Starting AGS..."
ags 2>>"$LOG" &
sleep 1

log "Starting swaync..."
swaync 2>>"$LOG" &
sleep 0.5

log "Starting hypridle..."
hypridle 2>>"$LOG" &
sleep 0.5

log "Starting daemons..."
for daemon in logic.py mode_daemon.py clipboard_daemon.py activity_indicator.py auto_brightness.py; do
    python3 "$HOME/hypr-os-custom/daemons/$daemon" 2>>"$LOG" &
    log "  started $daemon"
done

log "=== startup complete ==="

```

---

# FILE: `scripts/themes.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

THEMES_DIR="$HOME/hypr-os-custom/themes"
STATE_DIR="$HOME/hypr-os-custom/state"
CURRENT_THEME_FILE="$STATE_DIR/current_theme"
HYPR_CONF_DIR="$HOME/.config/hypr"
KITTY_CONF_DIR="$HOME/.config/kitty"

apply_theme() {
    local theme="$1"
    local theme_dir="$THEMES_DIR/$theme"

    if [ ! -d "$theme_dir" ]; then
        notify-send "Theme" "Theme '$theme' not found in $THEMES_DIR" -u critical
        exit 1
    fi

    # Hyprland colors
    if [ -f "$theme_dir/colors.conf" ]; then
        cp "$theme_dir/colors.conf" "$HYPR_CONF_DIR/colors.conf"
    fi

    # Theme settings
    if [ -f "$theme_dir/theme.conf" ]; then
        source "$theme_dir/theme.conf"
        if [ -n "${wallpaper:-}" ]; then
            "$HOME/hypr-os-custom/scripts/wallpaper.sh" --set "$wallpaper"
        fi
        if [ -n "${kitty_theme:-}" ]; then
            echo "include themes/$kitty_theme.conf" >"$KITTY_CONF_DIR/current-theme.conf"
        fi
    fi

    echo "$theme" >"$CURRENT_THEME_FILE"
    hyprctl reload 2>/dev/null || true
    notify-send "Theme" "Applied: $theme"
}

case "${1:-}" in
    --apply)
        apply_theme "${2:-}"
        ;;
    --lock-theme-cycle)
        # rotates through dynamic themes on each lock
        HOUR=$(date '+%H')
        if [ "$HOUR" -ge 5 ] && [ "$HOUR" -lt 8 ]; then
            apply_theme "dynamic/dawn"
        elif [ "$HOUR" -ge 8 ] && [ "$HOUR" -lt 17 ]; then
            apply_theme "dynamic/day"
        elif [ "$HOUR" -ge 17 ] && [ "$HOUR" -lt 20 ]; then
            apply_theme "dynamic/dusk"
        else
            apply_theme "dynamic/night"
        fi
        ;;
    --list)
        echo "Available themes:"
        for d in "$THEMES_DIR"/*/; do
            basename "$d"
        done
        ;;
    *)
        apply_theme "dark"
        ;;
esac

```

---

# FILE: `scripts/update.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/hypr-os-custom/logs/update.log"
mkdir -p "$(dirname "$LOG")"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Checking updates..." >>"$LOG"

if sudo pacman -Sy 2>>"$LOG"; then
    UPDATES=$(checkupdates 2>/dev/null | wc -l || echo 0)
    notify-send "Update Check" "$UPDATES package(s) available" -i software-update-available
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $UPDATES available" >>"$LOG"
else
    notify-send "Update Check" "Failed to sync repositories" -u critical
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] FAILED" >>"$LOG"
fi

```

---

# FILE: `scripts/wallpaper.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="$HOME/hypr-os-custom/state/last_wallpaper"
WALLPAPER_DIR="$HOME/hypr-os-custom/cache/wallpapers"

set_wallpaper() {
    local img="$1"
    if [ ! -f "$img" ]; then
        notify-send "Wallpaper" "File not found: $img" -u critical
        exit 1
    fi
    swww img "$img" --transition-type wipe --transition-duration 2
    echo "$img" >"$STATE_FILE"
    notify-send "Wallpaper" "Set: $(basename "$img")"
}

case "${1:-}" in
    --set)
        set_wallpaper "${2:-}"
        ;;
    --random)
        mkdir -p "$WALLPAPER_DIR"
        if [ -d "$WALLPAPER_DIR" ]; then
            IMG=$(find "$WALLPAPER_DIR" -type f \( -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' \) 2>/dev/null | shuf -n1)
            [ -n "$IMG" ] && set_wallpaper "$IMG" || notify-send "Wallpaper" "No images in $WALLPAPER_DIR"
        fi
        ;;
    --cycle)
        if [ -f "$STATE_FILE" ]; then
            LAST=$(cat "$STATE_FILE")
            IMG=$(find "$(dirname "$LAST")" -type f \( -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' \) 2>/dev/null | grep -A1 "$(basename "$LAST")" | tail -1)
            [ -n "$IMG" ] && [ "$IMG" != "$LAST" ] && set_wallpaper "$IMG" || set_wallpaper "$LAST"
        fi
        ;;
    --dynamic)
        # picks wallpaper based on time of day
        HOUR=$(date '+%H')
        if [ "$HOUR" -ge 5 ] && [ "$HOUR" -lt 8 ]; then
            THEME="dawn"
        elif [ "$HOUR" -ge 8 ] && [ "$HOUR" -lt 17 ]; then
            THEME="day"
        elif [ "$HOUR" -ge 17 ] && [ "$HOUR" -lt 20 ]; then
            THEME="dusk"
        else
            THEME="night"
        fi
        WP="$WALLPAPER_DIR/$THEME.png"
        [ -f "$WP" ] && set_wallpaper "$WP" || notify-send "Wallpaper" "No dynamic wallpaper for $THEME"
        ;;
    *)
        echo "Usage: $0 {--set FILE|--random|--cycle|--dynamic}"
        exit 1
        ;;
esac

```

---

# FILE: `setup.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"
LOG_FILE="$HYPR_OS_DIR/logs/setup.log"
mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

log "=== hypr-os-custom Update ==="

# Symlinks (re-run)
log "Updating symlinks..."
bash "$HYPR_OS_DIR/scripts/setup/symlinks.sh" 2>>"$LOG_FILE"

# Services (re-enable in case of changes)
log "Updating services..."
bash "$HYPR_OS_DIR/scripts/setup/services.sh" 2>>"$LOG_FILE"

# Permissions
log "Setting permissions..."
bash "$HYPR_OS_DIR/scripts/setup/permissions.sh" 2>>"$LOG_FILE"

# Reload config
hyprctl reload 2>/dev/null || true
ags -r 2>/dev/null || true

log "=== Update complete ==="

```

---

# FILE: `state/activity.json`

```json
{}

```

---

# FILE: `state/current_mode`

```text
default

```

---

# FILE: `state/current_theme`

```text
dark

```

---

# FILE: `state/fan_speed`

```text
0

```

---

# FILE: `state/fan_status`

```text
disabled

```

---

# FILE: `state/last_workspace`

```text
1

```

---

# FILE: `themes/dark/colors.conf`

```ini
# hypr-os custom — Dark theme colors
# Catppuccin Mocha palette

general {
    col.active_border = rgb(cba6f7)
    col.inactive_border = rgb(313244)
    col.group_border_active = rgb(89b4fa)
    col.group_border_inactive = rgb(45475a)
}

decoration {
    col.shadow = rgba(1e1e2e, 0.75)
}

group {
    col.border_active = rgb(89b4fa)
    col.border_inactive = rgb(45475a)
    groupbar {
        col.active = rgb(89b4fa)
        col.inactive = rgb(313244)
        col.locked_active = rgb(f38ba8)
        col.locked_inactive = rgb(45475a)
        text_color = rgb(cdd6f4)
    }
}

```

---

# FILE: `themes/dark/theme.conf`

```ini
# Dark theme settings
wallpaper="$HOME/hypr-os-custom/cache/wallpapers/dark.png"
gtk_theme="catppuccin-mocha-mauve"
icon_theme="Papirus-Dark"
cursor_theme="Bibata-Modern-Ice"
cursor_size=24
kitty_theme="dark"

```

---

# FILE: `themes/dynamic/dawn/colors.conf`

```ini
# Dawn theme (05:00-08:00) — Warm colors
general {
    col.active_border = rgb(fab387)
    col.inactive_border = rgb(45475a)
}

```

---

# FILE: `themes/dynamic/dawn/theme.conf`

```ini
wallpaper="/home/jay/hypr-os-custom/cache/wallpapers/dawn.png"
gtk_theme="catppuccin-mocha-mauve"
icon_theme="Papirus-Dark"
cursor_theme="Bibata-Modern-Ice"
cursor_size=24
kitty_theme="dark"

```

---

# FILE: `themes/dynamic/day/colors.conf`

```ini
# Day theme (08:00-17:00) — Neutral bright
general {
    col.active_border = rgb(89b4fa)
    col.inactive_border = rgb(585b70)
}

```

---

# FILE: `themes/dynamic/day/theme.conf`

```ini
wallpaper="/home/jay/hypr-os-custom/cache/wallpapers/day.png"
gtk_theme="catppuccin-mocha-mauve"
icon_theme="Papirus-Dark"
cursor_theme="Bibata-Modern-Ice"
cursor_size=24
kitty_theme="dark"

```

---

# FILE: `themes/dynamic/dusk/colors.conf`

```ini
# Dusk theme (17:00-20:00) — Orange warm
general {
    col.active_border = rgb(f9e2af)
    col.inactive_border = rgb(45475a)
}

```

---

# FILE: `themes/dynamic/dusk/theme.conf`

```ini
wallpaper="/home/jay/hypr-os-custom/cache/wallpapers/dusk.png"
gtk_theme="catppuccin-mocha-mauve"
icon_theme="Papirus-Dark"
cursor_theme="Bibata-Modern-Ice"
cursor_size=24
kitty_theme="dark"

```

---

# FILE: `themes/dynamic/night/colors.conf`

```ini
# Night theme (20:00-05:00) — Deep dark
general {
    col.active_border = rgb(cba6f7)
    col.inactive_border = rgb(1e1e2e)
}

```

---

# FILE: `themes/dynamic/night/theme.conf`

```ini
wallpaper="/home/jay/hypr-os-custom/cache/wallpapers/night.png"
gtk_theme="catppuccin-mocha-mauve"
icon_theme="Papirus-Dark"
cursor_theme="Bibata-Modern-Ice"
cursor_size=24
kitty_theme="dark"

```

---

# FILE: `themes/light/colors.conf`

```ini
# hypr-os custom — Light theme colors
# Catppuccin Latte palette

general {
    col.active_border = rgb(1e66f5)
    col.inactive_border = rgb(ccd0da)
    col.group_border_active = rgb(1e66f5)
    col.group_border_inactive = rgb(acb0be)
}

decoration {
    col.shadow = rgba(ccd0da, 0.5)
}

group {
    col.border_active = rgb(1e66f5)
    col.border_inactive = rgb(acb0be)
    groupbar {
        col.active = rgb(1e66f5)
        col.inactive = rgb(ccd0da)
        col.locked_active = rgb(d20f39)
        col.locked_inactive = rgb(acb0be)
        text_color = rgb(4c4f69)
    }
}

```

---

# FILE: `themes/light/theme.conf`

```ini
# Light theme settings
wallpaper="$HOME/hypr-os-custom/cache/wallpapers/light.png"
gtk_theme="catppuccin-latte-mauve"
icon_theme="Papirus-Light"
cursor_theme="Bibata-Modern-Ice"
cursor_size=24
kitty_theme="light"

```

---

# FILE: `uninstall.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"
BACKUP_DIR="$HOME/hypr-os-custom-backup/backup_$(date '+%Y%m%d_%H%M%S')"

echo "=== hypr-os-custom Uninstall ==="
echo "This will remove symlinks and disable services."
echo "Your existing configs (backed up by symlinks.sh during install) are preserved."
read -rp "Continue? [y/N] " CONFIRM
[ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ] && echo "Cancelled." && exit 0

# Backup current state
mkdir -p "$BACKUP_DIR"
cp -r "$HYPR_OS_DIR/configs" "$BACKUP_DIR/" 2>/dev/null || true
cp -r "$HYPR_OS_DIR/scripts" "$BACKUP_DIR/" 2>/dev/null || true

# Remove symlinks
echo "Removing symlinks..."
for dir in "$HYPR_OS_DIR/configs/"*/; do
    name=$(basename "$dir")
    target="$HOME/.config/$name"
    if [ -L "$target" ]; then
        rm "$target"
        echo "  Removed: $target"
        # Restore backup if exists
        bak=$(ls -1 "$HOME/.config/$name.bak."* 2>/dev/null | head -1 || true)
        if [ -n "$bak" ]; then
            mv "$bak" "$target"
            echo "  Restored: $target from backup"
        fi
    fi
done

# Remove script symlinks
echo "Removing script symlinks..."
for f in "$HOME/.local/bin/hypr-"*; do
    [ -L "$f" ] && rm "$f" && echo "  Removed: $f"
done

# Disable services
echo "Disabling services..."
for unit in logic.service brightness.service cleanup.timer update.timer; do
    if systemctl --user is-enabled "$unit" &>/dev/null; then
        systemctl --user disable --now "$unit" 2>/dev/null || true
        echo "  Disabled: $unit"
    fi
done

# Kill daemons
echo "Stopping daemons..."
for proc in logic.py mode_daemon.py clipboard_daemon.py activity_indicator.py auto_brightness.py; do
    pkill -f "$proc" 2>/dev/null || true
done

echo ""
echo "=== Uninstall complete ==="
echo "Configs backed up to: $BACKUP_DIR"
echo "You may remove $HYPR_OS_DIR manually."

```

---

