const { Widget, App } = ags;
const { Box, Button, Label, Scrollable, Window } = Widget;

const clipItems = [
  { text: 'Example copied text #tag1 #important' },
  { text: '/home/user/file.pdf' },
  { text: 'Another clipboard entry #tag2' },
];

export default () => Window({
  name: 'clipboard',
  className: 'clipboard-window',
  anchor: ['center'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [100, 300],
  child: Box({
    vertical: true,
    spacing: 8,
    children: [
      Box({
        spacing: 6,
        children: [
          Label({ label: 'Clipboard History', className: 'section-title' }),
          Box({ hexpand: true }),
          Button({ label: 'Clear All', onClicked: () => Utils.exec('cliphist wipe') }),
        ],
      }),
      Scrollable({
        vscroll: 'always',
        child: Box({
          vertical: true,
          spacing: 2,
          children: clipItems.map(item => Button({
            onClicked: () => { Utils.exec(`echo "${item.text}" | wl-copy`); },
            child: Box({
              spacing: 6,
              children: [
                Label({ label: item.text, xalign: 0, hexpand: true }),
                Button({ label: '✕', onClicked: () => {} }),
              ],
            }),
          })),
        }),
      }),
    ],
  }),
});
