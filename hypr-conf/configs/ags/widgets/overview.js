const { Widget, App } = ags;
const { Box, Button, Label, Window } = Widget;

export default () => Window({
  name: 'overview',
  className: 'overview-window',
  anchor: ['top', 'bottom', 'left', 'right'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  child: Box({
    vertical: true,
    hpack: 'center',
    vpack: 'center',
    spacing: 20,
    children: [
      Label({ label: 'Workspace Overview', className: 'overview-title', css: 'font-size: 24px;' }),
      Box({
        spacing: 12,
        hpack: 'center',
        children: Array.from({ length: 4 }, (_, i) => Box({
          className: 'workspace-thumb',
          css: `
            min-width: 200px;
            min-height: 150px;
            border-radius: 12px;
            background-color: rgba(49, 50, 68, 0.6);
            border: 2px solid rgba(137, 180, 250, ${i === 0 ? 0.8 : 0.2});
          `,
          child: Box({
            vpack: 'start',
            hpack: 'start',
            child: Label({
              label: `WS ${i + 1}`,
              css: 'padding: 8px; font-size: 14px;',
            }),
          }),
        })),
      }),
    ],
  }),
});
