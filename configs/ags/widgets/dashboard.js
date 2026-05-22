const { Widget, App } = ags;
const { Box, Button, Label, ProgressBar, Window, Scrollable } = Widget;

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
                Label({ label: 'Loading...' }),
              ],
            }),
            Box({ hexpand: true }),
            Box({
              vertical: true, spacing: 4,
              children: [
                Label({ label: 'CPU' }),
                ProgressBar({ className: 'progress-bar', value: 0.3 }),
              ],
            }),
            Box({
              vertical: true, spacing: 4,
              children: [
                Label({ label: 'RAM' }),
                ProgressBar({ className: 'progress-bar', value: 0.5 }),
              ],
            }),
            Box({
              vertical: true, spacing: 4,
              children: [
                Label({ label: 'Disk' }),
                ProgressBar({ className: 'progress-bar', value: 0.6 }),
              ],
            }),
          ],
        }),

        Box({
          spacing: 12,
          children: [
            Box({ vertical: true, spacing: 2, hexpand: true, children: [Label({ label: 'Temp: 45°C' }), Label({ label: 'Fan: 2200 RPM' })] }),
            Box({ vertical: true, spacing: 2, hexpand: true, children: [Label({ label: 'Network: WiFi' }), Label({ label: 'Battery: 85% (Good)' })] }),
          ],
        }),

        Box({
          vertical: true, spacing: 6,
          children: [
            Label({ label: 'Clipboard Preview', className: 'section-subtitle' }),
            Label({ label: 'Last 5 items...' }),
          ],
        }),

        Box({
          vertical: true, spacing: 6,
          children: [
            Label({ label: 'Now Playing', className: 'section-subtitle' }),
            Label({ label: 'No media playing' }),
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
            Label({ label: '0 packages available' }),
          ],
        }),

        Box({
          vertical: true, spacing: 4,
          children: [
            Label({ label: 'Calendar', className: 'section-subtitle' }),
            Label({ label: Utils.exec('cal'), 'font-family': 'JetBrains Mono Nerd' }),
          ],
        }),
      ],
    }),
  }),
});
