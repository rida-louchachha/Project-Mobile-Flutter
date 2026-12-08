import 'package:flutter/material.dart';

import 'theme.dart';

String getWeatherAsset(int code, int isDay) {
  // Thunderstorm conditions
  if ([1087, 1273, 1276, 1279, 1282].contains(code)) {
    return 'assets/weather/thunderstorm.png';
  }

  // Rain conditions
  if ([1063, 1150, 1153, 1168, 1171, 1180, 1183, 1186, 1189, 1192, 1195,
       1198, 1201, 1240, 1243, 1246, 1249, 1252].contains(code)) {
    return 'assets/weather/rainy-cloud.png';
  }

  // Drizzle / fog / mist with partial cloud
  if ([1030, 1135, 1147].contains(code)) {
    return 'assets/weather/rainy-partly-cloudy.png';
  }

  // Overcast / cloudy
  if ([1006, 1009].contains(code)) {
    return 'assets/weather/cloudy-night.png';
  }

  // Partly cloudy
  if (code == 1003) {
    return isDay == 1
        ? 'assets/weather/partly-cloudy-day.png'
        : 'assets/weather/cloudy-night.png';
  }

  // Clear / sunny
  if (code == 1000) {
    return 'assets/weather/mostly-sunny.png';
  }

  // Snow conditions
  if ([1066, 1069, 1072, 1114, 1117, 1204, 1207, 1210, 1213, 1216, 1219,
       1222, 1225, 1237, 1255, 1258, 1261, 1264].contains(code)) {
    return 'assets/weather/cloudy-night.png';
  }

  return 'assets/weather/partly-cloudy-day.png';
}

// ---------------------------------------------------------------------------
// Sky
// ---------------------------------------------------------------------------

/// A pair of tints laid over the app background so the page reads as the sky
/// it is describing: warm and open when clear, flat and grey under overcast,
/// deep indigo at night. Both colours are translucent, so the dark navy
/// scaffold still shows through and the existing text contrast is preserved.
List<Color> skyTint(int code, int isDay) {
  final night = isDay == 0;

  // Thunderstorm
  if ([1087, 1273, 1276, 1279, 1282].contains(code)) {
    return [const Color(0x4D5B21B6), const Color(0x141E1B4B)];
  }

  // Rain / drizzle / sleet
  if ([1063, 1150, 1153, 1168, 1171, 1180, 1183, 1186, 1189, 1192, 1195,
       1198, 1201, 1240, 1243, 1246, 1249, 1252].contains(code)) {
    return [const Color(0x47155E75), const Color(0x0A082F49)];
  }

  // Snow
  if ([1066, 1069, 1072, 1114, 1117, 1204, 1207, 1210, 1213, 1216, 1219,
       1222, 1225, 1237, 1255, 1258, 1261, 1264].contains(code)) {
    return [const Color(0x55475569), const Color(0x110F172A)];
  }

  // Fog / mist
  if ([1030, 1135, 1147].contains(code)) {
    return [const Color(0x44596578), const Color(0x110F172A)];
  }

  // Overcast / cloudy
  if ([1006, 1009].contains(code)) {
    return night
        ? [const Color(0x55232B47), const Color(0x110B0F1E)]
        : [const Color(0x55334155), const Color(0x110F172A)];
  }

  // Partly cloudy
  if (code == 1003) {
    return night
        ? [const Color(0x55202A52), const Color(0x110B0F1E)]
        : [const Color(0x550E7490), const Color(0x11083344)];
  }

  // Clear / sunny
  if (code == 1000) {
    return night
        ? [const Color(0x4D1E1B4B), const Color(0x0A0B0F1E)]
        : [const Color(0x4D0EA5E9), const Color(0x0A0C4A6E)];
  }

  return night
      ? [const Color(0x55202A52), const Color(0x110B0F1E)]
      : [const Color(0x550E7490), const Color(0x11083344)];
}

// ---------------------------------------------------------------------------
// Temperature
// ---------------------------------------------------------------------------

enum TempUnit {
  celsius('°C', 'C'),
  fahrenheit('°F', 'F');

  const TempUnit(this.symbol, this.shortLabel);
  final String symbol;
  final String shortLabel;
}

/// Converts a Celsius reading from the API into whatever the user picked.
/// The API is always asked in metric, so this is the only place units differ.
double convertTemp(double celsius, TempUnit unit) =>
    unit == TempUnit.fahrenheit ? celsius * 9 / 5 + 32 : celsius;

String formatTemp(double celsius, TempUnit unit, {bool degree = true}) {
  final value = convertTemp(celsius, unit).round();
  return degree ? '$value°' : '$value';
}

/// Blue through red across a range that covers nearly every inhabited
/// climate. Used for the 7-day range bars and the hourly trend line.
Color tempColor(double celsius) {
  const stops = <(double, Color)>[
    (-10, Color(0xFF60A5FA)),
    (0, Color(0xFF22D3EE)),
    (10, Color(0xFF34D399)),
    (18, Color(0xFFFACC15)),
    (26, Color(0xFFFB923C)),
    (35, Color(0xFFEF4444)),
  ];

  if (celsius <= stops.first.$1) return stops.first.$2;
  if (celsius >= stops.last.$1) return stops.last.$2;

  for (var i = 0; i < stops.length - 1; i++) {
    final (lowT, lowC) = stops[i];
    final (highT, highC) = stops[i + 1];
    if (celsius >= lowT && celsius <= highT) {
      final t = (celsius - lowT) / (highT - lowT);
      return Color.lerp(lowC, highC, t) ?? lowC;
    }
  }
  return stops.last.$2;
}

// ---------------------------------------------------------------------------
// UV
// ---------------------------------------------------------------------------

/// WHO global solar UV index bands.
String uvLabel(double uv) {
  if (uv < 3) return 'Low';
  if (uv < 6) return 'Moderate';
  if (uv < 8) return 'High';
  if (uv < 11) return 'Very high';
  return 'Extreme';
}

String uvAdvice(double uv) {
  if (uv < 3) return 'No protection needed.';
  if (uv < 6) return 'Seek shade around midday.';
  if (uv < 8) return 'Cover up and use sunscreen.';
  if (uv < 11) return 'Avoid the sun between 11:00 and 16:00.';
  return 'Stay indoors if you can.';
}

Color uvColor(double uv) {
  if (uv < 3) return const Color(0xFF34D399);
  if (uv < 6) return const Color(0xFFFACC15);
  if (uv < 8) return const Color(0xFFFB923C);
  if (uv < 11) return const Color(0xFFEF4444);
  return const Color(0xFFA855F7);
}

// ---------------------------------------------------------------------------
// Wind, humidity, visibility
// ---------------------------------------------------------------------------

/// Beaufort-flavoured description, which says far more than a bare number.
String windLabel(double kph) {
  if (kph < 1) return 'Calm';
  if (kph < 12) return 'Light breeze';
  if (kph < 29) return 'Moderate breeze';
  if (kph < 50) return 'Fresh wind';
  if (kph < 75) return 'Strong wind';
  if (kph < 103) return 'Gale';
  return 'Storm';
}

/// Compass point to the angle the arrow should point, in radians,
/// measured clockwise from north.
double? windBearing(String dir) {
  const points = <String, double>{
    'N': 0, 'NNE': 22.5, 'NE': 45, 'ENE': 67.5,
    'E': 90, 'ESE': 112.5, 'SE': 135, 'SSE': 157.5,
    'S': 180, 'SSW': 202.5, 'SW': 225, 'WSW': 247.5,
    'W': 270, 'WNW': 292.5, 'NW': 315, 'NNW': 337.5,
  };
  final degrees = points[dir.toUpperCase()];
  if (degrees == null) return null;
  return degrees * 3.1415926535897932 / 180;
}

String humidityLabel(int humidity) {
  if (humidity < 30) return 'Dry air';
  if (humidity < 60) return 'Comfortable';
  if (humidity < 80) return 'Humid';
  return 'Very humid';
}

String visibilityLabel(double km) {
  if (km >= 10) return 'Clear view';
  if (km >= 4) return 'Slight haze';
  if (km >= 1) return 'Hazy';
  return 'Very poor';
}

String pressureLabel(double mb) {
  if (mb < 1000) return 'Low — unsettled';
  if (mb > 1020) return 'High — settled';
  return 'Normal';
}

/// The gap between the real temperature and what it feels like, worded the
/// way a person would say it.
String feelsLikeNote(double tempC, double feelsLikeC) {
  final delta = feelsLikeC - tempC;
  if (delta <= -3) return 'Wind makes it feel colder.';
  if (delta >= 3) return 'Humidity makes it feel warmer.';
  return 'Much the same as the actual temperature.';
}

/// "2 minutes ago" for the freshness badge.
String relativeTime(DateTime moment) {
  final seconds = DateTime.now().difference(moment).inSeconds;
  if (seconds < 60) return 'just now';
  final minutes = seconds ~/ 60;
  if (minutes < 60) return '$minutes min ago';
  final hours = minutes ~/ 60;
  if (hours < 24) return '$hours h ago';
  return '${hours ~/ 24} d ago';
}

/// Accent used by the small glyphs in the detail grid.
const Color detailIconColor = AppColors.white50;
