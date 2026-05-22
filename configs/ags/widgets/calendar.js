const { Widget, App } = ags;
const { Box, Button, Label, Window, Scrollable } = Widget;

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
        label: Utils.exec('date "+%H:%M:%S"'),
      }),
      Label({
        className: 'calendar-ms',
        label: Utils.exec('date "+%3N"'),
      }),
      Label({
        className: 'calendar-date',
        label: Utils.exec('date "+%A, %B %d %Y"'),
      }),
      Box({
        className: 'calendar-grid',
        children: [
          Label({ label: Utils.exec('cal') }),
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
