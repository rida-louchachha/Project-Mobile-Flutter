export function getWeatherAsset(code: number, isDay: number): string {
  if ([1087, 1273, 1276, 1279, 1282].includes(code)) {
    return 'assets/weather/thunderstorm.png';
  }
  if ([1063, 1150, 1153, 1168, 1171, 1180, 1183, 1186, 1189, 1192, 1195,
       1198, 1201, 1240, 1243, 1246, 1249, 1252].includes(code)) {
    return 'assets/weather/rainy-cloud.png';
  }
  if ([1030, 1135, 1147].includes(code)) {
    return 'assets/weather/rainy-partly-cloudy.png';
  }
  if ([1006, 1009].includes(code)) {
    return 'assets/weather/cloudy-night.png';
  }
  if (code === 1003) {
    return isDay === 1
      ? 'assets/weather/partly-cloudy-day.png'
      : 'assets/weather/cloudy-night.png';
  }
  if (code === 1000) {
    return 'assets/weather/mostly-sunny.png';
  }
  if ([1066, 1069, 1072, 1114, 1117, 1204, 1207, 1210, 1213, 1216, 1219,
       1222, 1225, 1237, 1255, 1258, 1261, 1264].includes(code)) {
    return 'assets/weather/cloudy-night.png';
  }
  return 'assets/weather/partly-cloudy-day.png';
}

export function formatWeatherDate(localtime: string): string {
  const date = new Date(localtime);
  if (isNaN(date.getTime())) return localtime;
  return date.toLocaleDateString('en', { weekday: 'long', day: 'numeric', month: 'long' });
}

export function formatHour(timeStr: string): string {
  const date = new Date(timeStr);
  if (isNaN(date.getTime())) return '';
  return date.toLocaleTimeString('en', { hour: '2-digit', minute: '2-digit', hour12: false });
}

export function formatDayName(dateStr: string): string {
  const date = new Date(dateStr);
  if (isNaN(date.getTime())) return '';
  return date.toLocaleDateString('en', { weekday: 'short' });
}

export function formatFullDayName(dateStr: string): string {
  const date = new Date(dateStr);
  if (isNaN(date.getTime())) return '';
  return date.toLocaleDateString('en', { weekday: 'long' });
}

export function isToday(dateStr: string): boolean {
  const date = new Date(dateStr);
  const now = new Date();
  return date.getDate() === now.getDate() &&
         date.getMonth() === now.getMonth() &&
         date.getFullYear() === now.getFullYear();
}

export function isTomorrow(dateStr: string): boolean {
  const date = new Date(dateStr);
  const tomorrow = new Date();
  tomorrow.setDate(tomorrow.getDate() + 1);
  return date.getDate() === tomorrow.getDate() &&
         date.getMonth() === tomorrow.getMonth() &&
         date.getFullYear() === tomorrow.getFullYear();
}
