import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/weather_utils.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import 'location_provider.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  dio.options.connectTimeout = const Duration(seconds: 10);
  dio.options.receiveTimeout = const Duration(seconds: 10);
  return dio;
});

final weatherServiceProvider = Provider<WeatherService>((ref) {
  return WeatherService(ref.watch(dioProvider));
});

/// A place the user picked by hand in the city sheet. Null means "follow the
/// device", which is the state the app starts in.
final selectedPlaceProvider = StateProvider<SelectedPlace?>((ref) => null);

/// Celsius or Fahrenheit. Kept out of the forecast request on purpose: the
/// API is always asked in metric and the value is converted for display, so
/// flipping the unit never costs a network call.
final temperatureUnitProvider =
    StateProvider<TempUnit>((ref) => TempUnit.celsius);

/// Places the user has looked at in this session, most recent first.
final recentPlacesProvider =
    NotifierProvider<RecentPlacesNotifier, List<SelectedPlace>>(
  RecentPlacesNotifier.new,
);

class RecentPlacesNotifier extends Notifier<List<SelectedPlace>> {
  static const _max = 5;

  @override
  List<SelectedPlace> build() => const [];

  void remember(SelectedPlace place) {
    final next = [
      place,
      ...state.where((p) => p.query != place.query),
    ].take(_max).toList();
    state = next;
  }

  void forget(SelectedPlace place) {
    state = state.where((p) => p.query != place.query).toList();
  }
}

/// A place to show weather for: the query string sent to the API plus the
/// label to show while the forecast is still loading.
class SelectedPlace {
  final String query;
  final String label;

  const SelectedPlace({required this.query, required this.label});

  @override
  bool operator ==(Object other) =>
      other is SelectedPlace && other.query == query;

  @override
  int get hashCode => query.hashCode;
}

/// The forecast together with the moment it arrived and where it came from,
/// so the page can show an honest freshness badge and say plainly whether it
/// is following the device or a city the user chose.
class WeatherSnapshot {
  final WeatherData data;
  final DateTime fetchedAt;

  /// Null when the user picked the place by hand.
  final DeviceLocation? device;

  const WeatherSnapshot({
    required this.data,
    required this.fetchedAt,
    required this.device,
  });

  bool get fromDeviceLocation => device != null;

  /// What the footer says about the origin of this forecast. It names the
  /// fallback when GPS produced nothing, instead of implying a real fix.
  String get sourceDescription =>
      device?.description ?? 'Showing a place you chose';
}

final weatherProvider =
    FutureProvider.autoDispose<WeatherSnapshot>((ref) async {
  final selected = ref.watch(selectedPlaceProvider);
  final service = ref.read(weatherServiceProvider);

  final DeviceLocation? device = selected != null
      ? null
      : await ref.watch(deviceLocationProvider.future);
  final query = device?.query ?? selected!.query;

  final data = await service.getForecast(city: query);
  return WeatherSnapshot(
    data: data,
    fetchedAt: DateTime.now(),
    device: device,
  );
});

/// Type-ahead results for the city sheet. autoDispose keeps one request per
/// search term and drops them as soon as the sheet closes.
final citySearchProvider =
    FutureProvider.autoDispose.family<List<CitySuggestion>, String>(
  (ref, term) async {
    if (term.trim().length < 2) return const [];
    final service = ref.read(weatherServiceProvider);
    return service.searchCities(term);
  },
);
