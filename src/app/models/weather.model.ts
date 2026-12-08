export interface WeatherData {
  location: WeatherLocation;
  current: CurrentWeather;
  forecast: Forecast;
}

export interface WeatherLocation {
  name: string;
  region: string;
  country: string;
  lat: number;
  lon: number;
  localtime: string;
}

export interface CurrentWeather {
  temp_c: number;
  feelslike_c: number;
  is_day: number;
  condition: WeatherCondition;
  wind_kph: number;
  humidity: number;
  precip_mm: number;
  cloud: number;
  uv: number;
  gust_kph: number;
}

export interface WeatherCondition {
  text: string;
  icon: string;
  code: number;
}

export interface Forecast {
  forecastday: ForecastDay[];
}

export interface ForecastDay {
  date: string;
  day: Day;
  astro: Astro;
  hour: Hour[];
}

export interface Day {
  maxtemp_c: number;
  mintemp_c: number;
  avgtemp_c: number;
  maxwind_kph: number;
  totalprecip_mm: number;
  avghumidity: number;
  condition: WeatherCondition;
  daily_chance_of_rain: number;
}

export interface Astro {
  sunrise: string;
  sunset: string;
}

export interface Hour {
  time: string;
  temp_c: number;
  is_day: number;
  condition: WeatherCondition;
  wind_kph: number;
  humidity: number;
  chance_of_rain: number;
  feelslike_c: number;
}
