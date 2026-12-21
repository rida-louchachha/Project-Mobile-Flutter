import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  static const String baseUrl = 'https://api.weatherapi.com/v1';
  static const String apiKey = 'd6a1f4f2831e4b01898224225260504';
  static const String forecastEndpoint = '/forecast.json';
  static const String searchEndpoint = '/search.json';
  static const int forecastDays = 7;
  static const String defaultCity = 'Casablanca';

  static const String studentApiBase =
      'http://localhost:8080/RestProjectForExam/api';
  static const String etudiantsEndpoint = '/etudiants';
  static const String matieresEndpoint = '/matieres';
  static const String statsEndpoint = '/stats';
  static const String subjectStatsEndpoint = '/stats/matieres';

  /// Resolve the right host for the current runtime.
  /// - Web / iOS simulator: localhost works because it runs on the host.
  /// - Android emulator: needs 10.0.2.2, which aliases the host machine.
  ///   On the emulator, localhost is the emulated device itself, so the
  ///   request never reaches the server and dies on a connection timeout.
  /// - Real device (any OS): replace localhost above with the host's LAN IP.
  static String get resolvedStudentApiBase {
    if (kIsWeb) return studentApiBase;

    bool isAndroid;
    try {
      isAndroid = Platform.isAndroid;
    } catch (_) {
      return studentApiBase;
    }
    if (!isAndroid) return studentApiBase;

    final uri = Uri.tryParse(studentApiBase);
    if (uri == null) return studentApiBase;
    if (uri.host != 'localhost' && uri.host != '127.0.0.1') {
      return studentApiBase;
    }
    return uri.replace(host: '10.0.2.2').toString();
  }
}
