const { Widget, App } = ags;
const { Box, Label, Window } = Widget;

export default () => Window({
  name: 'recording',
  className: 'recording-indicator',
  anchor: ['top', 'right'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [4, 8, 0, 0],
  child: Box({
    spacing: 6,
    children: [
      Box({ className: 'green-dot' }),
      Label({ label: 'Recording' }),
      Label({ label: '', tooltipText: 'Mic active' }),
      Label({ label: '', tooltipText: 'Cam active' }),
      Label({ label: '', tooltipText: 'Screen active' }),
    ],
  }),
});
