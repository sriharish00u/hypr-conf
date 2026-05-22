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
