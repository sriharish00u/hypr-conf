const { Service } = ags;

class OcrService extends Service {
  static { Service.register(this); }

  running = false;
  lastResult = '';

  constructor() {
    super();
  }

  capture() {
    if (this.running) return;
    this.running = true;
    this.notify('changed');

    try {
      Utils.execAsync('grim -g "$(slurp)" - | tesseract stdin stdout 2>/dev/null | wl-copy')
        .then(text => {
          this.lastResult = text.trim();
          this.running = false;
          this.notify('changed');
          Utils.notify('OCR Complete', this.lastResult.slice(0, 100));
        })
        .catch(() => {
          this.running = false;
          this.notify('changed');
        });
    } catch {
      this.running = false;
      this.notify('changed');
    }
  }
}

const Ocr = new OcrService();
export default Ocr;
