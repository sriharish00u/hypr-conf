const { Service } = ags;

class BluetoothService extends Service {
  static { Service.register(this); }

  connected = false;
  devices = [];

  constructor() {
    super();
    this._update();
    setInterval(() => this._update(), 10000);
  }

  _update() {
    try {
      const info = Utils.exec('bluetoothctl show');
      this.connected = info.includes('Powered: yes');
      const devicesOut = Utils.exec('bluetoothctl devices Connected');
      this.devices = devicesOut.split('\n').filter(l => l.trim()).map(l => {
        const m = l.match(/Device\s+(\S+)\s+(.+)/);
        return m ? { mac: m[1], name: m[2] } : null;
      }).filter(Boolean);
      this.notify('changed');
    } catch {
      // bluetooth not available
    }
  }

  toggle() {
    Utils.exec(this.connected ? 'bluetoothctl power off' : 'bluetoothctl power on');
    this._update();
  }
}

const Bluetooth = new BluetoothService();
export default Bluetooth;
