const { Service } = ags;

class WeatherService extends Service {
  static { Service.register(this); }

  data = null;
  lastFetch = 0;

  constructor() {
    super();
    this.fetch();
  }

  async fetch() {
    const now = Date.now();
    if (now - this.lastFetch < 1800000) return;

    try {
      const resp = await Utils.fetch('https://wttr.in/?format=j1');
      this.data = JSON.parse(resp);
      this.lastFetch = now;
      this.notify('changed');
    } catch {
      // offline
    }
  }

  get temp() {
    return this.data?.current_condition?.[0]?.temp_C || '--';
  }

  get desc() {
    return this.data?.current_condition?.[0]?.weatherDesc?.[0]?.value || 'Unknown';
  }

  get humidity() {
    return this.data?.current_condition?.[0]?.humidity || '--';
  }

  get windSpeed() {
    return this.data?.current_condition?.[0]?.windspeedKmph || '--';
  }
}

const Weather = new WeatherService();
export default Weather;
