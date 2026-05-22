const { Service } = ags;

class ActivityService extends Service {
  static { Service.register(this); }

  micActive = false;
  camActive = false;
  speakerActive = false;
  screenRecording = false;

  constructor() {
    super();
    this._poll();
    setInterval(() => this._poll(), 3000);
  }

  _poll() {
    try {
      const pwDump = Utils.exec('pw-dump 2>/dev/null || echo ""');
      this.micActive = pwDump.includes('"capture"') && pwDump.includes('"state": "running"');
      this.speakerActive = pwDump.includes('"playback"') && pwDump.includes('"state": "running"');
      this.camActive = Utils.exec('ls /dev/video* 2>/dev/null || true').split('\n').filter(Boolean).some(d => {
        const info = Utils.exec(`cat /sys/class/video4linux/$(basename ${d})/name 2>/dev/null || true`);
        return info.toLowerCase().includes('camera');
      });
      this.screenRecording = Utils.exec('pgrep -x wf-recorder 2>/dev/null && echo yes || echo no').trim() === 'yes';
      this.notify('changed');
    } catch {
      // pw-dump not available
    }
  }
}

const Activity = new ActivityService();
export default Activity;
