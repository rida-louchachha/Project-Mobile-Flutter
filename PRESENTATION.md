# ISGA Mobile — project presentation

**Author:** Rida Louchachha
**Repository:** https://github.com/rida-louchachha/Project-Mobile-Flutter

---

## 1. What the project is

A student portal built as a complete three-tier system: one database, one REST
service, and **two mobile applications that are functionally identical but
built with different technologies**.

The point of building the client twice is the comparison. Flutter and
Ionic/Angular solve the same problem — the same screens, the same API, the
same data — with very different tools. The project shows both, so the
trade-offs can be discussed with evidence rather than in the abstract.

A Java SOAP client is included as well, covering the SOAP half of the
service-oriented architecture course alongside the REST half.

| Layer | Technology | Size |
| --- | --- | --- |
| Data | MySQL — `db_isi_fta` | 3 tables |
| Service | Java servlet on Tomcat 10 | 9 classes, ~1 085 lines |
| Client A | Flutter 3.50 / Dart 3.14 | 25 files, ~6 226 lines |
| Client B | Ionic 8 / Angular 20 | 26 files, ~2 724 lines |
| SOAP client | Java JAX-WS | 18 classes |

---

## 2. Architecture

```
          ┌──────────────────────┐       ┌───────────────────────┐
          │  Flutter application │       │  Ionic application    │
          │  (Android emulator)  │       │  (browser, port 4200) │
          └───────────┬──────────┘       └───────────┬───────────┘
                      │  HTTP / JSON                 │
                      └──────────────┬───────────────┘
                                     ▼
                   ┌─────────────────────────────────────┐
                   │  TP1WSRs — EtudiantApiServlet       │
                   │  Tomcat 10, context                 │
                   │  /RestProjectForExam/api            │
                   └──────────────┬──────────────────────┘
                                  │  JDBC
                                  ▼
                   ┌─────────────────────────────────────┐
                   │  MySQL  db_isi_fta                  │
                   │  etudiants · matiere · notes        │
                   └─────────────────────────────────────┘
```

Both clients call exactly the same endpoints and render the same data. Nothing
is faked on either side.

---

## 3. The database

Three tables, already populated as coursework data.

| Table | Columns | Role |
| --- | --- | --- |
| `etudiants` | `ID_ETUDIANT`, `NOM_ETUDIANT`, `PRENOM_ETUDIANT`, `ADRESSE_ETUDIANT`, `TEL_ETUDIANT` | the students |
| `matiere` | `CODE_MATIERE`, `DESG_MATIERE`, `VH_MATIERE` | the subjects and their teaching hours |
| `notes` | `ID_ETUDIANT`, `CODE_MATIERE`, `NOTES` | one mark per student per subject |

`notes` has a composite primary key on (student, subject), so a student cannot
hold two marks in the same subject.

The subjects are **JEE** — Java Entreprise Edition (40 h) and **SOA** —
Architecture Orientée Services (30 h).

---

## 4. The REST service

### 4.1 The problem that had to be solved

The project already contained `StudentService.java`, a JAX-RS resource mapped
at `/stds`. It could not be deployed, for two reasons:

1. It imports `javax.ws.rs`. **Jakarta EE 9 renamed every `javax.*` package to
   `jakarta.*`**, and Tomcat 10 implements the new namespace. A `javax.ws.rs`
   class will not load there.
2. Its `web.xml` declares RESTEasy as the JAX-RS provider, but the RESTEasy
   JARs were never added to `WEB-INF/lib`.

So the deployment needed either a RESTEasy distribution plus Tomcat 9, or a
different approach.

### 4.2 The solution

`EtudiantApiServlet.java` — a plain `jakarta.servlet` class that reuses the
project's existing `DaoImpl` unchanged. It needs **no dependency beyond the
JDBC driver already present**, and it runs on the Tomcat 10 that is installed.

The original JAX-RS class is kept in the repository, so the contrast between
the two approaches is part of what can be shown.

### 4.3 Endpoints

| Method | Path | Returns |
| --- | --- | --- |
| GET | `/api/etudiants` | every student |
| GET | `/api/etudiants/{id}` | one student |
| POST | `/api/etudiants` | creates |
| PUT | `/api/etudiants/{id}` | updates |
| DELETE | `/api/etudiants/{id}` | deletes |
| GET | `/api/etudiants/{id}/notes` | marks, each with its subject |
| GET | `/api/etudiants/{id}/moyenne` | mean of the marks |
| GET | `/api/matieres` | every subject |

### 4.4 Two details worth mentioning

**The join.** `DaoImpl.getNotesByStudent` reads only the mark and leaves the
subject object unset, so marks came back as bare numbers with no subject name.
Rather than modify the DAO — which other parts of the coursework depend on —
the servlet performs the `notes × matiere` join itself. This is the deliberate
choice to **extend at the API layer instead of changing shared code**.

**The WAR name.** It is deployed as `RestProjectForExam.war`, which gives the
context path `/RestProjectForExam`. That is the path both mobile applications
were already configured for, so no client configuration had to change.

---

## 5. The two clients

### 5.1 Four sections each

| Section | Content |
| --- | --- |
| **Weather** | 7-day forecast from WeatherAPI, device geolocation, city search |
| **Students** | the REST service: list, search, create, edit, delete, marks, average |
| **Media** | image, GIF, video and audio playback |
| **Profile** | student information |

### 5.2 How the same problem was solved differently

| Concern | Flutter | Ionic / Angular |
| --- | --- | --- |
| Language | Dart | TypeScript |
| UI | Widget tree, compiled to native | Web components in a WebView |
| State | Riverpod providers | RxJS Observables + services |
| HTTP | Dio | `HttpClient` / `CapacitorHttp` |
| Async in the view | `AsyncValue.when(loading, error, data)` | `@if` blocks on loading/error flags |
| Custom drawing | `CustomPainter` on a canvas | SVG and CSS |

This table is the heart of the comparison and the most useful thing to discuss.

### 5.3 The emulator networking problem

On an Android emulator, `localhost` is **the emulated device itself**, not the
host machine. A request to `http://localhost:8080` never leaves the emulator
and dies on a connection timeout.

Android exposes the host at the special address **`10.0.2.2`**. Both clients
detect the platform at runtime and rewrite the host accordingly, so the same
source runs in a browser, on an emulator, and on a physical device.

---

## 6. Engineering decisions worth defending

**Honest degradation.** Every failure produces a defined, readable state
instead of an error or a blank screen:

- The weather geolocation falls back to the last known position, then to a
  default city — and the footer says *which of the three it used*.
- When the REST service is unreachable, the Flutter app serves a built-in
  dataset and shows an orange banner saying so, so demonstration rows can
  never be mistaken for live ones.
- The fallback triggers **only** on connection errors and 404/50x. A
  deliberate 400 from a working API still surfaces as an error, so the
  fallback cannot hide a genuine bug.

**Error messages written for a user.** A failure used to display
`TimeoutException after 0:00:08.000000`. It is now classified into "No
connection", "Weather key rejected" or "Place not found", each with an
explanation, and the raw exception is tucked behind a disclosure for
debugging.

**Drawing rather than importing.** Three components are drawn directly on a
canvas with `CustomPainter`: the navigation bar's curved notch, the hourly
temperature chart, and the sun-path arc. This avoids three dependencies and
gives exact control. `RAPPORT-WIDGETS.md` explains the geometry.

**Defensive arithmetic.** A day of constant temperature makes `max − min`
zero, and the chart's scaling would divide by zero and paint nothing; a
one-degree artificial span keeps the line visible. A `Slider` whose maximum is
zero throws, so the audio position is clamped to at least 1 before the file
loads. Each guard is at the point of use.

---

## 7. Running the demonstration

```bash
# 1. Database
C:\xampp\mysql\bin\mysqld.exe
mysql -u root < TP1WSRs/db_isi_fta-schema.sql     # first time only

# 2. REST service  (build instructions in TP1WSRs/README.md)
%CATALINA_HOME%\bin\catalina.bat run

# 3. Check the service answers
curl http://localhost:8080/RestProjectForExam/api/etudiants

# 4. Flutter client
cd "ISGA mobile flutter" && flutter run

# 5. Ionic client
cd isga-mobile-ionic && npm install && npx ng serve
```

### Suggested order on the day

1. **Show the database** in phpMyAdmin — the three tables and their rows.
2. **Call the API** with `curl` — prove the service reads the database.
3. **Open the Flutter app** on Students — the same rows, now on a phone.
4. **Open a student** — marks with subject names and teaching hours, and the
   average with its mention.
5. **Open the Ionic app** side by side — identical data, different technology.
6. **Stop Tomcat and refresh Flutter** — the orange offline banner appears.
   This demonstrates the fallback *and* the honesty of labelling it.
7. **Show the weather section** — a different API, geolocation, the hand-drawn
   chart and sun arc.

Step 6 is the one most likely to earn credit: it shows the failure path was
designed, not forgotten.

---

## 8. Repository layout

`main` holds all four projects side by side. Each project also has its own
branch, produced with `git subtree split`, so it can be cloned alone.

| Branch | Contents |
| --- | --- |
| `main` | all four projects |
| `flutter` | Flutter application |
| `ionic` | Ionic / Angular application |
| `rest-api` | students REST service |
| `soap` | Java SOAP client |

The single-project branches have independent histories and are not meant to be
merged into `main`; merging would duplicate every file at the repository root.

Two further documents are included: `README.md` (how to build and run each
project) and `RAPPORT-WIDGETS.md` (a technical report on every interface
component of the Flutter application and how it is implemented).

---

## 9. Questions to expect, and the answers

**Why build the same application twice?**
To compare the two approaches on identical requirements. Section 5.2 is the
result.

**Why a servlet instead of JAX-RS?**
The JAX-RS resource targets `javax.ws.rs`, which Tomcat 10 does not provide
since the Jakarta EE namespace change, and its RESTEasy dependency was absent.
A servlet needs nothing beyond the JDBC driver already in the project. Both
classes are in the repository.

**Why does the student have an address and a telephone rather than a CNE?**
Because those are the columns `etudiants` actually holds. The applications
were originally written against a different, assumed schema; they were changed
to match the real database rather than the database being changed to match
them.

**How is the average calculated?**
By the database, with `SELECT AVG(NOTES)` — the plain mean, so every subject
counts once whatever its teaching hours. A student with 12 in JEE and 15 in
SOA averages **13.50**.

Teaching hours are stored in `matiere` and shown next to each mark, so
weighting by them would be a natural extension; the current service does not
do it. The offline fallback deliberately uses the same plain mean, so
switching between live and offline data never changes a student's average.

**What happens with no network?**
Flutter serves a built-in dataset and labels it on screen. Ionic reports that
the backend is unreachable. Both are deliberate; neither crashes.
