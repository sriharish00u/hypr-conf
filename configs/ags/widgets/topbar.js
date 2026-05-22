const { Widget, Utils } = ags;
const { Box, Button, Label, CenterBox, EventBox } = Widget;

import WorkspacePill from './workspace.js';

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
          label: Utils.exec('date "+%a %b %d  %H:%M"'),
        }),
      }),
      endWidget: Box({
        spacing: 8,
        children: [
          Label({ className: 'network-icon', label: '' }),
          Label({ className: 'battery-icon', label: '' }),
          Label({ className: 'audio-icon', label: '' }),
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
