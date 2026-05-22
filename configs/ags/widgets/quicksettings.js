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
