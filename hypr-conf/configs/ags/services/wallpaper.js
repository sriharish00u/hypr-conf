const { Service } = ags;

class WallpaperService extends Service {
  static { Service.register(this); }

  current = '';

  constructor() {
    super();
    this._load();
  }

  _load() {
    try {
      this.current = Utils.exec('cat ~/hypr-os-custom/state/last_wallpaper 2>/dev/null || echo ""').trim();
      this.notify('changed');
    } catch {
      this.current = '';
    }
  }

  set(path) {
    Utils.exec(`swww img "${path}" --transition-type wipe --transition-duration 2`);
    Utils.exec(`echo "${path}" > ~/hypr-os-custom/state/last_wallpaper`);
    this.current = path;
    this.notify('changed');
  }

  random() {
    Utils.exec('wallpaper.sh --random');
    this._load();
  }
}

const Wallpaper = new WallpaperService();
export default Wallpaper;
