const { Widget, App } = ags;
const { Box, Button, Label, Scrollable, Window } = Widget;

const pinnedApps = [
  { name: 'kitty', icon: '', cmd: 'kitty' },
  { name: 'firefox', icon: '', cmd: 'firefox' },
  { name: 'code', icon: '', cmd: 'code' },
  { name: 'thunar', icon: '', cmd: 'thunar' },
  { name: 'spotify', icon: '', cmd: 'spotify' },
  { name: 'discord', icon: '', cmd: 'discord' },
];

export default () => Window({
  name: 'dock',
  className: 'dock',
  anchor: ['bottom'],
  layer: 'overlay',
  exclusivity: 'normal',
  margins: [0, 0, 8, 0],
  visible: true,
  child: Box({
    hpack: 'center',
    spacing: 4,
    children: [
      ...pinnedApps.map(app => Button({
        onClicked: () => Utils.exec(app.cmd),
        child: Box({
          children: [
            Label({ label: app.icon, className: 'dock-icon' }),
          ],
        }),
        tooltipText: app.name,
      })),
      Button({
        className: 'all-apps',
        onClicked: () => App.toggleWindow('launcher'),
        child: Label({ label: '' }),
        tooltipText: 'All Apps',
      }),
    ],
  }),
});
