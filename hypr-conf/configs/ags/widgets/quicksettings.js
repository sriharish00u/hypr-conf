const { Widget, App } = ags;
const { Box, Button, Label, Slider, Window, ToggleButton } = Widget;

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
          ToggleButton({ label: ' WiFi', className: 'toggle' }),
          ToggleButton({ label: ' BT', className: 'toggle' }),
          ToggleButton({ label: ' VPN', className: 'toggle' }),
        ],
      }),

      Box({
        vertical: true,
        spacing: 4,
        children: [
          Label({ label: 'Volume', xalign: 0 }),
          Slider({ className: 'progress-bar', min: 0, max: 100, value: 70 }),
        ],
      }),

      Box({
        vertical: true,
        spacing: 4,
        children: [
          Label({ label: 'Brightness', xalign: 0 }),
          Slider({ className: 'progress-bar', min: 0, max: 100, value: 80 }),
        ],
      }),

      Box({
        spacing: 6,
        children: [
          Button({ label: 'Study', onClicked: () => Utils.exec('modes.sh study') }),
          Button({ label: 'Coding', onClicked: () => Utils.exec('modes.sh coding') }),
          Button({ label: 'Gaming', onClicked: () => Utils.exec('modes.sh gaming') }),
          Button({ label: 'Battery', onClicked: () => Utils.exec('modes.sh battery') }),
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
