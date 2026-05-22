const { Service } = ags;

class BatteryService extends Service {
  static { Service.register(this); }

  percent = 100;
  charging = false;
  health = 95;
  chargeLimit = 100;

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 30000);
  }

  _update() {
    try {
      const info = Utils.exec('upower -i $(upower -e | grep BAT)');
      const pctMatch = info.match(/percentage:\s+(\d+)%/);
      if (pctMatch) this.percent = parseInt(pctMatch[1]);
      this.charging = info.includes('state:charging') || info.includes('state:pending-charge');
      this.notify('changed');
    } catch {
      // no battery
    }
  }
}

const Battery = new BatteryService();
export default Battery;
