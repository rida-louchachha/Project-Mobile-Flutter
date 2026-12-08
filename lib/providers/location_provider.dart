import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../core/constants.dart';

/// Where the coordinates the forecast was asked for actually came from.
/// The page uses this to say plainly whether it is really following the
/// device, rather than quietly showing the default city as if it were you.
enum LocationSource {
  /// A fresh fix from the device.
  gps,

  /// The last fix the platform still remembers, recent enough to trust.
  lastKnown,

  /// Location is off, refused, or produced nothing usable.
  fallbackCity,
}

class DeviceLocation {
  final String query;
  final LocationSource source;

  const DeviceLocation(this.query, this.source);

  bool get isPrecise => source != LocationSource.fallbackCity;

  /// One short line for the page footer.
  String get description => switch (source) {
    LocationSource.gps => 'Following your device location',
    LocationSource.lastKnown => 'Using your last known position',
    LocationSource.fallbackCity =>
      'Location unavailable — showing ${ApiConstants.defaultCity}',
  };
}

/// A last known fix older than this says more about where the phone was than
/// where it is, so it is discarded in favour of the default city.
const _lastKnownMaxAge = Duration(hours: 1);

final deviceLocationProvider = FutureProvider<DeviceLocation>((ref) async {
  try {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return await _lastKnownOrFallback();
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return await _lastKnownOrFallback();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return await _lastKnownOrFallback();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 8),
      ),
    );

    return DeviceLocation(
      '${position.latitude},${position.longitude}',
      LocationSource.gps,
    );
  } catch (_) {
    // No fix within the time limit. This is common on emulators and indoors,
    // and it must not take the whole weather page down: degrade to the last
    // known position, then to the default city.
    return _lastKnownOrFallback();
  }
});

Future<DeviceLocation> _lastKnownOrFallback() async {
  try {
    final last = await Geolocator.getLastKnownPosition();
    if (last != null) {
      final age = DateTime.now().difference(last.timestamp);
      if (age <= _lastKnownMaxAge) {
        return DeviceLocation(
          '${last.latitude},${last.longitude}',
          LocationSource.lastKnown,
        );
      }
    }
  } catch (_) {
    // Ignore and use the default city.
  }
  return const DeviceLocation(
    ApiConstants.defaultCity,
    LocationSource.fallbackCity,
  );
}
