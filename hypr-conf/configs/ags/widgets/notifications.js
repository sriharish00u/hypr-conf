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
