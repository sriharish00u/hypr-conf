const { Service } = ags;

class RecordingService extends Service {
  static { Service.register(this); }

  active = false;
  type = '';

  constructor() {
    super();
    this._poll();
    setInterval(() => this._poll(), 2000);
  }

  _poll() {
    try {
      const hasPid = Utils.exec('pgrep -x wf-recorder 2>/dev/null && echo yes || echo no').trim() === 'yes';
      if (hasPid !== this.active) {
        this.active = hasPid;
        this.notify('changed');
      }
    } catch {
      if (this.active) {
        this.active = false;
        this.notify('changed');
      }
    }
  }
}

const Recording = new RecordingService();
export default Recording;
