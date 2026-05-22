const { App, Window } = ags;
const { Widget } = ags;

import TopBar from './widgets/topbar.js';
import Dock from './widgets/dock.js';
import Calendar from './widgets/calendar.js';
import Notifications from './widgets/notifications.js';
import QuickSettings from './widgets/quicksettings.js';
import Launcher from './widgets/launcher.js';
import Clipboard from './widgets/clipboard.js';
import PowerMenu from './widgets/powermenu.js';
import Overview from './widgets/overview.js';
import Dashboard from './widgets/dashboard.js';
import Recording from './widgets/recording.js';
import Media from './widgets/media.js';
import Emoji from './widgets/emoji.js';

const style = `
@import '${App.configDir}/style/main.scss';
`;

App.applyCss(style);

const windows = [
  TopBar(),
  Dock(),
  Calendar(),
  Notifications(),
  QuickSettings(),
  Launcher(),
  Clipboard(),
  PowerMenu(),
  Overview(),
  Dashboard(),
  Recording(),
  Media(),
  Emoji(),
];

windows.forEach(w => App.addWindow(w));

App.run();
