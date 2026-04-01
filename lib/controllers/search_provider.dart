import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  WeatherModel? _currentWeather;
  WeatherModel? get currentWeather => _currentWeather;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// SEARCH STATE
  List<String> _searchSuggestions = [];
  List<String> get searchSuggestions => _searchSuggestions;

  bool _isLoadingSuggestions = false;
  bool get isLoadingSuggestions => _isLoadingSuggestions;

  String? _suggestionError;
  String? get suggestionError => _suggestionError;

  Future<bool> requestLocationPermission() async {
    return await _locationService.requestLocationPermission();
  }

  Future<void> fetchWeatherByLocation() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    Position? position = await _locationService.getCurrentLocation();

    if (position == null) {
      _errorMessage = 'Unable to get location.';
      _isLoading = false;
      notifyListeners();
      return;
    }

    final weather = await _weatherService.fetchWeatherByCoordinates(
      position.latitude,
      position.longitude,
    );

    if (weather != null) {
      _currentWeather = weather;
      await saveLastLocationWeather(weather, isLive: true);
    } else {
      _errorMessage = 'Failed to fetch weather data.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchWeatherByCity(String cityName) async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final weather = await _weatherService.fetchWeatherByCityName(cityName);

      if (weather != null) {
        _currentWeather = weather;
        await saveLastLocationWeather(weather, isLive: false);
      } else {
        _errorMessage = 'Failed to fetch weather data for $cityName.';
      }
    } catch (_) {
      _errorMessage = 'Something went wrong';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveLastLocationWeather(WeatherModel weather,
      {bool isLive = false}) async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setString('last_city', weather.cityName);
    prefs.setBool('is_live_location', isLive);
  }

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
      final suggestions = await _weatherService.fetchCitySuggestions(query);
      _searchSuggestions = suggestions;
    } catch (_) {
      _suggestionError = 'Failed to fetch suggestions';
      _searchSuggestions = [];
    }

    _isLoadingSuggestions = false;
    notifyListeners();
  }
}