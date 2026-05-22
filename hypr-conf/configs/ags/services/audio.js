const { Service } = ags;

class AudioService extends Service {
  static { Service.register(this); }

  volume = 70;
  muted = false;
  micVolume = 70;
  micMuted = false;

  constructor() {
    super();
    this._update();
  }

  _update() {
    try {
      const vol = Utils.exec('pamixer --get-volume');
      this.volume = parseInt(vol) || 70;
      this.muted = Utils.exec('pamixer --get-mute').trim() === 'true';
      this.micVolume = parseInt(Utils.exec('pamixer --default-source --get-volume')) || 70;
      this.micMuted = Utils.exec('pamixer --default-source --get-mute').trim() === 'true';
      this.notify('changed');
    } catch {
      // pipewire not ready
    }
  }

  setVolume(v) {
    Utils.exec(`pamixer --set-volume ${v}`);
    this._update();
  }

  toggleMute() {
    Utils.exec('pamixer -t');
    this._update();
  }

  toggleMicMute() {
    Utils.exec('pamixer --default-source -t');
    this._update();
  }
}

const Audio = new AudioService();
export default Audio;
