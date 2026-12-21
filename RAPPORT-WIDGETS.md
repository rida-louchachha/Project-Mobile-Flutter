# Technical report — Widgets of the ISGA Mobile application

**Project:** ISGA Mobile — student portal
**Framework:** Flutter 3.50 / Dart 3.14
**State management:** Riverpod 2.6
**Author:** Rida Louchachha

---

## 1. Introduction

This report describes the interface components (widgets) built for the ISGA
Mobile application, and explains how each one is implemented. The application
is a student portal with five sections: weather, media, home, students and
profile.

The code is roughly 6 500 lines of Dart spread over 25 files. The sections
below follow the structure of `lib/`.

| Folder | Role |
| --- | --- |
| `lib/core/` | Theme, colours, constants, presentation helpers |
| `lib/models/` | Data classes and JSON deserialisation |
| `lib/services/` | HTTP clients and the offline data store |
| `lib/providers/` | Riverpod providers, application state |
| `lib/pages/` | One file per screen |
| `lib/widgets/` | Components reused across several screens |

---

## 2. Two kinds of widget in Flutter

Every component here is one of two kinds, and the choice is not arbitrary.

A **`StatelessWidget`** describes an interface that depends only on the values
it is given. When those values change, Flutter rebuilds it. `MetricTile`,
`TempRangeBar` and `WeatherCard` are of this kind: give them the same inputs
twice and you get the same pixels twice.

A **`StatefulWidget`** owns data that changes over the lifetime of the widget
itself: a scroll position, a video controller, a timer. `_CarouselCard` is of
this kind because it holds a `VideoPlayerController` that must be created in
`initState` and released in `dispose`.

Two Riverpod variants are also used: **`ConsumerWidget`** and
**`ConsumerStatefulWidget`**, which are the same two kinds plus access to the
`ref` object for reading providers.

---

## 3. Navigation shell

### 3.1 `MainShell` — `lib/pages/main_shell.dart`

The root of the interface. It holds the five pages in an `IndexedStack`:

```dart
body: IndexedStack(
  index: currentIndex,
  children: _pages,
),
```

**How it works.** `IndexedStack` builds all five pages at once and shows only
the one at `index`. The alternative, rebuilding the page on every tap, would
reset each page's scroll position and re-trigger its network requests. With
`IndexedStack` the weather page keeps its scroll offset and its loaded forecast
when the user leaves and comes back.

The selected index lives in a Riverpod `StateProvider`, so the navigation bar
and the shell read the same single source of truth.

### 3.2 `WaveBottomNavBar` — `lib/widgets/bottom_nav_bar.dart`

A custom navigation bar with four items and a raised circular button in the
middle. Flutter's `BottomNavigationBar` cannot produce the notch this design
needs, so the bar is drawn by hand.

**How it works.** The background is a `CustomPaint` driven by `_WavePainter`,
which builds a `Path` and fills it:

```dart
path.moveTo(0, 20);
path.lineTo(centerX - notchRadius - curveMargin, 20);
path.quadraticBezierTo(centerX - notchRadius + 5, 20,
                       centerX - notchRadius + 12, 6);
path.quadraticBezierTo(centerX - 18, -10, centerX, -12);
// ... mirrored on the right
```

Four quadratic Bézier curves raise the outline from `y = 20` up to `y = -12` at
the centre and back down, producing a smooth notch rather than a circular cut.
A second pass strokes the same outline in translucent cyan for a thin highlight.

The ISGA button sits in a `Stack` at `top: -22`, so it overflows above the bar
and lands inside the notch. The `Stack` uses `clipBehavior: Clip.none`,
without which the button would be cut off at the bar's edge.

`shouldRepaint` returns `false`: the shape never changes, so Flutter can skip
repainting it on every frame.

---

## 4. Weather widgets

This is the richest part of the application. The reusable components live in
`lib/widgets/weather_cards.dart` (798 lines).

### 4.1 `WeatherCard` — the shared container

A small `StatelessWidget` that takes an icon, a label and a child, and wraps
them in the card style used across the weather screens: translucent background,
18-pixel radius, hairline border, uppercase letter-spaced title.

**Why it exists.** Without it, the same twenty lines of `BoxDecoration` would be
repeated in every section, and changing the card style would mean editing every
one. With it, the style is defined once.

### 4.2 `HourlyTrendChart` and `_HourlyTrendPainter`

Twenty-four hours of forecast drawn as a temperature curve, with chance-of-rain
bars underneath and the weather icon of each hour above its own point.

**How it works.** No charting library is used; the curve is painted directly.

*Scaling.* The painter finds the minimum and maximum temperature of the window
and maps each reading onto the available height:

```dart
final span = (maxT - minT).abs() < 0.5 ? 1.0 : maxT - minT;
double yFor(double t) => topPad + chartHeight * (1 - (t - minT) / span);
```

The `span` guard matters: on a day where every hour reads the same temperature,
`maxT - minT` is zero and the division would produce `NaN`, painting nothing. A
one-degree artificial span keeps the line flat and visible instead.

*The curve.* Straight segments between points look mechanical, so each pair is
joined with a cubic Bézier whose control points sit at the horizontal midpoint:

```dart
final midX = (p0.dx + p1.dx) / 2;
path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
```

Because both control points share the same `x`, the curve leaves each point
horizontally and arrives horizontally, which keeps the peaks smooth and stops
the line overshooting between two close readings.

*Colour.* The stroke uses a `LinearGradient` shader sampled at three points of
the window, each colour produced by `tempColor()`, which interpolates across a
blue-to-red scale. A cold morning therefore starts blue and a warm afternoon
ends orange, within the same line.

*Rain.* A second pass draws rounded bars along the baseline, their height and
opacity both proportional to `chanceOfRain`, so a dry hour disappears entirely
rather than drawing a zero-height rectangle.

*Alignment.* The icon row and the canvas share one `SingleChildScrollView` and
the same `slotWidth` constant, which is what keeps each icon above its own data
point no matter how far the user scrolls.

### 4.3 `SunPathCard` and `_SunArcPainter`

Sunrise, sunset, and the position of the sun between them.

**How it works.** The API returns astronomical times as `"06:42 AM"`, which is
parsed with `DateFormat('hh:mm a').parseLoose` and combined with the forecast
date. Progress through the day is then a ratio:

```dart
final total   = sunset.difference(sunrise).inMinutes;
final elapsed = localNow.difference(sunrise).inMinutes;
final progress = (elapsed / total).clamp(0.0, 1.0);
```

The painter draws a half-ellipse with `drawArc` from `π` to `2π`, once dimmed
for the whole path and once in an orange gradient for the portion already
travelled. The sun itself is placed by converting the progress back to an angle
and taking the point on the ellipse:

```dart
final angle = math.pi + math.pi * progress;
final center = Offset(
  rect.center.dx + rect.width  / 2 * math.cos(angle),
  rect.center.dy + rect.height / 2 * math.sin(angle),
);
```

Here `shouldRepaint` returns `old.progress != progress`, so the card repaints
when time moves on but not otherwise.

### 4.4 `MetricTile`

One cell of the detail grid: a label, a large value, an optional progress bar
and a short sentence of interpretation.

**How it works.** The tile uses a `Column` with a `Spacer()` between the value
and the bar, which pushes the bar and the caption to the bottom of the cell. All
tiles in the grid therefore align on their baselines even though their captions
differ in length.

The optional bar is expressed with Dart pattern matching:

```dart
if (progress case final value?) ...[
  LinearProgressIndicator(value: value.clamp(0.0, 1.0), ...),
]
```

This binds and null-checks in one step: tiles given a `progress` show a bar,
tiles without one simply omit it.

The caption is the part that makes the tile useful. `65 %` alone means little;
`65 % — Humid` is read at a glance. The wording comes from small pure functions
in `weather_utils.dart` (`humidityLabel`, `uvLabel`, `windLabel`,
`visibilityLabel`, `pressureLabel`), which keeps the vocabulary in one file.

### 4.5 `WindArrow`

A compass needle for the wind tile.

**How it works.** `windBearing()` maps a compass point (`"NNE"`) to an angle in
radians, and `Transform.rotate` turns the icon. The rotation adds `π`:

```dart
angle: bearing + math.pi,
```

The API reports the direction the wind comes **from**, which is the meteorological
convention, but an arrow is read as pointing where the wind **goes**. Without the
half-turn the arrow would say the opposite of the truth.

An unknown compass point returns `null` and the widget renders nothing rather
than guessing.

### 4.6 `TempRangeBar`

The low-to-high range of one day, positioned inside the whole week's range.

**How it works.** The bar is a `Stack` of two layers inside a `LayoutBuilder`:
a grey track, and a gradient segment whose left offset and width are computed
from the week's minimum and maximum.

```dart
final start = ((dayMin - weekMin) / span).clamp(0.0, 1.0);
final end   = ((dayMax - weekMin) / span).clamp(0.0, 1.0);
final barWidth = math.max((end - start) * width, 8.0);
```

Two guards are deliberate. The `math.max(..., 8.0)` keeps a day of nearly
constant temperature visible as a short segment instead of collapsing to nothing,
and `math.min(left, width - barWidth)` stops that widened segment overflowing the
track on the warmest day of the week. `LayoutBuilder` supplies the real pixel
width, so the bar works at any screen size.

### 4.7 `WeatherSkeleton`

A placeholder shown while the forecast loads, shaped like the real layout.

**How it works.** This is a `StatefulWidget` with a `SingleTickerProviderStateMixin`
and an `AnimationController` repeating in reverse, which drives the opacity of
grey blocks between 0.04 and 0.09. Because the blocks occupy the same positions
as the real content, the page does not jump when the data arrives.

The controller is disposed in `dispose()`. Omitting that would leave the ticker
running after the widget is gone and leak it.

### 4.8 `CitySearchSheet` — `lib/widgets/city_search_sheet.dart`

A modal sheet for choosing any city in the world.

**How it works.** It is a `ConsumerStatefulWidget` built on
`DraggableScrollableSheet`, which lets the user drag the sheet between 50 % and
95 % of the screen.

The search is debounced with a `Timer`:

```dart
void _onChanged(String value) {
  _debounce?.cancel();
  _debounce = Timer(const Duration(milliseconds: 350), () {
    if (mounted) setState(() => _term = value.trim());
  });
}
```

Every keystroke cancels the previous timer, so a six-letter city costs one
request instead of six. The `mounted` check prevents calling `setState` on a
sheet the user has already closed, and `_debounce?.cancel()` in `dispose`
prevents the same.

Results come from `citySearchProvider`, a `FutureProvider.family` keyed on the
search term: Riverpod caches per term and discards them when the sheet closes.

The sheet also lifts the keyboard correctly with
`MediaQuery.of(context).viewInsets.bottom` as bottom padding.

### 4.9 `_FreshnessBadge` and `_UnitToggle` — `lib/pages/weather_page.dart`

`_FreshnessBadge` shows how old the displayed reading is. The page holds a
`Timer.periodic` of 30 seconds calling `setState`, so the label moves from
"just now" to "1 min ago" on its own; past 30 minutes it turns amber.

`_UnitToggle` switches between Celsius and Fahrenheit. The conversion happens at
display time through `formatTemp()`, never in the request, so changing the unit
costs no network call. The chosen unit is a `StateProvider`, which is why the
day-detail page opens in the unit the user picked rather than resetting.

---

## 5. Student widgets

### 5.1 `_StudentCard` — `lib/pages/students_page.dart`

One row of the student list.

**How it works.** The row is wrapped in a `Dismissible` restricted to
`DismissDirection.endToStart`, so only a right-to-left swipe deletes. The
`background` shown during the swipe is a red panel with a bin icon.

Deletion is confirmed before it happens:

```dart
confirmDismiss: (_) => _confirmDelete(context),
onDismissed: (_) => ref.read(studentsProvider.notifier).delete(student.id!),
```

`confirmDismiss` returns a `Future<bool>`; the row only disappears if the dialog
resolves to `true`. `Dismissible` also requires a stable `key`, here
`ValueKey(student.id)`, which is how Flutter keeps each row's identity when the
list is reordered.

The avatar is built from the first letter of the first and last name, with a
guard against empty strings so a record with a missing field cannot crash the
list.

### 5.2 `_OfflineBanner`

An orange strip shown only when the REST API could not be reached and the
built-in dataset answered instead.

**How it works.** `StudentService` exposes a static flag `usingOfflineData`, set
only when a request fails with a connection error or a 404/50x. The banner is
rendered conditionally:

```dart
studentsAsync.whenOrNull(
  data: (_) => StudentService.usingOfflineData
      ? const _OfflineBanner()
      : const SizedBox.shrink(),
) ?? const SizedBox.shrink(),
```

The design intent is honesty: demonstration rows must never be mistaken for live
ones. A deliberate 400 from a real API does **not** trigger the fallback, so the
banner cannot hide a genuine bug.

### 5.3 `StudentFormPage`

The create/edit form.

**How it works.** A `Form` with a `GlobalKey<FormState>` groups the fields;
`_formKey.currentState!.validate()` runs every field's `validator` before
submitting. The same page serves creation and editing: it receives an optional
`Student`, pre-fills the controllers when one is given, and calls either
`create` or `updateStudent`.

The status selector is a hand-built segmented control — a `Row` of `Expanded`
`AnimatedContainer`s — rather than a `DropdownButton`, so the three possible
values (`INSCRIT`, `SUSPENDU`, `DIPLOME`) are all visible without opening a menu,
and the selection transition is animated over 200 ms.

### 5.4 `StudentDetailPage`

**How it works.** The page watches four independent `FutureProvider.family`
providers — notes, average, decision, parcours — each keyed on the student id.
Each is rendered with `.when(loading:, error:, data:)`, so the four requests load
in parallel and a slow one never blocks the others. One failing section shows its
own error while the rest of the page stays usable.

---

## 6. Media widgets — `lib/pages/media_page.dart`

### 6.1 `_CarouselCard` and the vertical carousel

**How it works.** The carousel is a vertical `PageView.builder`. For each page,
the distance from the current position drives three simultaneous transforms:

```dart
final diff = index - _currentPage;
final scale    = (1 - (diff.abs() * 0.12)).clamp(0.8, 1.0);
final opacity  = (1 - (diff.abs() * 0.4)).clamp(0.4, 1.0);
final rotation = diff * 0.02;
```

The rotation is applied through a `Matrix4` with a perspective entry:

```dart
Matrix4.identity()
  ..setEntry(3, 2, 0.001)
  ..rotateX(rotation)
```

`setEntry(3, 2, 0.001)` is what introduces perspective. Without it `rotateX`
produces a flat vertical squash; with it, the neighbouring cards appear to tilt
away in depth.

`_CarouselCard` is stateful because it owns a `VideoPlayerController`. The
controller is created in `initState`, and `didUpdateWidget` compares the old and
new `isActive` flags to play or pause as the card scrolls in and out of view —
so only the visible video is decoding. `dispose` releases the controller.

The page indicator is a row of `AnimatedContainer`s where the active dot widens
from 8 to 24 pixels.

### 6.2 `_AudioPlayerDialog`

**How it works.** A dialog wrapping an `AudioPlayer` from `audioplayers`. Three
streams are subscribed in `initState` — `onDurationChanged`, `onPositionChanged`
and `onPlayerStateChanged` — each guarded by `if (mounted)` before `setState`.

The slider is driven by the position stream and seeks on drag. The position is
clamped against the duration:

```dart
final maxMs = _duration.inMilliseconds.clamp(1, 1 << 31);
final posMs = _position.inMilliseconds.clamp(0, maxMs);
```

Before the file is loaded the duration is zero, and a `Slider` whose `max` is
zero throws. Clamping the maximum to at least 1 avoids that first-frame crash.

---

## 7. Cross-cutting techniques

**Composition over configuration.** Large screens are assembled from small
widgets rather than written as one long `build` method. `weather_page.dart`
delegates to `WeatherCard`, `HourlyTrendChart`, `SunPathCard`, `MetricTile`,
`TempRangeBar` and `CitySearchSheet`.

**`const` constructors.** Widgets that never change are declared `const`, which
lets Flutter reuse the same instance and skip rebuilding that subtree.

**Painting rather than importing.** The wave bar, the hourly chart and the sun
arc are all `CustomPainter`s. This avoids three dependencies and gives exact
control, at the cost of writing the geometry by hand.

**Disciplined disposal.** Every controller — scroll, animation, video, audio,
text, timer — is released in `dispose()`. Each omission would be a leak.

**Defensive formatting.** Division by a possibly-zero range, a `Slider` with a
zero maximum, an empty name, an unparseable date: each is guarded at the point
of use, which is why no screen can be crashed by unusual API data.

**Honest states.** Loading is a shaped skeleton, errors are classified into
plain sentences with the raw exception behind a disclosure, and offline data is
labelled as such.

---

## 8. Summary of components

| Widget | File | Type | Role |
| --- | --- | --- | --- |
| `MainShell` | `pages/main_shell.dart` | `ConsumerWidget` | Five-page shell on `IndexedStack` |
| `WaveBottomNavBar` | `widgets/bottom_nav_bar.dart` | `StatelessWidget` | Navigation bar with painted notch |
| `_WavePainter` | `widgets/bottom_nav_bar.dart` | `CustomPainter` | Bézier outline of the bar |
| `WeatherCard` | `widgets/weather_cards.dart` | `StatelessWidget` | Shared card shell |
| `HourlyTrendChart` | `widgets/weather_cards.dart` | `StatelessWidget` | 24-hour scrollable chart |
| `_HourlyTrendPainter` | `widgets/weather_cards.dart` | `CustomPainter` | Curve, rain bars, labels |
| `SunPathCard` | `widgets/weather_cards.dart` | `StatelessWidget` | Sunrise/sunset and daylight |
| `_SunArcPainter` | `widgets/weather_cards.dart` | `CustomPainter` | Arc and sun position |
| `MetricTile` | `widgets/weather_cards.dart` | `StatelessWidget` | Grid cell with bar and caption |
| `WindArrow` | `widgets/weather_cards.dart` | `StatelessWidget` | Rotating compass needle |
| `TempRangeBar` | `widgets/weather_cards.dart` | `StatelessWidget` | Day range inside week range |
| `WeatherSkeleton` | `widgets/weather_cards.dart` | `StatefulWidget` | Animated loading placeholder |
| `CitySearchSheet` | `widgets/city_search_sheet.dart` | `ConsumerStatefulWidget` | Debounced city search sheet |
| `_FreshnessBadge` | `pages/weather_page.dart` | `StatelessWidget` | Age of the displayed reading |
| `_UnitToggle` | `pages/weather_page.dart` | `StatelessWidget` | Celsius / Fahrenheit switch |
| `_StudentCard` | `pages/students_page.dart` | `ConsumerWidget` | Swipe-to-delete list row |
| `_OfflineBanner` | `pages/students_page.dart` | `StatelessWidget` | Offline-data notice |
| `_AddButton` | `pages/students_page.dart` | `StatelessWidget` | Gradient action button |
| `_CarouselCard` | `pages/media_page.dart` | `StatefulWidget` | Image/GIF/video card |
| `_AudioPlayerDialog` | `pages/media_page.dart` | `StatefulWidget` | Audio dialog with seek bar |
| `_CircleButton` | `pages/forecast_detail_page.dart` | `StatelessWidget` | Round icon/label button |
| `_Tile` grid | `pages/profile_page.dart` | `StatelessWidget` | Profile information tiles |

---

## 9. Conclusion

The application is built from small, single-purpose widgets rather than a few
large screens. Three components are painted directly on a canvas because no
standard widget produced the required shape, and the rest are compositions of
Flutter's built-in layout widgets.

The recurring concern across the whole interface is that it should degrade
honestly: a failing location lookup, an unreachable API or a day of constant
temperature each produce a defined, readable state rather than an error or a
blank screen.
