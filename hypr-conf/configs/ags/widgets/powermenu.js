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
