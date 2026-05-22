const { Service } = ags;

class ClipboardService extends Service {
  static { Service.register(this); }

  items = [];
  permanentItems = [];

  constructor() {
    super();
    this._load();
    setInterval(() => this._load(), 5000);
  }

  _load() {
    try {
      const out = Utils.exec('cliphist list');
      this.items = out.split('\n').filter(l => l.trim()).slice(0, 50);
      this.notify('changed');
    } catch {
      // cliphist not ready
    }
  }

  read(index) {
    Utils.exec(`cliphist decode <<< "${this.items[index]}" | wl-copy`);
  }

  delete(index) {
    Utils.exec(`cliphist delete <<< "${this.items[index]}"`);
    this._load();
  }

  wipe() {
    Utils.exec('cliphist wipe');
    this.items = [];
    this.notify('changed');
  }
}

const Clipboard = new ClipboardService();
export default Clipboard;
