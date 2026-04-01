import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../core/constants/api_constants.dart';
import '../models/weather_model.dart';

class WeatherService {
  Future<WeatherModel?> fetchWeatherByCityName(String cityName) async {
    final url = Uri.parse(
        '${ApiConstants.baseUrl}/weather?q=$cityName&units=metric&appid=${ApiConstants.apiKey}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        debugPrint(
    'API error: ${response.statusCode} - ${response.body}');

        return null;
      }
    } catch (e) {
      debugPrint('Exception fetching weather by city: $e');
      return null;
    }
  }

Future<List<WeatherModel>> fetchWeeklyForecast(double lat, double lon) async {
  final url =
      "https://api.openweathermap.org/data/2.5/onecall?lat=$lat&lon=$lon&exclude=current,minutely,hourly,alerts&units=metric&appid=${ApiConstants.apiKey}";

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final List daily = data['daily'] ?? [];
    return daily.map((day) {
      return WeatherModel(
        cityName: '', // Not included in daily, optional
        temperature: day['temp']['day']?.toDouble() ?? 0,
        feelsLike: day['feels_like']['day']?.toDouble() ?? 0,
        weatherCondition: day['weather'][0]['main'] ?? '',
        weatherDescription: day['weather'][0]['description'] ?? '',
        weatherIcon: day['weather'][0]['icon'] ?? '',
        humidity: day['humidity'] ?? 0,
        windSpeed: day['wind_speed']?.toDouble() ?? 0,
        windDegree: day['wind_deg'] ?? 0,
        pressure: day['pressure'] ?? 0,
        sunrise: DateTime.fromMillisecondsSinceEpoch(
            (day['sunrise'] ?? 0) * 1000,
            isUtc: true),
        sunset: DateTime.fromMillisecondsSinceEpoch(
            (day['sunset'] ?? 0) * 1000,
            isUtc: true),
        visibility: 0,
        minTemperature: day['temp']['min']?.toDouble() ?? 0,
        maxTemperature: day['temp']['max']?.toDouble() ?? 0,
        isDayTime: true,
        cloudiness: day['clouds'] ?? 0,
        countryCode: '',
        latitude: lat,
        longitude: lon,
        timezoneOffset: data['timezone_offset'] ?? 0,
        rainVolume1h: day['rain']?.toDouble() ?? 0,
        snowVolume1h: day['snow']?.toDouble() ?? 0,
        observationTime:
            DateTime.fromMillisecondsSinceEpoch((day['dt'] ?? 0) * 1000, isUtc: true),
        // windGust is optional
        windGust: day['wind_gust']?.toDouble() ?? 0,
      );
    }).toList();
  } else {
    throw Exception('Failed to fetch weekly forecast');
  }
}



  Future<WeatherModel?> fetchWeatherByCoordinates(double lat, double lon) async {
    final url = Uri.parse(
        '${ApiConstants.baseUrl}/weather?lat=$lat&lon=$lon&units=metric&appid=${ApiConstants.apiKey}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        print('API error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception fetching weather by coordinates: $e');
      return null;
    }
  }

  Future<List<String>> fetchCitySuggestions(String query) async {
    // Uses OpenWeatherMap Geo API for city suggestions
    final url = Uri.parse(
        '${ApiConstants.geoBaseUrl}/direct?q=$query&limit=5&appid=${ApiConstants.apiKey}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        List<String> cityNames = data.map((e) {
          final state = e['state'] != null ? ', ${e['state']}' : '';
          return '${e['name']}$state, ${e['country']}';
        }).toList();
        return cityNames;
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService;

  WeatherProvider(this._weatherService);

  List<String> _searchSuggestions = [];
  List<String> get searchSuggestions => _searchSuggestions;

  bool _isLoadingSuggestions = false;
  bool get isLoadingSuggestions => _isLoadingSuggestions;

  String? _suggestionError;
  String? get suggestionError => _suggestionError;

  void clearSearchSuggestions() {
    _searchSuggestions = [];
    _suggestionError = null;
    notifyListeners();
  }

  Future<void> fetchCitySuggestions(String query) async {
    _isLoadingSuggestions = true;
    _suggestionError = null;
    notifyListeners();

    try {
      final results = await _weatherService.fetchCitySuggestions(query);
      _searchSuggestions = results;
    } catch (e) {
      _suggestionError = 'Failed to fetch suggestions';
      _searchSuggestions = [];
    }

    _isLoadingSuggestions = false;
    notifyListeners();
  }

  // ... your existing methods ...
}



