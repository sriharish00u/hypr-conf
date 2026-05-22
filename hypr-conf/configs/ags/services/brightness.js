const { Service } = ags;

class BrightnessService extends Service {
  static { Service.register(this); }

  value = 80;

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 5000);
  }

  _update() {
    try {
      const out = Utils.exec('brightnessctl info');
      const pctMatch = out.match(/Current brightness:\s+\d+\s+\((\d+)%\)/);
      if (pctMatch) this.value = parseInt(pctMatch[1]);
      this.notify('changed');
    } catch {
      // no backlight
    }
  }

  set(v) {
    Utils.exec(`brightnessctl set ${v}%`);
    this._update();
  }
}

const Brightness = new BrightnessService();
export default Brightness;
