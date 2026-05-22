const { Widget, App } = ags;
const { Box, Button, Label, Entry, Scrollable, Window } = Widget;

const allApps = [
  { name: 'Terminal', icon: '', cmd: 'kitty' },
  { name: 'Firefox', icon: '', cmd: 'firefox' },
  { name: 'VS Code', icon: '', cmd: 'code' },
  { name: 'Thunar', icon: '', cmd: 'thunar' },
  { name: 'Spotify', icon: '', cmd: 'spotify' },
  { name: 'Discord', icon: '', cmd: 'discord' },
  { name: 'Steam', icon: '', cmd: 'steam' },
  { name: 'Obsidian', icon: '', cmd: 'obsidian' },
  { name: 'GIMP', icon: '', cmd: 'gimp' },
  { name: 'Blender', icon: '', cmd: 'blender' },
  { name: 'Telegram', icon: '', cmd: 'telegram-desktop' },
  { name: 'Element', icon: '', cmd: 'element-desktop' },
  { name: 'VLC', icon: '', cmd: 'vlc' },
  { name: 'LibreOffice', icon: '', cmd: 'libreoffice' },
];

export default () => Window({
  name: 'launcher',
  className: 'launcher-window',
  anchor: ['center'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [80, 200],
  child: Box({
    vertical: true,
    spacing: 12,
    children: [
      Entry({
        placeholderText: 'Search apps...',
        hexpand: true,
      }),
      Scrollable({
        vscroll: 'always',
        hscroll: 'never',
        child: Box({
          vertical: true,
          spacing: 4,
          children: allApps.map(app => Button({
            onClicked: () => { Utils.exec(app.cmd); App.toggleWindow('launcher'); },
            child: Box({
              spacing: 8,
              children: [
                Label({ label: app.icon, className: 'app-icon' }),
                Label({ label: app.name }),
              ],
            }),
          })),
        }),
      }),
      Box({
        spacing: 6,
        children: [
          Button({ label: 'Fan On', onClicked: () => Utils.exec('fan.sh --on') }),
          Button({ label: 'Fan Off', onClicked: () => Utils.exec('fan.sh --off') }),
        ],
      }),
    ],
  }),
});
