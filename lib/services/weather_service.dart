import 'package:dio/dio.dart';
import '../core/constants.dart';
import '../models/weather_model.dart';

class WeatherService {
  final Dio _dio;

  WeatherService(this._dio);

  Future<WeatherData> getForecast({String? city}) async {
    final response = await _dio.get(
      '${ApiConstants.baseUrl}${ApiConstants.forecastEndpoint}',
      queryParameters: {
        'key': ApiConstants.apiKey,
        'q': city ?? ApiConstants.defaultCity,
        'days': ApiConstants.forecastDays,
        'aqi': 'no',
        'alerts': 'no',
      },
    );

    return WeatherData.fromJson(response.data);
  }

  /// Type-ahead lookup for the city picker. Returns at most a handful of
  /// matches, each carrying coordinates so the forecast call is unambiguous.
  Future<List<CitySuggestion>> searchCities(String query) async {
    final term = query.trim();
    if (term.length < 2) return const [];

    final response = await _dio.get(
      '${ApiConstants.baseUrl}${ApiConstants.searchEndpoint}',
      queryParameters: {
        'key': ApiConstants.apiKey,
        'q': term,
      },
    );

    final results = response.data;
    if (results is! List) return const [];

    return results
        .whereType<Map<String, dynamic>>()
        .map(CitySuggestion.fromJson)
        .toList();
  }
}
