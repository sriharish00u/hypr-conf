const { Service } = ags;

class UpdatesService extends Service {
  static { Service.register(this); }

  count = 0;
  packages = [];

  constructor() {
    super();
    this._check();
    setInterval(() => this._check(), 3600000);
  }

  _check() {
    try {
      const out = Utils.exec('checkupdates 2>/dev/null || true');
      this.packages = out.split('\n').filter(l => l.trim());
      this.count = this.packages.length;
      this.notify('changed');
      if (this.count > 0) {
        Utils.notify('Updates Available', `${this.count} package(s) can be upgraded.`);
      }
    } catch {
      this.count = 0;
      this.packages = [];
    }
  }
}

const Updates = new UpdatesService();
export default Updates;
