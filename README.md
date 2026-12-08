# Project Mobile — ISGA

Student portal built twice, once in Flutter and once in Ionic/Angular, sharing
the same features: a weather section backed by WeatherAPI, a students section
backed by a REST gateway, a media player and a profile page.

Author: Rida Louchachha

## Branches

| Branch | Contents |
| --- | --- |
| `main` | Both applications, side by side |
| `flutter` | The Flutter application only, at the branch root |
| `ionic` | The Ionic / Angular application only, at the branch root |

## Flutter application

```bash
cd "ISGA mobile flutter"
flutter pub get
flutter run
```

Requires the Flutter SDK and an Android emulator or a connected device.

## Ionic application

```bash
cd isga-mobile-ionic
npm install
npx ng serve
```

Opens on http://localhost:4200.

## Configuration

The API endpoints and keys live in:

- `ISGA mobile flutter/lib/core/constants.dart`
- `isga-mobile-ionic/src/app/core/constants.ts`

The students API is expected on port 8080. On an Android emulator `localhost`
points at the emulated device, not the host machine, so both apps rewrite the
host to `10.0.2.2` at runtime. On a physical device, replace it with the host
machine's LAN address.

When the students API cannot be reached, the Flutter app falls back to a
built-in dataset and shows a banner saying so, rather than failing outright.

## Weather

Forecasts come from WeatherAPI. The free plan returns three days, so the
forecast list shows however many days the API actually returned. Temperatures
are requested in metric and converted in the interface, so switching between
Celsius and Fahrenheit costs no network request.
