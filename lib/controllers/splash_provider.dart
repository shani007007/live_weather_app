import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  WeatherModel? _currentWeather;
  WeatherModel? get currentWeather => _currentWeather;

  Future<bool> requestLocationPermission() async {
    return await _locationService.requestLocationPermission();
  }

  Future<void> updateWeatherSilently() async {
    try {
      final position = await _locationService.getCurrentLocation();
      if (position == null) return;

      final weather = await _weatherService.fetchWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );

      if (weather != null) {
        _currentWeather = weather;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> loadLastLocationWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString('last_city');

    if (lastCity != null) {
      final weather =
          await _weatherService.fetchWeatherByCityName(lastCity);

      if (weather != null) {
        _currentWeather = weather;
        notifyListeners();
      }
    }
  }

  Future<void> saveLastLocationWeather(WeatherModel weather,
      {bool isLive = false}) async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setString('last_city', weather.cityName);
    prefs.setBool('is_live_location', isLive);
  }
}