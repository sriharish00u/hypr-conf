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
