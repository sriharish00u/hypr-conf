const { Widget, App } = ags;
const { Box, Button, Label, Entry, Scrollable, Window } = Widget;

const emojis = [
  '😀', '😂', '🤣', '😊', '😍', '🥰', '😎', '🤩',
  '👍', '👎', '👊', '✊', '🤝', '👏', '🙌', '💪',
  '❤️', '💔', '🔥', '⭐', '✅', '❌', '⚠️', '🚀',
  '🎉', '🎊', '📦', '🔧', '📝', '💻', '🖥️', '📁',
];

export default () => Window({
  name: 'emoji',
  className: 'emoji-picker',
  anchor: ['center'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [150, 350],
  child: Box({
    vertical: true,
    spacing: 8,
    children: [
      Entry({ placeholderText: 'Search emoji...', hexpand: true }),
      Box({
        hpack: 'center',
        children: Array.from({ length: Math.ceil(emojis.length / 8) }, (_, row) =>
          Box({
            spacing: 4,
            children: emojis.slice(row * 8, (row + 1) * 8).map(e => Button({
              onClicked: () => {
                Utils.exec(`echo -n "${e}" | wl-copy`);
                App.toggleWindow('emoji');
              },
              child: Label({ label: e, css: 'font-size: 24px;' }),
            })),
          })
        ),
      }),
    ],
  }),
});
