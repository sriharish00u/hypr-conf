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
