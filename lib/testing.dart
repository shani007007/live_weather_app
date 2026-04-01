import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  WeatherModel? _currentWeather;
  WeatherModel? get currentWeather => _currentWeather;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  final List<String> _savedCities = [];
  List<String> get savedCities => _savedCities;

  /// SEARCH STATE
  List<String> _searchSuggestions = [];
  List<String> get searchSuggestions => _searchSuggestions;

  bool _isLoadingSuggestions = false;
  bool get isLoadingSuggestions => _isLoadingSuggestions;

  String? _suggestionError;
  String? get suggestionError => _suggestionError;

  // Add this inside WeatherProvider class, with currentWeather section
  List<WeatherModel> _weeklyForecast = [];
  List<WeatherModel> get weeklyForecast => _weeklyForecast;

  final Map<String, WeatherModel> _citiesWeather = {};
  Map<String, WeatherModel> get citiesWeather => _citiesWeather;

  Object? get weather => null;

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

  void setCurrentWeatherDirect(WeatherModel weather) {
    _currentWeather = weather;
    notifyListeners();
  }

  Future<void> fetchWeeklyForecast(double lat, double lon) async {
    _isLoading = true; // Show loading in UI
    notifyListeners();

    try {
      final weekly = await _weatherService.fetchWeeklyForecast(lat, lon);
      if (weekly.isNotEmpty) {
        // Convert UTC observationTime to local using timezoneOffset
        _weeklyForecast = weekly.map((day) {
          // UTC to local conversion
          final localObservationTime = day.observationTime.add(
            Duration(seconds: day.timezoneOffset),
          );

          final localSunrise = day.sunrise.add(
            Duration(seconds: day.timezoneOffset),
          );
          final localSunset = day.sunset.add(
            Duration(seconds: day.timezoneOffset),
          );

          return WeatherModel(
            cityName: day.cityName,
            temperature: day.temperature,
            feelsLike: day.feelsLike,
            weatherCondition: day.weatherCondition,
            humidity: day.humidity,
            windSpeed: day.windSpeed,
            pressure: day.pressure,
            sunrise: localSunrise,
            sunset: localSunset,
            visibility: day.visibility,
            minTemperature: day.minTemperature,
            maxTemperature: day.maxTemperature,
            isDayTime:
                localObservationTime.isAfter(localSunrise) &&
                localObservationTime.isBefore(localSunset),
            weatherDescription: day.weatherDescription,
            weatherIcon: day.weatherIcon,
            windDegree: day.windDegree,
            windGust: day.windGust,
            cloudiness: day.cloudiness,
            countryCode: day.countryCode,
            latitude: day.latitude,
            longitude: day.longitude,
            timezoneOffset: day.timezoneOffset,
            rainVolume1h: day.rainVolume1h,
            snowVolume1h: day.snowVolume1h,
            observationTime: localObservationTime,
          );
        }).toList();
      } else {
        _weeklyForecast = [];
      }
    } catch (e) {
      debugPrint("Weekly forecast error: $e");
      _weeklyForecast = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearSearchSuggestions() {
    _searchSuggestions = [];
    _suggestionError = null;
    notifyListeners();
  }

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

      // ✅ SAVE LAST LOCATION
     await saveLastLocationWeather(weather, isLive: true);

      // ✅ DON'T BLOCK UI
      fetchWeeklyForecast(weather.latitude, weather.longitude);

      if (!_savedCities.contains(weather.cityName)) {
        _savedCities.add(weather.cityName);
      }
    } else {
      _errorMessage = 'Failed to fetch weather data.';
    }

    _isLoading = false;
    notifyListeners();
  }

Future<void> saveLastLocationWeather(WeatherModel weather, {bool isLive = false}) async {
  final prefs = await SharedPreferences.getInstance();

  prefs.setString('last_city', weather.cityName);
  prefs.setBool('is_live_location', isLive);
}

Future<void> updateWeatherSilently() async {
  try {
    Position? position = await _locationService.getCurrentLocation();

    if (position == null) return;

    final weather = await _weatherService.fetchWeatherByCoordinates(
      position.latitude,
      position.longitude,
    );

    if (weather != null) {
      _currentWeather = weather;

      // update weekly silently
      fetchWeeklyForecast(weather.latitude, weather.longitude);

      notifyListeners();
    }
  } catch (_) {
    // ❌ no UI error (silent)
  }
}

Future<void> loadLastLocationWeather() async {
  final prefs = await SharedPreferences.getInstance();

  final lastCity = prefs.getString('last_city');

  if (lastCity != null) {
    final weather =
        await _weatherService.fetchWeatherByCityName(lastCity);

    if (weather != null) {
      _currentWeather = weather;

      // 🔥 IMPORTANT: no loading UI
      notifyListeners();

      // ✅ fetch weekly silently
      fetchWeeklyForecast(weather.latitude, weather.longitude);
    }
  }
}
  
  Future<void> fetchWeatherByCity(String cityName) async {
    if (_isLoading) return; // ✅ prevent multiple calls

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final weather = await _weatherService.fetchWeatherByCityName(cityName);

      if (weather != null) {
        _currentWeather = weather;
        await saveLastLocationWeather(weather, isLive: false);

        await fetchWeeklyForecast(weather.latitude, weather.longitude);
      } else {
        _errorMessage = 'Failed to fetch weather data for $cityName.';
      }
    } catch (e) {
      _errorMessage = 'Something went wrong';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadSavedCities() async {
    final prefs = await SharedPreferences.getInstance();
    final cities = prefs.getStringList('saved_cities') ?? [];
    _savedCities.clear();
    _savedCities.addAll(cities);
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
