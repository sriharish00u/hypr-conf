const { Service } = ags;

class ModesService extends Service {
  static { Service.register(this); }

  mode = 'default';

  constructor() {
    super();
    this._load();
    setInterval(() => this._load(), 5000);
  }

  _load() {
    try {
      const f = Utils.exec('cat ~/hypr-os-custom/state/current_mode 2>/dev/null || echo default').trim();
      if (f !== this.mode) {
        this.mode = f;
        this.notify('changed');
      }
    } catch {
      this.mode = 'default';
    }
  }

  apply(mode) {
    Utils.exec(`modes.sh ${mode}`);
    this.mode = mode;
    this.notify('changed');
  }
}

const Modes = new ModesService();
export default Modes;
