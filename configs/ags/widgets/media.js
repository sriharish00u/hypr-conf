const { Widget, App } = ags;
const { Box, Button, Label, Slider, Window } = Widget;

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
          Label({ label: 'No track playing', className: 'track-title' }),
          Label({ label: 'Artist', className: 'track-artist', css: 'font-size: 11px; color: #a6adc8;' }),
          Slider({ className: 'progress-bar', min: 0, max: 100, value: 0 }),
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
