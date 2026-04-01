import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';

class CityManagementProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  final List<String> _savedCities = [];
  List<String> get savedCities => _savedCities;

  final Map<String, WeatherModel> _citiesWeather = {};
  Map<String, WeatherModel> get citiesWeather => _citiesWeather;

  WeatherModel? _currentWeather;
  WeatherModel? get currentWeather => _currentWeather;

  Future<void> loadSavedCities() async {
    final prefs = await SharedPreferences.getInstance();
    final cities = prefs.getStringList('saved_cities') ?? [];
    _savedCities.clear();
    _savedCities.addAll(cities);
    notifyListeners();
  }

  Future<void> fetchWeatherForSavedCities() async {
    for (String city in _savedCities) {
      if (_citiesWeather.containsKey(city)) continue;

      final weather = await _weatherService.fetchWeatherByCityName(city);

      if (weather != null) {
        _citiesWeather[city] = weather;
      }
    }
    notifyListeners();
  }

  void addCity(String city) async {
    if (!_savedCities.contains(city)) {
      _savedCities.add(city);

      final prefs = await SharedPreferences.getInstance();
      prefs.setStringList('saved_cities', _savedCities);

      notifyListeners();
    }
  }

  void removeCity(String city) async {
    _savedCities.remove(city);

    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('saved_cities', _savedCities);

    notifyListeners();
  }

  void setCurrentWeatherDirect(WeatherModel weather) {
    _currentWeather = weather;
    notifyListeners();
  }
}