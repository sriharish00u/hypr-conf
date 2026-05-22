const { Service } = ags;

class FanService extends Service {
  static { Service.register(this); }

  speed = 0;
  status = 'unknown';

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 10000);
  }

  _update() {
    try {
      const hwmonDirs = Utils.exec('ls /sys/class/hwmon/ 2>/dev/null || true').split('\n').filter(Boolean);
      for (const dir of hwmonDirs) {
        const name = Utils.exec(`cat /sys/class/hwmon/${dir}/name 2>/dev/null || true`).trim();
        if (name.toLowerCase().includes('fan') || name.toLowerCase().includes('nbfc')) {
          const input = `/sys/class/hwmon/${dir}/fan1_input`;
          if (Utils.exec(`test -f ${input} && echo yes || echo no`).trim() === 'yes') {
            this.speed = parseInt(Utils.exec(`cat ${input}`)) || 0;
            this.status = 'running';
            this.notify('changed');
            return;
          }
        }
      }
      this.status = 'unavailable';
    } catch {
      this.status = 'unavailable';
    }
  }

  setSpeed(pct) {
    Utils.exec(`fan.sh --speed ${pct}`);
    this._update();
  }

  on() { Utils.exec('fan.sh --on'); this._update(); }
  off() { Utils.exec('fan.sh --off'); this._update(); }
}

const Fan = new FanService();
export default Fan;
