class WeatherData {
  final Location location;
  final CurrentWeather current;
  final Forecast forecast;

  WeatherData({
    required this.location,
    required this.current,
    required this.forecast,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      location: Location.fromJson(json['location']),
      current: CurrentWeather.fromJson(json['current']),
      forecast: Forecast.fromJson(json['forecast']),
    );
  }
}

class Location {
  final String name;
  final String region;
  final String country;
  final double lat;
  final double lon;
  final String localtime;

  Location({
    required this.name,
    required this.region,
    required this.country,
    required this.lat,
    required this.lon,
    required this.localtime,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      name: json['name'] ?? '',
      region: json['region'] ?? '',
      country: json['country'] ?? '',
      lat: (json['lat'] ?? 0).toDouble(),
      lon: (json['lon'] ?? 0).toDouble(),
      localtime: json['localtime'] ?? '',
    );
  }
}

class CurrentWeather {
  final double tempC;
  final double feelslikeC;
  final int isDay;
  final WeatherCondition condition;
  final double windKph;
  final int humidity;
  final double precipMm;
  final int cloud;
  final double uv;
  final double gustKph;
  final String windDir;
  final double pressureMb;
  final double visKm;
  final String lastUpdated;

  CurrentWeather({
    required this.tempC,
    required this.feelslikeC,
    required this.isDay,
    required this.condition,
    required this.windKph,
    required this.humidity,
    required this.precipMm,
    required this.cloud,
    required this.uv,
    required this.gustKph,
    required this.windDir,
    required this.pressureMb,
    required this.visKm,
    required this.lastUpdated,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      tempC: (json['temp_c'] ?? 0).toDouble(),
      feelslikeC: (json['feelslike_c'] ?? 0).toDouble(),
      isDay: json['is_day'] ?? 1,
      condition: WeatherCondition.fromJson(json['condition']),
      windKph: (json['wind_kph'] ?? 0).toDouble(),
      humidity: json['humidity'] ?? 0,
      precipMm: (json['precip_mm'] ?? 0).toDouble(),
      cloud: json['cloud'] ?? 0,
      uv: (json['uv'] ?? 0).toDouble(),
      gustKph: (json['gust_kph'] ?? 0).toDouble(),
      windDir: json['wind_dir'] ?? '',
      pressureMb: (json['pressure_mb'] ?? 0).toDouble(),
      visKm: (json['vis_km'] ?? 0).toDouble(),
      lastUpdated: json['last_updated'] ?? '',
    );
  }
}

class WeatherCondition {
  final String text;
  final String icon;
  final int code;

  WeatherCondition({
    required this.text,
    required this.icon,
    required this.code,
  });

  factory WeatherCondition.fromJson(Map<String, dynamic> json) {
    return WeatherCondition(
      text: json['text'] ?? '',
      icon: json['icon'] ?? '',
      code: json['code'] ?? 0,
    );
  }
}

class Forecast {
  final List<ForecastDay> forecastday;

  Forecast({required this.forecastday});

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final days = (json['forecastday'] as List? ?? [])
        .map((e) => ForecastDay.fromJson(e))
        .toList();
    return Forecast(forecastday: days);
  }
}

class ForecastDay {
  final String date;
  final Day day;
  final Astro astro;
  final List<Hour> hour;

  ForecastDay({
    required this.date,
    required this.day,
    required this.astro,
    required this.hour,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    return ForecastDay(
      date: json['date'] ?? '',
      day: Day.fromJson(json['day']),
      astro: Astro.fromJson(json['astro']),
      hour: (json['hour'] as List? ?? [])
          .map((e) => Hour.fromJson(e))
          .toList(),
    );
  }
}

class Day {
  final double maxtempC;
  final double mintempC;
  final double avgtempC;
  final double maxwindKph;
  final double totalprecipMm;
  final int avghumidity;
  final WeatherCondition condition;
  final int dailyChanceOfRain;
  final int dailyChanceOfSnow;
  final double uv;

  Day({
    required this.maxtempC,
    required this.mintempC,
    required this.avgtempC,
    required this.maxwindKph,
    required this.totalprecipMm,
    required this.avghumidity,
    required this.condition,
    required this.dailyChanceOfRain,
    required this.dailyChanceOfSnow,
    required this.uv,
  });

  factory Day.fromJson(Map<String, dynamic> json) {
    return Day(
      maxtempC: (json['maxtemp_c'] ?? 0).toDouble(),
      mintempC: (json['mintemp_c'] ?? 0).toDouble(),
      avgtempC: (json['avgtemp_c'] ?? 0).toDouble(),
      maxwindKph: (json['maxwind_kph'] ?? 0).toDouble(),
      totalprecipMm: (json['totalprecip_mm'] ?? 0).toDouble(),
      avghumidity: json['avghumidity'] ?? 0,
      condition: WeatherCondition.fromJson(json['condition'] ?? {}),
      dailyChanceOfRain: json['daily_chance_of_rain'] ?? 0,
      dailyChanceOfSnow: json['daily_chance_of_snow'] ?? 0,
      uv: (json['uv'] ?? 0).toDouble(),
    );
  }
}

class Astro {
  final String sunrise;
  final String sunset;
  final String moonPhase;

  Astro({
    required this.sunrise,
    required this.sunset,
    required this.moonPhase,
  });

  factory Astro.fromJson(Map<String, dynamic> json) {
    return Astro(
      sunrise: json['sunrise'] ?? '',
      sunset: json['sunset'] ?? '',
      moonPhase: json['moon_phase'] ?? '',
    );
  }
}

class Hour {
  final String time;
  final double tempC;
  final int isDay;
  final WeatherCondition condition;
  final double windKph;
  final int humidity;
  final int chanceOfRain;
  final double feelslikeC;
  final String windDir;

  Hour({
    required this.time,
    required this.tempC,
    required this.isDay,
    required this.condition,
    required this.windKph,
    required this.humidity,
    required this.chanceOfRain,
    required this.feelslikeC,
    required this.windDir,
  });

  factory Hour.fromJson(Map<String, dynamic> json) {
    return Hour(
      time: json['time'] ?? '',
      tempC: (json['temp_c'] ?? 0).toDouble(),
      isDay: json['is_day'] ?? 1,
      condition: WeatherCondition.fromJson(json['condition'] ?? {}),
      windKph: (json['wind_kph'] ?? 0).toDouble(),
      humidity: json['humidity'] ?? 0,
      chanceOfRain: int.tryParse('${json['chance_of_rain']}') ?? 0,
      feelslikeC: (json['feelslike_c'] ?? 0).toDouble(),
      windDir: json['wind_dir'] ?? '',
    );
  }
}

/// One result from the WeatherAPI /search.json endpoint, used by the
/// in-app city picker.
class CitySuggestion {
  final String name;
  final String region;
  final String country;
  final double lat;
  final double lon;

  CitySuggestion({
    required this.name,
    required this.region,
    required this.country,
    required this.lat,
    required this.lon,
  });

  factory CitySuggestion.fromJson(Map<String, dynamic> json) {
    return CitySuggestion(
      name: json['name'] ?? '',
      region: json['region'] ?? '',
      country: json['country'] ?? '',
      lat: (json['lat'] ?? 0).toDouble(),
      lon: (json['lon'] ?? 0).toDouble(),
    );
  }

  /// What we send back to the forecast endpoint. Coordinates are used rather
  /// than the name so that two cities sharing a name cannot be confused.
  String get query => '$lat,$lon';

  /// "Rabat, Rabat-Sale-Kenitra, Morocco" with the empty parts dropped.
  String get subtitle =>
      [region, country].where((p) => p.trim().isNotEmpty).join(', ');
}
