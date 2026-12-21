# Project Mobile — ISGA

Coursework for ISGA: a student portal built twice, once in Flutter and once in
Ionic/Angular, the REST service they both talk to, and a Java SOAP client for
the student web service.

The two mobile applications share the same features: a weather section backed
by WeatherAPI, a students section backed by a REST gateway, a media player and
a profile page.

Author: Rida Louchachha

## Branches

| Branch | Contents |
| --- | --- |
| `main` | All four projects, side by side |
| `flutter` | The Flutter application only, at the branch root |
| `ionic` | The Ionic / Angular application only, at the branch root |
| `rest-api` | The students REST service only, at the branch root |
| `soap` | The Java SOAP client only, at the branch root |

The four single-project branches were produced with `git subtree split`, so
each one has the project at its root and can be cloned on its own. They have
independent histories and are not meant to be merged into `main`.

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

## Students REST service

```bash
cd TP1WSRs
mysql -u root < db_isi_fta-schema.sql
```

Then build the WAR and deploy it to Tomcat 10 as `RestProjectForExam.war`;
`TP1WSRs/README.md` gives the exact commands. Both applications expect it at
`http://localhost:8080/RestProjectForExam/api`.

Without it running, the Flutter application falls back to a built-in dataset
and says so on screen; the Ionic application reports that the backend is
unreachable.

## Java SOAP client

```bash
cd democlientjavasoapdwm
mvn clean package
```

A JAX-WS client for the student web service. The classes under
`src/main/java/fr/example/clientgen` are generated from the service WSDL by the
`jaxws-maven-plugin`, so they are regenerated on every build.

Requires JDK 11 or later and Maven. The service it talks to must be running
before the client can reach it.

## Configuration

The API endpoints and keys live in:

- `ISGA mobile flutter/lib/core/constants.dart`
- `isga-mobile-ionic/src/app/core/constants.ts`

The students API is expected on port 8080. On an Android emulator `localhost`
points at the emulated device, not the host machine, so both apps rewrite the
host to `10.0.2.2` at runtime. On a physical device, replace it with the host
machine's LAN address.

A student carries `nom`, `prenom`, `adresse` and `telephone`, which are the
columns the `etudiants` table holds. Marks arrive with their subject, and the
average is the plain mean the service computes with SQL `AVG`.

When the students API cannot be reached, the Flutter app falls back to a
built-in dataset and shows a banner saying so, rather than failing outright.

## Weather

Forecasts come from WeatherAPI. The free plan returns three days, so the
forecast list shows however many days the API actually returned. Temperatures
are requested in metric and converted in the interface, so switching between
Celsius and Fahrenheit costs no network request.
