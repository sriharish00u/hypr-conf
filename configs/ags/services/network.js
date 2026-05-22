const { Service } = ags;

class NetworkService extends Service {
  static { Service.register(this); }

  ssid = '';
  strength = 0;
  ethernet = false;
  vpn = false;

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 15000);
  }

  _update() {
    try {
      const wifiInfo = Utils.exec('nmcli -t -f active,ssid,signal dev wifi list 2>/dev/null || true');
      for (const line of wifiInfo.split('\n')) {
        const parts = line.split(':');
        if (parts[0] === 'yes') {
          this.ssid = parts[1] || '';
          this.strength = parseInt(parts[2]) || 0;
        }
      }
      this.ethernet = Utils.exec('nmcli -t -f type,state dev status 2>/dev/null || true').split('\n').some(l => l.includes('ethernet:connected'));
      this.vpn = Utils.exec('nmcli -t -f type,state dev status 2>/dev/null || true').split('\n').some(l => l.includes('vpn:connected'));
      this.notify('changed');
    } catch {
      // nmcli not available
    }
  }
}

const Network = new NetworkService();
export default Network;
