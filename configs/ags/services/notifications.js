const { Service } = ags;

class NotificationsService extends Service {
  static { Service.register(this); }

  count = 0;
  notifications = [];

  constructor() {
    super();
    this._poll();
    setInterval(() => this._poll(), 2000);
  }

  _poll() {
    try {
      const info = Utils.exec('swaync-client --count 2>/dev/null || echo 0');
      this.count = parseInt(info) || 0;
      this.notify('changed');
    } catch {
      this.count = 0;
    }
  }

  toggle() {
    Utils.exec('swaync-client -t');
  }

  clear() {
    Utils.exec('swaync-client -C');
  }

  openPanel() {
    Utils.exec('swaync-client -op');
  }
}

const Notifications = new NotificationsService();
export default Notifications;
