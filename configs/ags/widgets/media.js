const { Widget, Utils, Variable } = ags;
const { Box, Button, Label, Slider, Window } = Widget;

const title = Variable('No track playing', {
  poll: [2000, () => {
    try { return Utils.exec('playerctl metadata --format "{{title}}" 2>/dev/null || echo "No track playing"'); }
    catch { return 'No track playing'; }
  }],
});

const artist = Variable('', {
  poll: [2000, () => {
    try { return Utils.exec('playerctl metadata --format "{{artist}}" 2>/dev/null || echo ""'); }
    catch { return ''; }
  }],
});

const progress = Variable(0, {
  poll: [2000, () => {
    try {
      const pos = parseFloat(Utils.exec('playerctl position 2>/dev/null || echo 0'));
      const len = parseInt(Utils.exec('playerctl metadata mpris:length 2>/dev/null || echo 1')) / 1000000;
      return len > 0 ? pos / len : 0;
    } catch { return 0; }
  }],
});

export default () => Window({
  name: 'media',
  className: 'media-widget',
  anchor: ['bottom', 'left'],
  layer: 'overlay',
  exclusivity: 'ignore',
  visible: false,
  margins: [0, 0, 64, 12],
  child: Box({
    spacing: 12,
    children: [
      Box({
        className: 'album-art',
        css: 'min-width: 48px; min-height: 48px; border-radius: 8px; background-color: #45475a;',
      }),
      Box({
        vertical: true,
        spacing: 4,
        children: [
          Label({ label: title.bind(), className: 'track-title' }),
          Label({ label: artist.bind(), className: 'track-artist', css: 'font-size: 11px; color: #a6adc8;' }),
          Slider({ className: 'progress-bar', min: 0, max: 1, value: progress.bind() }),
        ],
      }),
      Box({
        spacing: 4,
        children: [
          Button({ label: '', onClicked: () => Utils.exec('playerctl previous') }),
          Button({ label: '', onClicked: () => Utils.exec('playerctl play-pause') }),
          Button({ label: '', onClicked: () => Utils.exec('playerctl next') }),
        ],
      }),
    ],
  }),
});
